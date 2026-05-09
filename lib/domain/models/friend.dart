import 'city_fragment.dart';

class Friend {
  final String id;
  final String displayName;
  final String? avatarUrl;
  final String city;
  final String persona;
  final int fragmentCount;
  final List<String> sharedThemes;
  final bool followingMe;
  final bool iAmFollowing;
  final DateTime? lastActiveAt;

  const Friend({
    required this.id,
    required this.displayName,
    this.avatarUrl,
    required this.city,
    required this.persona,
    required this.fragmentCount,
    required this.sharedThemes,
    required this.followingMe,
    required this.iAmFollowing,
    this.lastActiveAt,
  });
}

class WantToGoEntry {
  final String fragmentId;
  final String? friendId;
  final DateTime savedAt;
  final String? note;

  const WantToGoEntry({
    required this.fragmentId,
    this.friendId,
    required this.savedAt,
    this.note,
  });
}

class CoTaskEntry {
  final String taskId;
  final String friendId;
  final CoTaskStatus status;
  final DateTime invitedAt;

  const CoTaskEntry({
    required this.taskId,
    required this.friendId,
    required this.status,
    required this.invitedAt,
  });
}

enum CoTaskStatus { invited, accepted, completed }

extension CoTaskStatusX on CoTaskStatus {
  String get label => switch (this) {
        CoTaskStatus.invited => '已邀請',
        CoTaskStatus.accepted => '一起做',
        CoTaskStatus.completed => '已完成',
      };
}

extension WantToGoEntryX on WantToGoEntry {
  bool isFor(CityFragment f) => f.id == fragmentId;
}
