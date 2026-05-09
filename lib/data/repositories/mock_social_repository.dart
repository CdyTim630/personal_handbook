import '../../domain/models/friend.dart';
import '../../domain/repositories/social_repository.dart';

class MockSocialRepository implements SocialRepository {
  final _friends = <Friend>[
    Friend(
      id: 'u_anna',
      displayName: '小安',
      avatarUrl:
          'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200&q=80',
      city: '台北',
      persona: '老招牌獵人',
      fragmentCount: 47,
      sharedThemes: const ['old_signboard', 'rainy_taipei'],
      followingMe: true,
      iAmFollowing: true,
      lastActiveAt: DateTime(2026, 5, 9, 9, 12),
    ),
    Friend(
      id: 'u_kai',
      displayName: 'Kai',
      avatarUrl:
          'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200&q=80',
      city: '台北',
      persona: '深夜便利商店哲學家',
      fragmentCount: 64,
      sharedThemes: const ['late_night', 'market'],
      followingMe: true,
      iAmFollowing: true,
      lastActiveAt: DateTime(2026, 5, 8, 23, 45),
    ),
    Friend(
      id: 'u_lin',
      displayName: '林子',
      avatarUrl:
          'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=200&q=80',
      city: '台北',
      persona: '早餐店居民',
      fragmentCount: 31,
      sharedThemes: const ['breakfast', 'metro'],
      followingMe: false,
      iAmFollowing: true,
      lastActiveAt: DateTime(2026, 5, 9, 6, 50),
    ),
    Friend(
      id: 'u_yuki',
      displayName: '由紀',
      avatarUrl:
          'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=200&q=80',
      city: '台北',
      persona: '街貓朋友',
      fragmentCount: 53,
      sharedThemes: const ['street_cat', 'cafe'],
      followingMe: true,
      iAmFollowing: true,
      lastActiveAt: DateTime(2026, 5, 7, 16, 50),
    ),
  ];

  final _suggested = <Friend>[
    Friend(
      id: 'u_pei',
      displayName: '阿沛',
      avatarUrl:
          'https://images.unsplash.com/photo-1545996124-0501ebae84d0?w=200&q=80',
      city: '台北',
      persona: '河堤哲學家',
      fragmentCount: 22,
      sharedThemes: const ['riverside'],
      followingMe: false,
      iAmFollowing: false,
    ),
    Friend(
      id: 'u_ru',
      displayName: 'Ru',
      avatarUrl:
          'https://images.unsplash.com/photo-1531123897727-8f129e1688ce?w=200&q=80',
      city: '台北',
      persona: '巷弄觀察者',
      fragmentCount: 18,
      sharedThemes: const ['alley'],
      followingMe: false,
      iAmFollowing: false,
    ),
  ];

  final List<WantToGoEntry> _wantToGo = [
    WantToGoEntry(
      fragmentId: 'f6',
      friendId: 'u_yuki',
      savedAt: DateTime(2026, 5, 8),
      note: '永康橘貓 — 看完想自己也去坐 10 分鐘',
    ),
    WantToGoEntry(
      fragmentId: 'f10',
      friendId: 'u_yuki',
      savedAt: DateTime(2026, 5, 6),
      note: null,
    ),
    WantToGoEntry(
      fragmentId: 'f7',
      friendId: 'u_kai',
      savedAt: DateTime(2026, 5, 5),
      note: '南機場剁雞肉聲音收藏，去現場感受一次',
    ),
  ];

  final List<CoTaskEntry> _coTasks = [
    CoTaskEntry(
      taskId: 't5',
      friendId: 'u_lin',
      status: CoTaskStatus.accepted,
      invitedAt: DateTime(2026, 5, 7),
    ),
    CoTaskEntry(
      taskId: 't9',
      friendId: 'u_anna',
      status: CoTaskStatus.invited,
      invitedAt: DateTime(2026, 5, 8),
    ),
  ];

  @override
  Future<List<Friend>> friends() async => List.unmodifiable(_friends);

  @override
  Future<List<Friend>> suggested() async => List.unmodifiable(_suggested);

  @override
  Future<void> toggleFollow(String friendId) async {
    final inFriends = _friends.indexWhere((f) => f.id == friendId);
    if (inFriends >= 0) {
      final f = _friends[inFriends];
      _friends[inFriends] = Friend(
        id: f.id,
        displayName: f.displayName,
        avatarUrl: f.avatarUrl,
        city: f.city,
        persona: f.persona,
        fragmentCount: f.fragmentCount,
        sharedThemes: f.sharedThemes,
        followingMe: f.followingMe,
        iAmFollowing: !f.iAmFollowing,
        lastActiveAt: f.lastActiveAt,
      );
      return;
    }
    final inSugg = _suggested.indexWhere((f) => f.id == friendId);
    if (inSugg >= 0) {
      final f = _suggested[inSugg];
      _suggested[inSugg] = Friend(
        id: f.id,
        displayName: f.displayName,
        avatarUrl: f.avatarUrl,
        city: f.city,
        persona: f.persona,
        fragmentCount: f.fragmentCount,
        sharedThemes: f.sharedThemes,
        followingMe: f.followingMe,
        iAmFollowing: !f.iAmFollowing,
        lastActiveAt: f.lastActiveAt,
      );
    }
  }

  @override
  Future<List<WantToGoEntry>> wantToGo() async =>
      List.unmodifiable(_wantToGo);

  @override
  Future<void> addToWantToGo(String fragmentId, {String? note}) async {
    if (_wantToGo.any((e) => e.fragmentId == fragmentId)) return;
    _wantToGo.insert(
      0,
      WantToGoEntry(
        fragmentId: fragmentId,
        savedAt: DateTime.now(),
        note: note,
      ),
    );
  }

  @override
  Future<void> removeFromWantToGo(String fragmentId) async {
    _wantToGo.removeWhere((e) => e.fragmentId == fragmentId);
  }

  @override
  Future<bool> isInWantToGo(String fragmentId) async =>
      _wantToGo.any((e) => e.fragmentId == fragmentId);

  @override
  Future<List<CoTaskEntry>> coTasks() async => List.unmodifiable(_coTasks);

  @override
  Future<void> inviteCoTask(String taskId, String friendId) async {
    if (_coTasks.any((e) => e.taskId == taskId && e.friendId == friendId)) {
      return;
    }
    _coTasks.add(
      CoTaskEntry(
        taskId: taskId,
        friendId: friendId,
        status: CoTaskStatus.invited,
        invitedAt: DateTime.now(),
      ),
    );
  }
}
