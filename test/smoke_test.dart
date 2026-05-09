import 'package:city_fragments/app/app.dart';
import 'package:city_fragments/core/app_services.dart';
import 'package:city_fragments/data/repositories/mock_fragment_repository.dart';
import 'package:city_fragments/data/repositories/mock_social_repository.dart';
import 'package:city_fragments/data/repositories/mock_task_repository.dart';
import 'package:city_fragments/data/repositories/mock_theme_repository.dart';
import 'package:city_fragments/data/repositories/mock_user_repository.dart';
import 'package:city_fragments/domain/models/city_fragment.dart';
import 'package:city_fragments/domain/services/achievement_engine.dart';
import 'package:city_fragments/domain/services/persona_service.dart';
import 'package:city_fragments/features/collection/collection_page.dart';
import 'package:city_fragments/features/collection/search_page.dart';
import 'package:city_fragments/features/create_fragment/create_fragment_page.dart';
import 'package:city_fragments/features/feed/feed_page.dart';
import 'package:city_fragments/features/profile/profile_page.dart';
import 'package:city_fragments/features/recap/recap_page.dart';
import 'package:city_fragments/features/social/friends_page.dart';
import 'package:city_fragments/features/social/want_to_go_page.dart';
import 'package:city_fragments/features/today/today_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) {
  return AppServicesScope(
    services: AppServices.mock(),
    child: CupertinoApp(
      localizationsDelegates: const [
        GlobalCupertinoLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: const [Locale('zh', 'TW'), Locale('en', 'US')],
      home: child,
    ),
  );
}

void main() {
  test('Mock repositories return data without throwing', () async {
    final services = AppServices.mock();

    final fragments = await services.fragments.all();
    expect(fragments, isNotEmpty);

    final mine = await services.fragments.mine();
    expect(mine.every((f) => f.userId == 'u_me'), isTrue);

    final feed = await services.fragments.friendsFeed();
    expect(feed.every((f) => f.userId != 'u_me'), isTrue);

    final themes = await services.themes.all();
    expect(themes.length, greaterThanOrEqualTo(12));

    final task = await services.tasks.todayTask();
    expect(task.title, isNotEmpty);

    final user = await services.users.me();
    expect(user.city, isNotEmpty);

    final districts = await services.users.myDistricts();
    expect(districts.total, 12);
  });

  test('MockFragmentRepository.create persists a new fragment', () async {
    final repo = MockFragmentRepository();
    final before = (await repo.all()).length;
    await repo.create(
      title: 'test',
      description: 'a sentence',
      type: FragmentType.text,
      district: '中山區',
      themeIds: ['alley'],
    );
    expect((await repo.all()).length, before + 1);
  });

  testWidgets('App starts at onboarding without throwing', (tester) async {
    // Skip on CI environments without network — uses CityFragmentsApp shell only.
    await tester.pumpWidget(const CityFragmentsApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(CupertinoApp), findsOneWidget);
  });

  test('Repositories are wired into AppServices.mock factory', () {
    final s = AppServices.mock();
    expect(s.fragments, isA<MockFragmentRepository>());
    expect(s.themes, isA<MockThemeRepository>());
    expect(s.tasks, isA<MockTaskRepository>());
    expect(s.users, isA<MockUserRepository>());
    expect(s.social, isA<MockSocialRepository>());
  });

  test('AchievementEngine derives non-trivial snapshot from mock data',
      () async {
    final s = AppServices.mock();
    final mine = await s.fragments.mine();
    final themes = await s.themes.all();
    final snap = AchievementEngine.compute(
      myFragments: mine,
      themes: themes,
      now: DateTime(2026, 5, 9),
    );
    expect(snap.totalFragments, mine.length);
    expect(snap.themeProgress, isNotEmpty);
    expect(snap.behaviorBadges.length, greaterThanOrEqualTo(10));
    expect(snap.totalBadgeCount, snap.behaviorBadges.length);
    // Some districts should have >0 fragments given the mock data.
    expect(snap.districtProgress, isNotEmpty);
    expect(snap.districtProgress.first.count, greaterThan(0));
  });

  test('PersonaService returns a stable persona for empty + populated',
      () async {
    final s = AppServices.mock();
    final mine = await s.fragments.mine();
    final themes = await s.themes.all();

    final emptySnap = AchievementEngine.compute(
      myFragments: const [],
      themes: themes,
      now: DateTime(2026, 5, 9),
    );
    expect(PersonaService.derive(emptySnap).id, 'newcomer');

    final fullSnap = AchievementEngine.compute(
      myFragments: mine,
      themes: themes,
      now: DateTime(2026, 5, 9),
    );
    expect(PersonaService.derive(fullSnap).name, isNotEmpty);
  });

  // Regression: pages used to call context.services inside initState,
  // which fired before InheritedWidget was ready and crashed with
  // 'dependOnInheritedWidgetOfExactType<AppServicesScope>() was called
  // before initState() completed'. Each tab page must mount cleanly.
  testWidgets('TodayPage mounts inside AppServicesScope', (tester) async {
    await tester.pumpWidget(_wrap(const TodayPage()));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('FeedPage mounts inside AppServicesScope', (tester) async {
    await tester.pumpWidget(_wrap(const FeedPage()));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('CollectionPage mounts inside AppServicesScope', (tester) async {
    await tester.pumpWidget(_wrap(const CollectionPage()));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('ProfilePage mounts inside AppServicesScope', (tester) async {
    await tester.pumpWidget(_wrap(const ProfilePage()));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('CreateFragmentPage mounts inside AppServicesScope',
      (tester) async {
    await tester.pumpWidget(_wrap(const CreateFragmentPage()));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('CollectionSearchPage mounts inside AppServicesScope',
      (tester) async {
    await tester.pumpWidget(_wrap(const CollectionSearchPage()));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('RecapPage mounts inside AppServicesScope', (tester) async {
    await tester.pumpWidget(_wrap(const RecapPage()));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('FriendsPage mounts inside AppServicesScope', (tester) async {
    await tester.pumpWidget(_wrap(const FriendsPage()));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('WantToGoPage mounts inside AppServicesScope',
      (tester) async {
    await tester.pumpWidget(_wrap(const WantToGoPage()));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  test('SocialRepository toggles follow + persists want-to-go', () async {
    final s = AppServices.mock();
    final friends = await s.social.friends();
    final firstId = friends.first.id;
    final wasFollowing = friends.first.iAmFollowing;
    await s.social.toggleFollow(firstId);
    final after = await s.social.friends();
    expect(after.firstWhere((f) => f.id == firstId).iAmFollowing,
        !wasFollowing);

    final beforeWtg = (await s.social.wantToGo()).length;
    await s.social.addToWantToGo('f99', note: 'test');
    expect((await s.social.wantToGo()).length, beforeWtg + 1);
    expect(await s.social.isInWantToGo('f99'), isTrue);
    await s.social.removeFromWantToGo('f99');
    expect(await s.social.isInWantToGo('f99'), isFalse);
  });
}
