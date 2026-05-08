import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';

import '../../core/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../data/mock/mock_themes.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/city_fragment.dart';

class PublicProfilePreviewPage extends StatelessWidget {
  const PublicProfilePreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      bottomSafeArea: false,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: AppColors.background.withValues(alpha: 0.85),
        border: null,
        middle: Text('公開圖鑑預覽',
            style: AppTextStyles.sectionTitle),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () {},
          child: Text(
            '編輯',
            style: AppTextStyles.button.copyWith(
              color: AppColors.primary,
              fontSize: 15,
            ),
          ),
        ),
      ),
      child: FutureBuilder<_PublicProfileData>(
        future: _load(context),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CupertinoActivityIndicator());
          }
          final d = snap.data!;
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.xxxl,
            ),
            children: [
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                color: AppColors.warning.withValues(alpha: 0.10),
                child: Row(
                  children: [
                    const Icon(
                      CupertinoIcons.eye,
                      color: AppColors.warning,
                      size: 16,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        '這是朋友打開你連結時看到的內容。私人碎片不會出現在這裡。',
                        style: AppTextStyles.caption,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _profileBlock(d.user),
              const SizedBox(height: AppSpacing.lg),
              Text('${d.user.displayName} 收藏的台北',
                  style: AppTextStyles.sectionTitle),
              const SizedBox(height: AppSpacing.md),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 6,
                  mainAxisSpacing: 6,
                  childAspectRatio: 1,
                ),
                itemCount: d.publicFragments.length,
                itemBuilder: (_, i) => _PublicThumb(
                  fragment: d.publicFragments[i],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                text: '邀請朋友來看你的台北',
                icon: CupertinoIcons.share,
                fullWidth: true,
                onPressed: () {},
              ),
            ],
          );
        },
      ),
    );
  }

  Future<_PublicProfileData> _load(BuildContext context) async {
    final s = context.services;
    final user = await s.users.me();
    final all = await s.fragments.mine();
    final pub = all
        .where((f) => f.visibility != FragmentVisibility.private)
        .toList();
    return _PublicProfileData(user: user, publicFragments: pub);
  }

  Widget _profileBlock(AppUser user) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg + 2),
      child: Column(
        children: [
          Row(
            children: [
              ClipOval(
                child: SizedBox(
                  width: 60,
                  height: 60,
                  child: user.avatarUrl != null
                      ? CachedNetworkImage(
                          imageUrl: user.avatarUrl!,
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
                    Text(user.displayName, style: AppTextStyles.cardTitle),
                    const SizedBox(height: 2),
                    Text(
                      user.cityPersona,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              AppChip(
                label: '+ 追蹤',
                color: AppColors.primary,
                tonal: false,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _miniStat('${user.fragmentCount}', '碎片'),
              _miniStat('${user.unlockedDistricts}', '行政區'),
              _miniStat('${user.badgeCount}', '徽章'),
              _miniStat('${user.streakDays}', '連續天'),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: user.favoriteThemeIds.map((id) {
              final t = MockThemes.byId(id);
              return AppChip(
                label: t.name,
                icon: t.icon,
                color: t.color,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String value, String label) {
    return Column(
      children: [
        Text(value, style: AppTextStyles.cardTitle),
        const SizedBox(height: 2),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }
}

class _PublicProfileData {
  final AppUser user;
  final List<CityFragment> publicFragments;
  _PublicProfileData({required this.user, required this.publicFragments});
}

class _PublicThumb extends StatelessWidget {
  final CityFragment fragment;
  const _PublicThumb({required this.fragment});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: fragment.imageUrl != null
          ? CachedNetworkImage(
              imageUrl: fragment.imageUrl!,
              fit: BoxFit.cover,
              placeholder: (_, _) =>
                  Container(color: AppColors.primarySoft),
              errorWidget: (_, _, _) =>
                  Container(color: AppColors.primarySoft),
            )
          : Container(color: AppColors.primarySoft),
    );
  }
}
