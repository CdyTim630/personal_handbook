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
import '../../domain/services/achievement_service.dart';
import '../fragment_detail/fragment_detail_page.dart';
import '../recap/recap_page.dart';
import '../share/dex_share_card_page.dart';
import '../share/public_profile_preview_page.dart';
import '../social/friends_page.dart';
import '../social/want_to_go_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Future<_ProfileData>? _data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data ??= _load();
  }

  Future<_ProfileData> _load() async {
    final s = context.services;
    final user = await s.users.me();
    final mine = await s.fragments.mine();
    final snapshot = await s.achievements.snapshot();
    final persona = await s.achievements.persona();
    return _ProfileData(
      user: user,
      mine: mine,
      snapshot: snapshot,
      persona: persona,
    );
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
                  child: _PersonaCard(
                    persona: d.persona,
                    snapshot: d.snapshot,
                  ),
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
                  child: _StatsRow(snapshot: d.snapshot),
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
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    0,
                  ),
                  child: const _SocialEntries(),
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
  final AchievementSnapshot snapshot;
  final CityPersona persona;
  _ProfileData({
    required this.user,
    required this.mine,
    required this.snapshot,
    required this.persona,
  });
}

class _PersonaCard extends StatelessWidget {
  final CityPersona persona;
  final AchievementSnapshot snapshot;
  const _PersonaCard({required this.persona, required this.snapshot});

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
              Expanded(
                child: Text(
                  persona.name,
                  style: AppTextStyles.heroTitle.copyWith(
                    color: AppColors.surface,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            persona.description,
            style: AppTextStyles.bodySoft.copyWith(
              color: AppColors.surface.withValues(alpha: 0.92),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            persona.reason,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.surface.withValues(alpha: 0.75),
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ...snapshot.themeProgress.take(3).map((tp) {
                final t = MockThemes.byId(tp.theme.id);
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
                        '${t.name} · ${tp.count}',
                        style: AppTextStyles.tag.copyWith(
                          color: AppColors.surface,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              ...snapshot.districtProgress.take(3).map((d) => AppChip(
                    label: '${d.name} · ${d.count}',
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
  final AchievementSnapshot snapshot;
  const _StatsRow({required this.snapshot});

  @override
  Widget build(BuildContext context) {
    final districts = snapshot.districtProgress.length;
    return Row(
      children: [
        Expanded(child: _stat('${snapshot.totalFragments}', '碎片')),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: _stat('${snapshot.streak}', '連續天數')),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _stat(
            '${snapshot.earnedBadgeCount}/${snapshot.totalBadgeCount}',
            '徽章',
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: _stat('$districts', '已涉足區')),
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

  Widget _entry({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: iconColor, size: 18),
              const SizedBox(height: 8),
              Text(title,
                  style: AppTextStyles.body
                      .copyWith(fontWeight: FontWeight.w600, fontSize: 13)),
              Text(subtitle,
                  style: AppTextStyles.caption.copyWith(fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _entry(
          context: context,
          icon: CupertinoIcons.rectangle_on_rectangle_angled,
          iconColor: AppColors.accent,
          bgColor: AppColors.softCoral.withValues(alpha: 0.18),
          title: '分享圖鑑',
          subtitle: '做成卡片或連結',
          onTap: onShare,
        ),
        const SizedBox(width: AppSpacing.sm),
        _entry(
          context: context,
          icon: CupertinoIcons.eye,
          iconColor: AppColors.info,
          bgColor: AppColors.mistBlue.withValues(alpha: 0.30),
          title: '公開預覽',
          subtitle: '看別人會看到什麼',
          onTap: () => Navigator.of(context).push(
            CupertinoPageRoute(
              builder: (_) => const PublicProfilePreviewPage(),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        _entry(
          context: context,
          icon: CupertinoIcons.calendar,
          iconColor: AppColors.success,
          bgColor: AppColors.dawnGreen.withValues(alpha: 0.30),
          title: '回顧',
          subtitle: '本週/月/一年前',
          onTap: () => Navigator.of(context).push(
            CupertinoPageRoute(
              builder: (_) => const RecapPage(),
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

class _SocialEntries extends StatelessWidget {
  const _SocialEntries();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _entry(
            context,
            icon: CupertinoIcons.bookmark_fill,
            color: AppColors.success,
            title: '想去清單',
            subtitle: '朋友推坑你的地方',
            onTap: () => Navigator.of(context).push(
              CupertinoPageRoute(
                builder: (_) => const WantToGoPage(),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _entry(
            context,
            icon: CupertinoIcons.person_2_fill,
            color: AppColors.primary,
            title: '朋友',
            subtitle: '看誰也在收集',
            onTap: () => Navigator.of(context).push(
              CupertinoPageRoute(
                builder: (_) => const FriendsPage(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _entry(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: AppColors.divider.withValues(alpha: 0.6),
            width: 0.6,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(icon, color: color, size: 16),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: AppTextStyles.caption.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
            const Icon(CupertinoIcons.chevron_right,
                size: 12, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}
