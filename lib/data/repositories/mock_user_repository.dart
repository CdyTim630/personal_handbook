import '../../domain/models/app_user.dart';
import '../../domain/repositories/user_repository.dart';
import '../mock/mock_user.dart';

class MockUserRepository implements UserRepository {
  @override
  Future<AppUser> me() async => MockUser.me;

  @override
  Future<List<AppBadge>> myBadges() async => MockUser.badges;

  @override
  Future<DistrictExploration> myDistricts() async {
    final districts = const [
      ('中山區', 8, 0.62, true),
      ('大安區', 6, 0.48, true),
      ('萬華區', 4, 0.35, true),
      ('中正區', 5, 0.40, true),
      ('信義區', 2, 0.18, true),
      ('松山區', 1, 0.10, true),
      ('士林區', 2, 0.16, true),
      ('北投區', 0, 0.0, false),
      ('內湖區', 0, 0.0, false),
      ('文山區', 0, 0.0, false),
      ('南港區', 0, 0.0, false),
      ('大同區', 0, 0.0, false),
    ];
    return DistrictExploration(
      all: districts
          .map((r) => DistrictProgress(
                name: r.$1,
                fragmentCount: r.$2,
                exploredRatio: r.$3,
                unlocked: r.$4,
              ))
          .toList(),
      unlocked: districts.where((r) => r.$4).length,
      total: districts.length,
    );
  }
}
