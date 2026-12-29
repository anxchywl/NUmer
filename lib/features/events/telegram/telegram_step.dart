import 'dart:async';

import 'package:events_feature/events_host.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/identity/id_token_provider.dart';
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/core/links/open_outside.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../events_session.dart';
import 'telegram_links.dart';

Future<void> showTelegramOffer(BuildContext context, String uid, String code) =>
    showNumerFormSheet<void>(
      context,
      builder: (_) => NumerSheetFrame(
        child: TelegramStep(uid: uid, code: code),
      ),
    );

class TelegramStep extends StatefulWidget {
  const TelegramStep({
    super.key,
    required this.uid,
    this.code,
    this.open = openOutside,
  });

  final String uid;
  final String? code;
  final Future<bool> Function(Uri) open;

  @override
  State<TelegramStep> createState() => _TelegramStepState();
}

enum _Action { load, offer, link, accept, unlink }

enum _Failure {
  offline,
  telegramTaken,
  numerTaken,
  deleted,
  load,
  link,
  unlink,
}

class _TelegramStepState extends State<TelegramStep>
    with WidgetsBindingObserver {
  late final ModuleSession _session = context.read<ModuleSession>();
  late final TelegramLinks _known = context.read<TelegramLinks>();
  TelegramAccount? _account;
  TelegramState? _state;
  late String? _code = widget.code;
  bool _expired = false;
  bool _needsRetry = false;
  bool _waitingForBot = false;
  bool _returned = false;
  _Action? _busy;
  _Failure? _failure;

  bool get _isLoading => _busy == _Action.load || _busy == _Action.offer;
  bool get _isOurs => mounted && _session.isCurrent(widget.uid);

  @override
  void initState() {
    super.initState();
    final config = context.read<AppConfigService>();
    final url = config.moduleBaseUrl('events');
    if (url == null ||
        !url.hasScheme ||
        !config.isModuleVisible('events', widget.uid)) {
      return;
    }
    if (!_isOurs) return;
    WidgetsBinding.instance.addObserver(this);
    _account = TelegramAccount(
      baseUrl: url,
      session: eventsSession(_session, widget.uid),
    );
    if (_code == null) _state = _known.of(widget.uid);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _account?.close();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !_waitingForBot || !_isOurs) {
      return;
    }
    _waitingForBot = false;
    if (_busy == _Action.link) {
      _returned = true;
    } else {
      _load();
    }
  }

  void _load() => unawaited(_run(_code == null ? _Action.load : _Action.offer));

  Future<void> _run(_Action action) async {
    if (!_isOurs || _busy != null) return;
    setState(() {
      _busy = action;
      _failure = null;
      _needsRetry = false;
    });
    try {
      final account = _account!;
      switch (action) {
        case _Action.load:
          await _received(await account.state());
        case _Action.offer:
          await _received(await account.offer(_code!));
        case _Action.accept:
          await _received(await account.accept(_code!));
        case _Action.unlink:
          await account.unlink();
          await _received(const TelegramState(isLinked: false));
        case _Action.link:
          await _openBot(account);
      }
    } on ApiException catch (failure) {
      if (_isOurs) _failed(action, failure);
    } on FirebaseAuthException catch (failure) {
      if (_isOurs) {
        _failure = failure.code == 'network-request-failed'
            ? _Failure.offline
            : _defaultFailure(action);
      }
    } on SignedOutException {
      if (_isOurs) _failure = _defaultFailure(action);
    } finally {
      if (_isOurs) {
        setState(() {
          _needsRetry = _failure != null && _isLoading;
          _busy = null;
        });
        if (_returned) {
          _returned = false;
          _load();
        }
      }
    }
  }

  Future<void> _openBot(TelegramAccount account) async {
    final url = await account.requestLink();
    if (!_isOurs) return;
    _waitingForBot = true;
    final opened = await widget.open(url);
    if (!opened && _isOurs) {
      _waitingForBot = false;
      _failure = _Failure.link;
    }
  }

  _Failure _defaultFailure(_Action action) => switch (action) {
    _Action.load || _Action.offer => _Failure.load,
    _Action.unlink => _Failure.unlink,
    _Action.link || _Action.accept => _Failure.link,
  };

  void _failed(_Action action, ApiException failure) {
    if (failure is NotFoundException && _code != null) {
      _code = null;
      _state = null;
      _expired = true;
      return;
    }
    _failure = switch (failure) {
      NetworkException() => _Failure.offline,
      ConflictException(code: 'telegram_taken') => _Failure.telegramTaken,
      ConflictException(code: 'numer_taken') => _Failure.numerTaken,
      ConflictException(code: 'account_deleted') => _Failure.deleted,
      _ => _defaultFailure(action),
    };
  }

  Future<void> _received(TelegramState answer) async {
    if (!_isOurs) return;
    _state = answer;
    _expired = false;
    if (answer.isLinked) _code = null;
    await _known.remember(widget.uid, answer);
  }

  Future<void> _unlink() async {
    final words = AppLocalizations.of(context)!;
    final confirmed = await showNumerConfirm(
      context,
      title: words.telegramUnlinkTitle,
      body: words.telegramUnlinkBody,
      confirmLabel: words.telegramUnlink,
      destructive: true,
    );
    if (confirmed && _isOurs) await _run(_Action.unlink);
  }

  String _error(AppLocalizations words) => switch (_failure!) {
    _Failure.offline => words.codeOffline,
    _Failure.telegramTaken => words.telegramTaken,
    _Failure.numerTaken => words.telegramNumerTaken,
    _Failure.deleted => words.telegramAccountDeleted,
    _Failure.load => words.telegramLoadFailed,
    _Failure.link => words.telegramLinkFailed,
    _Failure.unlink => words.telegramUnlinkFailed,
  };

  @override
  Widget build(BuildContext context) {
    if (_account == null) return const SizedBox.shrink();
    final words = AppLocalizations.of(context)!;
    final offer = _code != null && _state != null;
    return NumerSheetStepsScope(
      isBusy: _busy != null && !_isLoading,
      onBack: null,
      child: NumerStepMorph(
        hasSize: widget.code != null,
        child: Column(
          key: ValueKey((offer, _expired, _state?.isLinked, _failure != null)),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (offer)
              Semantics(
                header: true,
                child: Text(
                  words.telegramOfferTitle(_state!.name ?? words.telegramTitle),
                  textAlign: TextAlign.center,
                  style: context.text.sectionTitle,
                ),
              )
            else
              NumerSheetBar(title: words.telegramTitle, hasBack: false),
            const SizedBox(height: NumerSpace.md),
            if (_state == null && !_expired)
              _failure == null
                  ? _waiting()
                  : NumerErrorState(
                      message: _error(words),
                      retryLabel: words.retry,
                      onRetry: _load,
                    )
            else
              ..._content(words, offer),
          ],
        ),
      ),
    );
  }

  Widget _waiting() => NumerSkeletonShape(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NumerSkeletonLine(
          context.text.body,
          share: 0.7,
          alignment: Alignment.center,
        ),
        const SizedBox(height: NumerSpace.xl),
        const NumerSkeletonBox(height: 52, radius: NumerRadius.full),
      ],
    ),
  );

  List<Widget> _content(AppLocalizations words, bool offer) {
    final linked = _state?.isLinked == true;
    final colors = Theme.of(context).colorScheme;
    final message = switch (_state) {
      _ when _expired => words.telegramExpired,
      _ when offer => words.telegramOfferHint,
      final state? when linked => linkedName(state, words),
      _ => words.telegramBenefit,
    };
    return [
      Text(
        message,
        textAlign: TextAlign.center,
        style: linked
            ? context.text.item
            : context.text.body.copyWith(color: colors.onSurfaceVariant),
      ),
      if (_failure != null) ...[
        const SizedBox(height: NumerSpace.sm),
        Semantics(
          liveRegion: true,
          child: Text(
            _error(words),
            textAlign: TextAlign.center,
            style: context.text.label.copyWith(color: colors.error),
          ),
        ),
      ],
      const SizedBox(height: NumerSpace.xl),
      _button(words, linked, offer),
    ];
  }

  Widget _button(AppLocalizations words, bool linked, bool offer) {
    if (_needsRetry) {
      return TextButton(onPressed: _load, child: Text(words.retry));
    }
    final button = NumerButtonChild(
      label: linked
          ? words.telegramUnlink
          : offer
          ? words.telegramLink
          : words.telegramLinkAction,
      loading: _busy != null && !_isLoading,
      loadingHint: words.loadingHint,
    );
    if (linked) {
      return TextButton(
        style: TextButton.styleFrom(
          foregroundColor: Theme.of(context).colorScheme.error,
        ),
        onPressed: _busy == null ? _unlink : null,
        child: button,
      );
    }
    return FilledButton(
      onPressed: _busy == null
          ? () => _run(offer ? _Action.accept : _Action.link)
          : null,
      child: button,
    );
  }
}
