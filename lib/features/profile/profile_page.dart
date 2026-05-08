import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';

import '../../core/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_share_sheet.dart';
import '../../core/widgets/section_header.dart';
import '../../data/mock/mock_themes.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/city_fragment.dart';
import '../fragment_detail/fragment_detail_page.dart';
import '../share/dex_share_card_page.dart';
import '../share/public_profile_preview_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<_ProfileData> _data;

  @override
  void initState() {
    super.initState();
    _data = _load();
  }

  Future<_ProfileData> _load() async {
    final s = context.services;
    final user = await s.users.me();
    final mine = await s.fragments.mine();
    return _ProfileData(user: user, mine: mine);
  }

  void _openShareSheet(_ProfileData d) {
    showAppShareSheet(
      context,
      title: '把你的圖鑑分享出去',
      subtitle: '只會包含公開或朋友可見的內容。',
      primary: [
        AppShareOption(
          icon: CupertinoIcons.rectangle_on_rectangle_angled,
          label: '產生圖鑑卡',
          color: AppColors.primary,
          onTap: () {
            Navigator.of(context).push(
              CupertinoPageRoute(
                fullscreenDialog: true,
                builder: (_) => DexShareCardPage(
                  user: d.user,
                  highlights: d.mine,
                ),
              ),
            );
          },
        ),
        AppShareOption(
          icon: CupertinoIcons.eye,
          label: '公開預覽',
          color: AppColors.info,
          onTap: () {
            Navigator.of(context).push(
              CupertinoPageRoute(
                builder: (_) => const PublicProfilePreviewPage(),
              ),
            );
          },
        ),
        AppShareOption(
          icon: CupertinoIcons.qrcode,
          label: '我的 QR',
          color: AppColors.accent,
          onTap: () => _showQrSheet(d.user),
        ),
        AppShareOption(
          icon: CupertinoIcons.link,
          label: '複製連結',
          color: AppColors.success,
          onTap: () {},
        ),
      ],
      secondary: [
        AppShareOption(
          icon: CupertinoIcons.person_2,
          label: '邀請朋友來收集',
          onTap: () {},
        ),
        AppShareOption(
          icon: CupertinoIcons.gift,
          label: '送 1 份新手任務包',
          onTap: () {},
        ),
      ],
    );
  }

  void _showQrSheet(AppUser user) {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => Container(
        margin: const EdgeInsets.all(AppSpacing.md),
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(user.displayName, style: AppTextStyles.cardTitle),
              const SizedBox(height: 4),
              Text('cityfragments.app/u/me', style: AppTextStyles.caption),
              const SizedBox(height: AppSpacing.lg),
              Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: AppColors.divider,
                    width: 0.8,
                  ),
                ),
                child: const Center(
                  child: Icon(
                    CupertinoIcons.qrcode,
                    size: 180,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                '朋友掃這個 QR 就能看到你的台北。',
                style: AppTextStyles.bodySoft,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              CupertinoButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('完成'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      bottomSafeArea: false,
      child: FutureBuilder<_ProfileData>(
        future: _data,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CupertinoActivityIndicator());
          }
          final d = snap.data!;
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    0,
                  ),
                  child: _profileHeader(d),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    0,
                  ),
                  child: _PersonaCard(user: d.user),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    0,
                  ),
                  child: _StatsRow(user: d.user),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    0,
                  ),
                  child: _ShareEntries(onShare: () => _openShareSheet(d)),
                ),
              ),
              SliverToBoxAdapter(
                child: SectionHeader(
                  eyebrow: '我的收藏',
                  title: '${d.mine.length} 個城市碎片',
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                ),
                sliver: SliverGrid.builder(
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: AppSpacing.md,
                    mainAxisSpacing: AppSpacing.md,
                    childAspectRatio: 0.78,
                  ),
                  itemCount: d.mine.length,
                  itemBuilder: (_, i) =>
                      _MineThumb(fragment: d.mine[i], onTap: () {
                    Navigator.of(context).push(
                      CupertinoPageRoute(
                        builder: (_) =>
                            FragmentDetailPage(fragment: d.mine[i]),
                      ),
                    );
                  }),
                ),
              ),
              const SliverToBoxAdapter(
                child: SizedBox(height: AppSpacing.xxxl + AppSpacing.xl),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _profileHeader(_ProfileData d) {
    return Row(
      children: [
        ClipOval(
          child: SizedBox(
            width: 60,
            height: 60,
            child: d.user.avatarUrl != null
                ? CachedNetworkImage(
                    imageUrl: d.user.avatarUrl!,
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
              Text(d.user.displayName, style: AppTextStyles.pageTitle),
              const SizedBox(height: 2),
              Text(
                d.user.bio ?? '',
                style: AppTextStyles.bodySoft,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        CupertinoButton(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          color: AppColors.surface,
          onPressed: () => _openShareSheet(d),
          child: const Icon(
            CupertinoIcons.share,
            color: AppColors.textPrimary,
            size: 18,
          ),
        ),
      ],
    );
  }
}

class _ProfileData {
  final AppUser user;
  final List<CityFragment> mine;
  _ProfileData({required this.user, required this.mine});
}

class _PersonaCard extends StatelessWidget {
  final AppUser user;
  const _PersonaCard({required this.user});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg + 2),
      color: AppColors.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '本週人格',
            style: AppTextStyles.eyebrow.copyWith(
              color: AppColors.surface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(CupertinoIcons.compass,
                  color: AppColors.surface, size: 28),
              const SizedBox(width: 10),
              Text(
                user.cityPersona,
                style: AppTextStyles.heroTitle.copyWith(
                  color: AppColors.surface,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '你最常停下來看的，是那些看起來沒什麼但藏著故事的角落。',
            style: AppTextStyles.bodySoft.copyWith(
              color: AppColors.surface.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ...user.favoriteThemeIds.map((id) {
                final t = MockThemes.byId(id);
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(t.icon, color: AppColors.surface, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        t.name,
                        style: AppTextStyles.tag.copyWith(
                          color: AppColors.surface,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              ...user.mostExploredDistricts.map((d) => AppChip(
                    label: d,
                    color: AppColors.surface,
                    tonal: true,
                  )),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final AppUser user;
  const _StatsRow({required this.user});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _stat('${user.fragmentCount}', '碎片')),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: _stat('${user.streakDays}', '連續天數')),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: _stat('${user.badgeCount}', '徽章')),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _stat(
              '${user.unlockedDistricts}/${user.totalDistricts}', '行政區'),
        ),
      ],
    );
  }

  Widget _stat(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
            color: AppColors.divider.withValues(alpha: 0.6), width: 0.6),
      ),
      child: Column(
        children: [
          Text(value, style: AppTextStyles.cardTitle),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

class _ShareEntries extends StatelessWidget {
  final VoidCallback onShare;
  const _ShareEntries({required this.onShare});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: onShare,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.softCoral.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Row(
                children: [
                  const Icon(
                    CupertinoIcons.rectangle_on_rectangle_angled,
                    color: AppColors.accent,
                    size: 18,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '分享圖鑑',
                          style: AppTextStyles.body
                              .copyWith(fontWeight: FontWeight.w600),
                        ),
                        Text('做成卡片或連結',
                            style: AppTextStyles.caption),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                CupertinoPageRoute(
                  builder: (_) => const PublicProfilePreviewPage(),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.mistBlue.withValues(alpha: 0.30),
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Row(
                children: [
                  const Icon(
                    CupertinoIcons.eye,
                    color: AppColors.info,
                    size: 18,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '公開預覽',
                          style: AppTextStyles.body
                              .copyWith(fontWeight: FontWeight.w600),
                        ),
                        Text('看別人會看到什麼',
                            style: AppTextStyles.caption),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MineThumb extends StatelessWidget {
  final CityFragment fragment;
  final VoidCallback onTap;
  const _MineThumb({required this.fragment, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (fragment.imageUrl != null)
              CachedNetworkImage(
                imageUrl: fragment.imageUrl!,
                fit: BoxFit.cover,
                placeholder: (_, _) =>
                    Container(color: AppColors.primarySoft),
                errorWidget: (_, _, _) =>
                    Container(color: AppColors.primarySoft),
              )
            else
              Container(color: AppColors.primarySoft),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.transparent,
                      AppColors.textPrimary.withValues(alpha: 0.55),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fragment.title,
                    style: AppTextStyles.cardTitle.copyWith(
                      color: AppColors.surface,
                      fontSize: 15,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    fragment.district,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.surface.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
