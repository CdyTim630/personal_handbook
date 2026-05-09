import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show SliverAppBar, FlexibleSpaceBar;
import 'package:flutter_map/flutter_map.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/app_services.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/app_privacy_badge.dart';
import '../../core/widgets/app_share_sheet.dart';
import '../../data/mock/mock_themes.dart';
import '../../domain/models/city_fragment.dart';
import '../share/fragment_share_card_page.dart';

class FragmentDetailPage extends StatelessWidget {
  final CityFragment fragment;
  const FragmentDetailPage({super.key, required this.fragment});

  void _openShareSheet(BuildContext context) {
    showAppShareSheet(
      context,
      title: '把這個碎片分享出去',
      subtitle: '別人看到的會根據可見性自動模糊位置。',
      primary: [
        AppShareOption(
          icon: CupertinoIcons.rectangle_on_rectangle_angled,
          label: '產生分享卡',
          color: AppColors.primary,
          onTap: () {
            Navigator.of(context).push(
              CupertinoPageRoute(
                fullscreenDialog: true,
                builder: (_) => FragmentShareCardPage(fragment: fragment),
              ),
            );
          },
        ),
        AppShareOption(
          icon: CupertinoIcons.link,
          label: '複製連結',
          color: AppColors.info,
          onTap: () {},
        ),
        AppShareOption(
          icon: CupertinoIcons.person_2_fill,
          label: '寄給朋友',
          color: AppColors.accent,
          onTap: () {},
        ),
        AppShareOption(
          icon: CupertinoIcons.bookmark,
          label: '加入想去',
          color: AppColors.success,
          onTap: () async {
            await context.services.social.addToWantToGo(fragment.id);
            if (!context.mounted) return;
            showCupertinoDialog(
              context: context,
              builder: (ctx) => CupertinoAlertDialog(
                title: const Text('加入想去清單'),
                content: const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text('在「我的 → 想去清單」可以隨時翻回來。'),
                ),
                actions: [
                  CupertinoDialogAction(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('好'),
                  ),
                ],
              ),
            );
          },
        ),
      ],
      secondary: [
        AppShareOption(
          icon: CupertinoIcons.heart,
          label: '收藏這個感覺',
          onTap: () {},
        ),
        AppShareOption(
          icon: CupertinoIcons.flag,
          label: '檢舉內容',
          color: AppColors.error,
          onTap: () {},
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('yyyy / MM / dd · HH:mm');
    final themes = fragment.themeIds.map(MockThemes.byId).toList();

    return CupertinoPageScaffold(
      backgroundColor: AppColors.background,
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: AppColors.background,
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: ClipOval(
                child: CupertinoButton(
                  padding: EdgeInsets.zero,
                  color: AppColors.surface.withValues(alpha: 0.85),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Icon(
                    CupertinoIcons.back,
                    color: AppColors.textPrimary,
                    size: 18,
                  ),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: ClipOval(
                  child: CupertinoButton(
                    padding: EdgeInsets.zero,
                    color: AppColors.surface.withValues(alpha: 0.85),
                    onPressed: () => _openShareSheet(context),
                    child: const Icon(
                      CupertinoIcons.share,
                      color: AppColors.textPrimary,
                      size: 18,
                    ),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: fragment.imageUrl != null
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        CachedNetworkImage(
                          imageUrl: fragment.imageUrl!,
                          fit: BoxFit.cover,
                          placeholder: (_, _) =>
                              Container(color: AppColors.primarySoft),
                          errorWidget: (_, _, _) =>
                              Container(color: AppColors.primarySoft),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppColors.background.withValues(alpha: 0.4),
                                AppColors.transparent,
                                AppColors.transparent,
                                AppColors.background,
                              ],
                              stops: const [0.0, 0.2, 0.6, 1.0],
                            ),
                          ),
                        ),
                      ],
                    )
                  : Container(color: AppColors.primarySoft),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.xxxl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ClipOval(
                        child: SizedBox(
                          width: 36,
                          height: 36,
                          child: fragment.userAvatarUrl != null
                              ? CachedNetworkImage(
                                  imageUrl: fragment.userAvatarUrl!,
                                  fit: BoxFit.cover,
                                  errorWidget: (_, _, _) => Container(
                                      color: AppColors.primaryLight),
                                )
                              : Container(color: AppColors.primaryLight),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              fragment.userDisplayName,
                              style: AppTextStyles.body.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              df.format(fragment.createdAt),
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                      AppPrivacyBadge(visibility: fragment.visibility),
                      const SizedBox(width: 6),
                      AppChip(
                        label: '追蹤',
                        color: AppColors.primary,
                        tonal: false,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(fragment.title, style: AppTextStyles.heroTitle),
                  const SizedBox(height: AppSpacing.md),
                  Text(fragment.description, style: AppTextStyles.body),
                  const SizedBox(height: AppSpacing.lg),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: themes
                        .map((t) => AppChip(
                              label: t.name,
                              icon: t.icon,
                              color: t.color,
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  if (fragment.location != null) _miniMap(),
                  const SizedBox(height: AppSpacing.xl),
                  Text('反應', style: AppTextStyles.sectionTitle),
                  const SizedBox(height: AppSpacing.md),
                  _reactionsBlock(),
                  const SizedBox(height: AppSpacing.xl),
                  _meta(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniMap() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: SizedBox(
        height: 160,
        child: Stack(
          children: [
            FlutterMap(
              options: MapOptions(
                initialCenter: fragment.location!,
                initialZoom: 14,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.none,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png',
                  subdomains: const ['a', 'b', 'c', 'd'],
                  userAgentPackageName: 'com.cityfragments.app',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: fragment.location!,
                      width: 36,
                      height: 36,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.surface,
                            width: 3,
                          ),
                        ),
                        child: const Icon(
                          CupertinoIcons.location_fill,
                          color: AppColors.surface,
                          size: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Positioned(
              left: AppSpacing.md,
              bottom: AppSpacing.md,
              right: AppSpacing.md,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Row(
                  children: [
                    const Icon(
                      CupertinoIcons.location_solid,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        fragment.address ?? fragment.district,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const Icon(
                      CupertinoIcons.arrow_up_right,
                      size: 12,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _reactionsBlock() {
    final all = ['我懂', '想去', '太台北', '好溫柔', '下次帶我'];
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: all.map((label) {
        final count = fragment.reactions[label] ?? 0;
        final highlighted = count > 0;
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: highlighted
                ? AppColors.primary.withValues(alpha: 0.10)
                : AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppTextStyles.tag.copyWith(
                  color: highlighted
                      ? AppColors.primary
                      : AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (count > 0) ...[
                const SizedBox(width: 6),
                Text(
                  '$count',
                  style: AppTextStyles.tag.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _meta() {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      color: AppColors.surfaceAlt.withValues(alpha: 0.5),
      child: Column(
        children: [
          _metaRow('稀有度', _rarityLabel(fragment.rarity)),
          const SizedBox(height: 10),
          _metaRow('類型', _typeLabel(fragment.type)),
          const SizedBox(height: 10),
          _metaRow('行政區', fragment.district),
          const SizedBox(height: 10),
          _metaRow('可見性', _visibilityLabel(fragment.visibility)),
        ],
      ),
    );
  }

  Widget _metaRow(String label, String value) {
    return Row(
      children: [
        Text(label, style: AppTextStyles.caption),
        const Spacer(),
        Text(
          value,
          style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  String _rarityLabel(FragmentRarity r) => switch (r) {
        FragmentRarity.common => '普通',
        FragmentRarity.uncommon => '少見',
        FragmentRarity.rare => '稀有',
        FragmentRarity.mythic => '夢幻',
      };

  String _typeLabel(FragmentType t) => switch (t) {
        FragmentType.photo => '照片',
        FragmentType.text => '文字',
        FragmentType.place => '地點',
        FragmentType.audio => '聲音',
      };

  String _visibilityLabel(FragmentVisibility v) => switch (v) {
        FragmentVisibility.public => '公開',
        FragmentVisibility.friends => '朋友可見',
        FragmentVisibility.private => '私人',
      };
}
