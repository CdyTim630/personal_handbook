import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';

import '../../core/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/section_header.dart';
import '../../data/mock/mock_themes.dart';
import '../../domain/models/friend.dart';

class FriendsPage extends StatefulWidget {
  const FriendsPage({super.key});

  @override
  State<FriendsPage> createState() => _FriendsPageState();
}

class _FriendsPageState extends State<FriendsPage> {
  Future<_FriendsData>? _data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data ??= _load();
  }

  Future<_FriendsData> _load() async {
    final s = context.services;
    final friends = await s.social.friends();
    final suggested = await s.social.suggested();
    return _FriendsData(friends: friends, suggested: suggested);
  }

  void _toggleFollow(String id) async {
    await context.services.social.toggleFollow(id);
    setState(() => _data = _load());
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      bottomSafeArea: false,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: AppColors.background.withValues(alpha: 0.85),
        border: null,
        middle: Text('朋友', style: AppTextStyles.sectionTitle),
      ),
      child: FutureBuilder<_FriendsData>(
        future: _data,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CupertinoActivityIndicator());
          }
          final d = snap.data!;
          return ListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.xxxl),
            children: [
              SectionHeader(
                eyebrow: '你追蹤中',
                title: '${d.friends.where((f) => f.iAmFollowing).length} 位朋友',
              ),
              ...d.friends.map((f) => Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg),
                    child: _FriendRow(
                      friend: f,
                      onToggle: () => _toggleFollow(f.id),
                    ),
                  )),
              if (d.suggested.isNotEmpty) ...[
                SectionHeader(
                  eyebrow: '你可能會喜歡',
                  title: '同城的人，跟你看一樣的東西',
                ),
                ...d.suggested.map((f) => Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg),
                      child: _FriendRow(
                        friend: f,
                        onToggle: () => _toggleFollow(f.id),
                      ),
                    )),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _FriendsData {
  final List<Friend> friends;
  final List<Friend> suggested;
  _FriendsData({required this.friends, required this.suggested});
}

class _FriendRow extends StatelessWidget {
  final Friend friend;
  final VoidCallback onToggle;

  const _FriendRow({required this.friend, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          ClipOval(
            child: SizedBox(
              width: 44,
              height: 44,
              child: friend.avatarUrl != null
                  ? CachedNetworkImage(
                      imageUrl: friend.avatarUrl!,
                      fit: BoxFit.cover,
                      placeholder: (_, _) =>
                          Container(color: AppColors.primarySoft),
                      errorWidget: (_, _, _) =>
                          Container(color: AppColors.primarySoft),
                    )
                  : Container(color: AppColors.primaryLight),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        friend.displayName,
                        style: AppTextStyles.body
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    if (friend.followingMe) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceAlt,
                          borderRadius:
                              BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          '追蹤你',
                          style: AppTextStyles.tag.copyWith(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${friend.persona} · ${friend.fragmentCount} 片',
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: friend.sharedThemes
                      .map(MockThemes.byId)
                      .map((t) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: t.color.withValues(alpha: 0.14),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                            ),
                            child: Text(
                              t.name,
                              style: AppTextStyles.tag.copyWith(
                                fontSize: 10,
                                color: t.color,
                              ),
                            ),
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          AppChip(
            label: friend.iAmFollowing ? '已追蹤' : '+ 追蹤',
            color:
                friend.iAmFollowing ? AppColors.textSecondary : AppColors.primary,
            tonal: friend.iAmFollowing,
            selected: !friend.iAmFollowing,
            onTap: onToggle,
          ),
        ],
      ),
    );
  }
}
