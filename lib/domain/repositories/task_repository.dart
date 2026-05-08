import '../models/city_task.dart';

abstract class TaskRepository {
  Future<List<CityTask>> all();
  Future<CityTask> todayTask();
  Future<List<CityTask>> nearby();
  Future<CityTask?> byId(String id);
}
