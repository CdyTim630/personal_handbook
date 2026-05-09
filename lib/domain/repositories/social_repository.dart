import '../models/friend.dart';

abstract class SocialRepository {
  Future<List<Friend>> friends();
  Future<List<Friend>> suggested();
  Future<void> toggleFollow(String friendId);

  Future<List<WantToGoEntry>> wantToGo();
  Future<void> addToWantToGo(String fragmentId, {String? note});
  Future<void> removeFromWantToGo(String fragmentId);
  Future<bool> isInWantToGo(String fragmentId);

  Future<List<CoTaskEntry>> coTasks();
  Future<void> inviteCoTask(String taskId, String friendId);
}
