import 'dart:async';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

class FakeState extends ChangeNotifier implements AppState {
  @override
  int get streakCount => 0;

  @override
  bool get hasStudyToday => false;

  @override
  String? get profileName => 'Anuar S';

  @override
  int? get profileAvatarIndex => null;

  @override
  int? get profileAvatarColorValue => null;

  @override
  Uint8List? get profileAvatarImage => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeUser implements User {
  FakeUser(this.uid);

  @override
  final String uid;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeAuth extends ChangeNotifier implements AuthController {
  User? _user = FakeUser('me');

  @override
  User? get currentUser => _user;

  void switchTo(String? uid) {
    _user = uid == null ? null : FakeUser(uid);
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeProfiles implements PublicProfileSource {
  FakeProfiles(this.profiles);

  final Map<String, PublicProfile> profiles;

  @override
  Stream<PublicProfile?> watch(String uid) => Stream.value(profiles[uid]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// keeps the last value for a late listener, like a snapshot stream does
class Live<T> {
  Live(this._value);

  final _changes = StreamController<T>.broadcast();
  T _value;
  Object? error;

  set value(T next) {
    _value = next;
    _changes.add(next);
  }

  Stream<T> watch() {
    if (error case final error?) return Stream.error(error);
    late final StreamController<T> out;
    StreamSubscription<T>? inner;
    out = StreamController(
      onListen: () {
        out.add(_value);
        inner = _changes.stream.listen(out.add);
      },
      onCancel: () => inner?.cancel(),
    );
    return out.stream;
  }
}

Group aGroup({
  String id = 'g1',
  String name = 'Calc study squad',
  String description = 'Calculus II together',
  GroupVisibility visibility = GroupVisibility.private,
  String createdBy = 'me',
  int memberCount = 6,
  GroupRules rules = const GroupRules(),
}) => Group(
  id: id,
  name: name,
  description: description,
  visibility: visibility,
  createdBy: createdBy,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  memberCount: memberCount,
  rules: rules,
);

GroupMembership membership({
  GroupRole role = GroupRole.admin,
  String groupId = 'g1',
}) => GroupMembership(groupId: groupId, role: role, joinedAt: DateTime(2026));

GroupMember groupMember(String id, [GroupRole role = GroupRole.member]) =>
    GroupMember(userId: id, role: role, joinedAt: DateTime(2026));

MemberStudyData student(
  String id,
  int minutes, {
  String? name,
  bool isStudying = false,
  bool allowsNudges = true,
  bool canReceiveNudges = true,
  int color = 0xFF7C3AED,
  Map<String, dynamic>? activeSession,
}) => MemberStudyData(
  userId: id,
  name: name ?? id,
  avatarColorValue: color,
  studyTimeSeconds: minutes * 60,
  todayStudyTimeSeconds: 0,
  monthStudyTimeSeconds: 0,
  isLeader: false,
  isCurrentUser: false,
  dailyBreakdown: const [],
  isStudying: isStudying,
  activeSession: activeSession,
  allowsNudges: allowsNudges,
  canReceiveNudges: canReceiveNudges,
);

class FakeGroups implements GroupService {
  final memberships = Live<List<GroupMembership>?>([membership()]);
  final theGroup = Live<Group?>(aGroup());
  final own = Live<GroupMembership?>(membership());
  final people = Live<List<GroupMember>>([groupMember('me', GroupRole.admin)]);
  final publicGroups = Live<List<Group>>([]);
  final cooldown = Live<DateTime?>(null);
  final ranking = <StatisticsPeriod, Live<List<MemberStudyData>>>{
    for (final period in StatisticsPeriod.values) period: Live([]),
  };
  final calls = <String>[];
  final createdIds = <String>[];
  final watched = <StatisticsPeriod>[];
  List<Group> found = [];
  MemberSubjectStats? memberStats;
  Object? memberStatsError;

  // thrown by every call that changes something
  Object? failure;
  Completer<void>? answer;

  Future<void> _call(String name) async {
    calls.add(name);
    await answer?.future;
    if (failure case final failure?) throw failure;
  }

  @override
  Stream<List<GroupMembership>?> watchKnownMemberships(String userId) =>
      memberships.watch();

  @override
  Stream<Group?> watchGroup(String groupId) => theGroup.watch();

  @override
  Stream<GroupMembership?> watchMembershipForUser(
    String userId,
    String groupId,
  ) => own.watch();

  @override
  Stream<List<GroupMember>> watchGroupMembers(String groupId) => people.watch();

  @override
  Stream<List<Group>> watchPublicGroups() => publicGroups.watch();

  @override
  Stream<List<Group>> searchGroups(String query) => Stream.value(found);

  @override
  Stream<DateTime?> watchNudgeCooldown({
    required String groupId,
    required String targetUserId,
  }) => cooldown.watch();

  @override
  Stream<GroupStatistics> watchGroupStatistics(
    String groupId,
    StatisticsPeriod period,
  ) {
    watched.add(period);
    return ranking[period]!.watch().map(
      (members) => GroupStatistics(
        groupId: groupId,
        members: members,
        periodStart: DateTime(2026),
        periodEnd: DateTime(2026),
      ),
    );
  }

  @override
  Future<({MemberSubjectStats stats, DateTime timestamp})?>
  getCachedMemberSubjectStats({
    required String groupId,
    required String userId,
    required StatisticsPeriod period,
  }) async => null;

  @override
  bool isMemberStatsStale({
    required String groupId,
    required String userId,
    required StatisticsPeriod period,
  }) => false;

  @override
  Stream<MemberSubjectStats> watchMemberStats({
    required String groupId,
    required String targetUserId,
    required StatisticsPeriod period,
    bool forceRefresh = false,
    VoidCallback? onDeltaApplied,
  }) async* {
    yield const MemberSubjectStats(totalSeconds: 0, subjectStats: {});
    if (memberStatsError case final error?) throw error;
    if (memberStats case final stats?) {
      yield stats;
      onDeltaApplied?.call();
    }
  }

  @override
  Future<void> sendNudge({
    required String groupId,
    required String targetUserId,
  }) => _call('nudge $targetUserId');

  @override
  Future<void> joinGroup(String groupId) => _call('join $groupId');

  @override
  String newGroupId() => 'new${++_newIds}';
  int _newIds = 0;

  @override
  Future<void> createGroup({
    required String id,
    required String name,
    required String description,
    required GroupVisibility visibility,
  }) async {
    createdIds.add(id);
    await _call('create $name|$description|${visibility.name}');
  }

  @override
  Future<void> updateGroup({
    required String groupId,
    String? name,
    String? description,
    GroupVisibility? visibility,
    GroupRules? rules,
  }) => _call(
    [
      'update $name|$description|${visibility?.name}',
      if (rules != null)
        for (final MapEntry(:key, :value) in rules.toMap().entries)
          '$key $value',
    ].join('|'),
  );

  // nobody else was in the group
  bool leavesNobody = false;

  @override
  Future<bool> leaveGroup(String groupId) async {
    await _call('leave');
    return leavesNobody;
  }

  @override
  Future<void> deleteGroup(String groupId) => _call('delete');

  @override
  Future<void> setRole({
    required String groupId,
    required String memberId,
    required GroupRole role,
  }) => _call('${role.name} $memberId');

  @override
  Future<void> makeOwner({required String groupId, required String memberId}) =>
      _call('owner $memberId');

  @override
  Future<void> removeMember({
    required String groupId,
    required String memberId,
  }) => _call('remove $memberId');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeInvites implements GroupInvites {
  GroupInvite invite = GroupInvite(
    token: 'k7Qm2XpA',
    lifetimeDays: 7,
    expiresAt: DateTime(2026, 12, 30, 12),
  );
  InvitedGroup group = const InvitedGroup(
    name: 'Calc study squad',
    description: 'Calculus II together',
    memberCount: 6,
    isPublic: false,
    isMember: false,
  );
  final calls = <String>[];

  // thrown by every call, or by those with this name only
  Object? failure;
  String? failsAt;

  // the change is made and only its answer lost
  bool losesAnswer = false;
  Completer<void>? answer;

  Future<T> _call<T>(String name, T Function() result) async {
    calls.add(name);
    await answer?.future;
    if (failsAt != null && failsAt != name) return result();
    if (losesAnswer) result();
    if (failure case final failure?) throw failure;
    return result();
  }

  @override
  Future<GroupInvite> of(String groupId) => _call('of', () => invite);

  @override
  Future<GroupInvite> setLifetime(String groupId, int days) =>
      _call('lifetime $days', () {
        final end = DateTime(2027, 1, days == 0 ? 1 : days, 9);
        return invite = GroupInvite(
          token: invite.token,
          lifetimeDays: days,
          expiresAt: days == 0 ? null : end,
        );
      });

  @override
  Future<GroupInvite> replace(String groupId) => _call(
    'replace',
    () => invite = GroupInvite(
      token: 'NEW2link',
      lifetimeDays: invite.lifetimeDays,
      expiresAt: invite.expiresAt,
    ),
  );

  @override
  Future<InvitedGroup> preview(String token) =>
      _call('preview $token', () => group);

  @override
  Future<void> join(String token) => _call('join $token', () {});
}

const people = [
  ('me', 'Anuar S', 'Computer Science', 590),
  ('aru', 'Aruzhan', 'Mathematics', 680),
  ('tim', 'Timur', 'Mechanical Engineering', 125),
  ('dan', 'Dana', 'Physics', 90),
  ('ali', 'Alikhan', 'Electrical Engineering', 45),
  ('zar', 'Zarina', 'Biological Sciences', 0),
];

FakeProfiles profiles() => FakeProfiles({
  for (final (id, name, major, _) in people)
    id: PublicProfile(
      uid: id,
      profileName: name,
      major: major,
      profileGoal: '2 h a day',
      profileContact: '@$id',
    ),
});

// the six people of the board, for every period
List<MemberStudyData> board({Set<String> studying = const {'aru', 'ali'}}) => [
  for (final (id, name, _, minutes) in [
    ...people,
  ]..sort((a, b) => b.$4.compareTo(a.$4)))
    student(
      id,
      minutes,
      name: name,
      isStudying: studying.contains(id),
      color: 0xFF000000 | name.hashCode & 0x7F7F7F,
    ),
];

void rankAll(FakeGroups groups, List<MemberStudyData> members) {
  for (final period in groups.ranking.values) {
    period.value = members;
  }
}

Future<FakeAuth> pumpGroups(
  WidgetTester tester,
  FakeGroups groups, {
  Widget home = const GroupsScreen(),
  Size size = const Size(390, 844),
  double textScale = 1,
  String language = 'en',
  Brightness brightness = Brightness.light,
  bool reduceMotion = true,
  String? font,
  String uid = 'me',
  FakeInvites? invites,
  PublicProfileSource? profileSource,
  bool isSettled = true,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final auth = FakeAuth()..switchTo(uid);
  final theme = NumerTheme.build(
    seed: const Color(0xFF2F5BA7),
    brightness: brightness,
  );
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppState>(create: (_) => FakeState()),
        ChangeNotifierProvider<AuthController>.value(value: auth),
        Provider<GroupService>.value(value: groups),
        Provider<GroupInvites>.value(value: invites ?? FakeInvites()),
        Provider<PublicProfileSource>.value(value: profileSource ?? profiles()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: font == null
            ? theme
            : theme.copyWith(
                textTheme: theme.textTheme.apply(fontFamily: font),
              ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(language),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: reduceMotion),
          child: child!,
        ),
        home: home,
      ),
    ),
  );
  if (isSettled) await settle(tester);
  return auth;
}

Timestamp timestampIn(Duration wait) =>
    Timestamp.fromDate(DateTime.now().add(wait));

// a light that breathes never settles
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

// a page that opens a sheet
Widget opener(void Function(BuildContext context) open) => Scaffold(
  body: Builder(
    builder: (context) =>
        TextButton(onPressed: () => open(context), child: const Text('open')),
  ),
);
