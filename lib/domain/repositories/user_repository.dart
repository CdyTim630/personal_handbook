import '../models/app_user.dart';

abstract class UserRepository {
  Future<AppUser> me();
  Future<List<AppBadge>> myBadges();
  Future<DistrictExploration> myDistricts();
}

class DistrictExploration {
  final List<DistrictProgress> all;
  final int unlocked;
  final int total;

  const DistrictExploration({
    required this.all,
    required this.unlocked,
    required this.total,
  });
}

class DistrictProgress {
  final String name;
  final int fragmentCount;
  final double exploredRatio;
  final bool unlocked;

  const DistrictProgress({
    required this.name,
    required this.fragmentCount,
    required this.exploredRatio,
    required this.unlocked,
  });
}
