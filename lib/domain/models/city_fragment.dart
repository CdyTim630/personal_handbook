import 'package:latlong2/latlong.dart';

enum FragmentType { photo, place, text, audio }

enum FragmentVisibility { private, friends, public }

enum FragmentRarity { common, uncommon, rare, mythic }

class CityFragment {
  final String id;
  final String userId;
  final String userDisplayName;
  final String? userAvatarUrl;
  final String title;
  final String description;
  final FragmentType type;
  final String? imageUrl;
  final LatLng? location;
  final String? address;
  final String district;
  final List<String> themeIds;
  final String? taskId;
  final FragmentVisibility visibility;
  final FragmentRarity rarity;
  final DateTime createdAt;
  final Map<String, int> reactions;

  const CityFragment({
    required this.id,
    required this.userId,
    required this.userDisplayName,
    this.userAvatarUrl,
    required this.title,
    required this.description,
    required this.type,
    this.imageUrl,
    this.location,
    this.address,
    required this.district,
    required this.themeIds,
    this.taskId,
    this.visibility = FragmentVisibility.public,
    this.rarity = FragmentRarity.common,
    required this.createdAt,
    this.reactions = const {},
  });
}
