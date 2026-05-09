import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/boundary_export.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_chip.dart';
import '../../data/mock/mock_themes.dart';
import '../../domain/models/city_fragment.dart';

class FragmentShareCardPage extends StatefulWidget {
  final CityFragment fragment;
  const FragmentShareCardPage({super.key, required this.fragment});

  @override
  State<FragmentShareCardPage> createState() =>
      _FragmentShareCardPageState();
}

class _FragmentShareCardPageState extends State<FragmentShareCardPage> {
  final _boundaryKey = GlobalKey();
  bool _busy = false;

  Future<void> _save() async {
    setState(() => _busy = true);
    final path = await captureBoundaryToFile(_boundaryKey,
        fileNamePrefix: 'fragment_${widget.fragment.id}');
    if (!mounted) return;
    setState(() => _busy = false);
    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('已儲存'),
        content: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            path == null
                ? '無法儲存，請再試一次。'
                : '已輸出 PNG：\n$path',
            textAlign: TextAlign.center,
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('好'),
          ),
        ],
      ),
    );
  }

  Future<void> _share() async {
    setState(() => _busy = true);
    final path = await captureBoundaryToFile(_boundaryKey,
        fileNamePrefix: 'fragment_${widget.fragment.id}');
    if (!mounted) return;
    setState(() => _busy = false);
    if (path == null) return;
    await sharePng(path,
        text: '一個城市碎片：${widget.fragment.title} · 來自城市碎片');
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('yyyy.MM.dd');
    final themes = widget.fragment.themeIds.map(MockThemes.byId).toList();

    return CupertinoPageScaffold(
      backgroundColor: AppColors.ink,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: AppColors.ink,
        border: null,
        middle: Text(
          '分享卡',
          style: AppTextStyles.sectionTitle
              .copyWith(color: AppColors.surface),
        ),
        previousPageTitle: '',
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.of(context).pop(),
          child: const Icon(CupertinoIcons.xmark,
              color: AppColors.surface),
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
                      key: _boundaryKey,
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
                        child: Column(
                          children: [
                            Expanded(
                              flex: 6,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  if (widget.fragment.imageUrl != null)
                                    CachedNetworkImage(
                                      imageUrl: widget.fragment.imageUrl!,
                                      fit: BoxFit.cover,
                                      placeholder: (_, _) => Container(
                                          color: AppColors.primarySoft),
                                      errorWidget: (_, _, _) => Container(
                                          color: AppColors.primarySoft),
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
                                            AppColors.ink
                                                .withValues(alpha: 0.55),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(
                                        AppSpacing.lg),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets
                                              .symmetric(
                                              horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: AppColors.surface
                                                .withValues(alpha: 0.85),
                                            borderRadius:
                                                BorderRadius.circular(
                                                    AppRadius.pill),
                                          ),
                                          child: Text(
                                            '城市碎片',
                                            style: AppTextStyles.tag
                                                .copyWith(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 1.2,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          widget.fragment.title,
                                          style: AppTextStyles.heroTitle
                                              .copyWith(
                                            color: AppColors.surface,
                                            fontSize: 26,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              flex: 4,
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.lg),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.fragment.description,
                                      style: AppTextStyles.body,
                                      maxLines: 4,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const Spacer(),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: themes
                                          .take(3)
                                          .map((t) => AppChip(
                                                label: t.name,
                                                icon: t.icon,
                                                color: t.color,
                                              ))
                                          .toList(),
                                    ),
                                    const SizedBox(height: AppSpacing.md),
                                    Row(
                                      children: [
                                        Container(
                                          width: 36,
                                          height: 36,
                                          decoration: BoxDecoration(
                                            color: AppColors.primary,
                                            borderRadius:
                                                BorderRadius.circular(
                                                    AppRadius.sm),
                                          ),
                                          child: const Icon(
                                            CupertinoIcons.qrcode,
                                            color: AppColors.surface,
                                            size: 18,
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
                                                widget.fragment.userDisplayName,
                                                style: AppTextStyles.caption
                                                    .copyWith(
                                                  fontWeight:
                                                      FontWeight.w600,
                                                  color: AppColors
                                                      .textPrimary,
                                                ),
                                              ),
                                              Text(
                                                '${widget.fragment.district} · ${df.format(widget.fragment.createdAt)}',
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
                      text: _busy ? '輸出中…' : '存到檔案',
                      icon: CupertinoIcons.square_arrow_down,
                      style: AppButtonStyle.outlined,
                      fullWidth: true,
                      color: AppColors.surface,
                      onPressed: _busy ? null : _save,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppButton(
                      text: '分享',
                      icon: CupertinoIcons.share,
                      fullWidth: true,
                      onPressed: _busy ? null : _share,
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
}
