import '../../domain/models/app_user.dart';
import '../../domain/repositories/user_repository.dart';
import '../mock/mock_user.dart';
import '../mock/taipei_districts.dart';

const _allDistrictNames = [
  '中山區',
  '大安區',
  '萬華區',
  '中正區',
  '信義區',
  '松山區',
  '士林區',
  '北投區',
  '內湖區',
  '文山區',
  '南港區',
  '大同區',
];

class MockUserRepository implements UserRepository {
  @override
  Future<AppUser> me() async => MockUser.me;

  @override
  Future<List<AppBadge>> myBadges() async => MockUser.badges;

  @override
  Future<DistrictExploration> myDistricts() async {
    // Static fallback used when callers want the canonical district list
    // without recomputing from fragments. Real district progress is now
    // computed by AchievementService.districts().
    final all = _allDistrictNames
        .map((name) => DistrictProgress(
              name: name,
              fragmentCount: 0,
              exploredRatio: 0,
              unlocked: TaipeiDistricts.all.any((d) => d.id == name),
            ))
        .toList();
    return DistrictExploration(
      all: all,
      unlocked: all.where((p) => p.unlocked).length,
      total: all.length,
    );
  }
}

const allTaipeiDistrictNames = _allDistrictNames;
