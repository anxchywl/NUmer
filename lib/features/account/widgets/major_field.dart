import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../data/majors.dart';

const _maxMajor = 64;
const _rowHeight = 48.0;

// half a row more shows that the list goes on
const _listHeight = _rowHeight * 3.5;

// holds what is being typed and the last real major it stood for
class MajorController extends TextEditingController {
  MajorController({String? major}) : _chosen = major ?? '', super(text: major);

  String _chosen;

  // a major written freely in an older version stays until another is chosen
  String get chosen {
    final typed = text.trim();
    return typed.isEmpty ? '' : majorNamed(typed) ?? _chosen;
  }

  void choose(String major) {
    _chosen = major;
    text = major;
  }

  // what is no major goes back to the last one
  void settle() {
    final major = chosen;
    _chosen = major;
    if (text != major) text = major;
  }

  bool get isSearching => text.trim().isNotEmpty && text != _chosen;
}

class MajorField extends StatelessWidget {
  const MajorField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChosen,
    required this.onSubmitted,
    required this.isOnSheet,
  });

  final MajorController controller;
  final FocusNode focusNode;
  final VoidCallback onChosen;
  final VoidCallback? onSubmitted;
  final bool isOnSheet;

  // the keyboard's next takes the closest one
  void _submit() {
    if (controller.isSearching) {
      final found = majorsLike(controller.text);
      if (found.isNotEmpty) controller.choose(found.first);
    }
    onSubmitted?.call();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      NumerFormField(
        hint: AppLocalizations.of(context)!.majorHint,
        controller: controller,
        focusNode: focusNode,
        onSubmitted: onSubmitted == null ? null : _submit,
        isOnSheet: isOnSheet,
        maxLength: _maxMajor,
        capitalization: TextCapitalization.words,
        formatters: [LengthLimitingTextInputFormatter(_maxMajor)],
      ),
      ListenableBuilder(
        listenable: Listenable.merge([controller, focusNode]),
        builder: (context, _) => focusNode.hasFocus
            ? Padding(
                padding: const EdgeInsets.only(top: NumerSpace.sm),
                child: SizedBox(height: _listHeight, child: _list(context)),
              )
            : const SizedBox.shrink(),
      ),
    ],
  );

  Widget _list(BuildContext context) {
    final query = controller.isSearching ? controller.text : '';
    final majors = majorsLike(query);
    if (majors.isEmpty) {
      return Center(
        child: Text(
          AppLocalizations.of(context)!.courseSearchNothing,
          style: context.text.meta,
        ),
      );
    }
    // the page would take a drag of the list as its own and close the keyboard
    return NotificationListener<ScrollNotification>(
      onNotification: (_) => true,
      child: ListView.builder(
        // another search starts at its closest match
        key: ValueKey(query),
        primary: false,
        padding: EdgeInsets.zero,
        itemCount: majors.length,
        itemBuilder: (context, index) => _row(context, majors[index]),
      ),
    );
  }

  Widget _row(BuildContext context, String major) => NumerPressable(
    onTap: () {
      controller.choose(major);
      onChosen();
    },
    child: Container(
      constraints: const BoxConstraints(minHeight: _rowHeight),
      padding: const EdgeInsets.symmetric(horizontal: NumerSpace.lg),
      alignment: AlignmentDirectional.centerStart,
      child: Text(major, style: context.text.item),
    ),
  );
}
