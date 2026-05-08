import 'package:flutter/widgets.dart';

import '../data/repositories/mock_fragment_repository.dart';
import '../data/repositories/mock_task_repository.dart';
import '../data/repositories/mock_theme_repository.dart';
import '../data/repositories/mock_user_repository.dart';
import '../domain/repositories/fragment_repository.dart';
import '../domain/repositories/task_repository.dart';
import '../domain/repositories/theme_repository.dart';
import '../domain/repositories/user_repository.dart';

class AppServices {
  final FragmentRepository fragments;
  final ThemeRepository themes;
  final TaskRepository tasks;
  final UserRepository users;

  const AppServices({
    required this.fragments,
    required this.themes,
    required this.tasks,
    required this.users,
  });

  factory AppServices.mock() => AppServices(
        fragments: MockFragmentRepository(),
        themes: MockThemeRepository(),
        tasks: MockTaskRepository(),
        users: MockUserRepository(),
      );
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
