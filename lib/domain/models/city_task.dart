class CityTask {
  final String id;
  final String title;
  final String description;
  final List<String> themeIds;
  final int difficulty;
  final int estimatedMinutes;
  final int rewardExp;
  final String? districtLimit;

  const CityTask({
    required this.id,
    required this.title,
    required this.description,
    required this.themeIds,
    required this.difficulty,
    required this.estimatedMinutes,
    required this.rewardExp,
    this.districtLimit,
  });
}
