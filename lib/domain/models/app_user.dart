class AppUser {
  final String id;
  final String displayName;
  final String? avatarUrl;
  final String city;
  final String? bio;
  final String cityPersona;
  final int fragmentCount;
  final int taskCompletedCount;
  final int badgeCount;
  final int unlockedDistricts;
  final int totalDistricts;
  final int streakDays;
  final List<String> mostExploredDistricts;
  final List<String> favoriteThemeIds;

  const AppUser({
    required this.id,
    required this.displayName,
    this.avatarUrl,
    required this.city,
    this.bio,
    required this.cityPersona,
    required this.fragmentCount,
    required this.taskCompletedCount,
    required this.badgeCount,
    required this.unlockedDistricts,
    required this.totalDistricts,
    required this.streakDays,
    required this.mostExploredDistricts,
    required this.favoriteThemeIds,
  });
}

class AppBadge {
  final String id;
  final String name;
  final String description;
  final String iconName;
  final bool earned;
  final DateTime? earnedAt;

  const AppBadge({
    required this.id,
    required this.name,
    required this.description,
    required this.iconName,
    required this.earned,
    this.earnedAt,
  });
}
