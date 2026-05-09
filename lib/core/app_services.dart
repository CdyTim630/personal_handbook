import 'package:flutter/widgets.dart';

import '../data/repositories/mock_fragment_repository.dart';
import '../data/repositories/mock_social_repository.dart';
import '../data/repositories/mock_task_repository.dart';
import '../data/repositories/mock_theme_repository.dart';
import '../data/repositories/mock_user_repository.dart';
import '../domain/repositories/fragment_repository.dart';
import '../domain/repositories/social_repository.dart';
import '../domain/repositories/task_repository.dart';
import '../domain/repositories/theme_repository.dart';
import '../domain/repositories/user_repository.dart';
import '../domain/services/achievement_service.dart';

class AppServices {
  final FragmentRepository fragments;
  final ThemeRepository themes;
  final TaskRepository tasks;
  final UserRepository users;
  final SocialRepository social;
  final AchievementService achievements;

  const AppServices({
    required this.fragments,
    required this.themes,
    required this.tasks,
    required this.users,
    required this.social,
    required this.achievements,
  });

  factory AppServices.mock() {
    final fragments = MockFragmentRepository();
    final themes = MockThemeRepository();
    return AppServices(
      fragments: fragments,
      themes: themes,
      tasks: MockTaskRepository(),
      users: MockUserRepository(),
      social: MockSocialRepository(),
      achievements: AchievementService(
        fragments: fragments,
        themes: themes,
      ),
    );
  }
}

class AppServicesScope extends InheritedWidget {
  final AppServices services;

  const AppServicesScope({
    super.key,
    required this.services,
    required super.child,
  });

  static AppServices of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<AppServicesScope>();
    assert(scope != null, 'AppServicesScope not found in widget tree');
    return scope!.services;
  }

  @override
  bool updateShouldNotify(AppServicesScope oldWidget) =>
      services != oldWidget.services;
}

extension AppServicesContext on BuildContext {
  AppServices get services => AppServicesScope.of(this);
}
