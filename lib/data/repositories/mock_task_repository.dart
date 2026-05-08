import '../../domain/models/city_task.dart';
import '../../domain/repositories/task_repository.dart';
import '../mock/mock_tasks.dart';

class MockTaskRepository implements TaskRepository {
  @override
  Future<List<CityTask>> all() async => MockTasks.all;

  @override
  Future<CityTask> todayTask() async => MockTasks.todayTask();

  @override
  Future<List<CityTask>> nearby() async => MockTasks.nearby();

  @override
  Future<CityTask?> byId(String id) async {
    try {
      return MockTasks.all.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }
}
