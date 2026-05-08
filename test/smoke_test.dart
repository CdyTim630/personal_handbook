import 'package:city_fragments/app/app.dart';
import 'package:city_fragments/core/app_services.dart';
import 'package:city_fragments/data/repositories/mock_fragment_repository.dart';
import 'package:city_fragments/data/repositories/mock_task_repository.dart';
import 'package:city_fragments/data/repositories/mock_theme_repository.dart';
import 'package:city_fragments/data/repositories/mock_user_repository.dart';
import 'package:city_fragments/domain/models/city_fragment.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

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
  });
}
