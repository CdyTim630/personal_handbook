import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/city_illustration.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/city_fragment.dart';

class DexShareCardPage extends StatelessWidget {
  final AppUser user;
  final List<CityFragment> highlights;

  const DexShareCardPage({
    super.key,
    required this.user,
    required this.highlights,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: AppColors.ink,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: AppColors.ink,
        border: null,
        middle: Text(
          '分享我的圖鑑',
          style: AppTextStyles.sectionTitle
              .copyWith(color: AppColors.surface),
        ),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.of(context).pop(),
          child:
              const Icon(CupertinoIcons.xmark, color: AppColors.surface),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 9 / 16,
                    child: RepaintBoundary(
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius:
                              BorderRadius.circular(AppRadius.xxl),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.ink.withValues(alpha: 0.4),
                              blurRadius: 32,
                              offset: const Offset(0, 14),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            const Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              child: SizedBox(
                                height: 220,
                                child: CityIllustration(
                                  scene: CityScene.morningSkyline,
                                ),
                              ),
                            ),
                            Positioned.fill(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      AppColors.transparent,
                                      AppColors.surface
                                          .withValues(alpha: 0.0),
                                      AppColors.surface,
                                    ],
                                    stops: const [0.0, 0.30, 0.55],
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '城市碎片',
                                    style: AppTextStyles.eyebrow.copyWith(
                                      color: AppColors.surface,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${user.displayName}的台北',
                                    style:
                                        AppTextStyles.heroTitle.copyWith(
                                      color: AppColors.surface,
                                      fontSize: 26,
                                    ),
                                  ),
                                  const Spacer(),
                                  _statRow(
                                    label: '城市碎片',
                                    value: '${user.fragmentCount}',
                                  ),
                                  _statRow(
                                    label: '解鎖行政區',
                                    value:
                                        '${user.unlockedDistricts} / ${user.totalDistricts}',
                                  ),
                                  _statRow(
                                    label: '本週人格',
                                    value: user.cityPersona,
                                  ),
                                  _statRow(
                                    label: '連續探索',
                                    value: '${user.streakDays} 天',
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  if (highlights.isNotEmpty)
                                    SizedBox(
                                      height: 64,
                                      child: Row(
                                        children: highlights
                                            .take(4)
                                            .map((f) => Expanded(
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets
                                                            .only(right: 6),
                                                    child: ClipRRect(
                                                      borderRadius:
                                                          BorderRadius
                                                              .circular(
                                                                  AppRadius
                                                                      .sm),
                                                      child: f.imageUrl !=
                                                              null
                                                          ? CachedNetworkImage(
                                                              imageUrl: f
                                                                  .imageUrl!,
                                                              fit: BoxFit
                                                                  .cover,
                                                              placeholder:
                                                                  (_, _) =>
                                                                      Container(
                                                                color: AppColors
                                                                    .primarySoft,
                                                              ),
                                                              errorWidget:
                                                                  (_, _, _) =>
                                                                      Container(
                                                                color: AppColors
                                                                    .primarySoft,
                                                              ),
                                                            )
                                                          : Container(
                                                              color: AppColors
                                                                  .primarySoft,
                                                            ),
                                                    ),
                                                  ),
                                                ))
                                            .toList(),
                                      ),
                                    ),
                                  const SizedBox(height: AppSpacing.lg),
                                  Row(
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: AppColors.primary,
                                          borderRadius:
                                              BorderRadius.circular(
                                                  AppRadius.sm),
                                        ),
                                        child: const Icon(
                                          CupertinoIcons.qrcode,
                                          color: AppColors.surface,
                                          size: 22,
                                        ),
                                      ),
                                      const SizedBox(
                                          width: AppSpacing.sm),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '掃 QR 看完整圖鑑',
                                              style: AppTextStyles.caption
                                                  .copyWith(
                                                fontWeight: FontWeight.w600,
                                                color: AppColors
                                                    .textPrimary,
                                              ),
                                            ),
                                            Text(
                                              'cityfragments.app/u/me',
                                              style: AppTextStyles.caption,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: '存到相簿',
                      icon: CupertinoIcons.square_arrow_down,
                      style: AppButtonStyle.outlined,
                      fullWidth: true,
                      color: AppColors.surface,
                      onPressed: () {},
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppButton(
                      text: '分享連結',
                      icon: CupertinoIcons.link,
                      fullWidth: true,
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statRow({required String label, required String value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Text(
            label,
            style: AppTextStyles.body.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: AppTextStyles.cardTitle.copyWith(
              fontSize: 17,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
