import 'package:flutter/cupertino.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/warm_background.dart';
import '../main_scaffold.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _pageCtrl = PageController();
  int _index = 0;

  static const _slides = [
    (
      eyebrow: '城市碎片',
      title: '你真的熟悉\n你住的城市嗎？',
      body: '這個 App 不教你怎麼變強，\n只想陪你重新看一遍每天經過的地方。',
      icon: CupertinoIcons.eye,
      color: AppColors.primary,
    ),
    (
      eyebrow: '一天一個小任務',
      title: '把那些被忽略的角落，\n收集起來。',
      body: '老招牌、雨天騎樓、深夜便利商店、\n一隻不打擾你的街貓。',
      icon: CupertinoIcons.tag,
      color: AppColors.accent,
    ),
    (
      eyebrow: '慢慢累積',
      title: '一張一張，\n變成你的城市圖鑑。',
      body: '12 個主題、12 個行政區，\n慢慢解鎖一個只屬於你的台北。',
      icon: CupertinoIcons.square_grid_2x2,
      color: AppColors.success,
    ),
    (
      eyebrow: '從今天開始',
      title: '一點一點，\n收集你的台北。',
      body: '第一個碎片不用多遠。\n抬頭看一下，就好。',
      icon: CupertinoIcons.sparkles,
      color: AppColors.primary,
    ),
  ];

  void _next() {
    if (_index < _slides.length - 1) {
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOut,
      );
    } else {
      Navigator.of(context).pushReplacement(
        CupertinoPageRoute(builder: (_) => const MainScaffold()),
      );
    }
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: AppColors.background,
      child: WarmBackground(
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: CupertinoButton(
                  onPressed: () => Navigator.of(context).pushReplacement(
                    CupertinoPageRoute(
                        builder: (_) => const MainScaffold()),
                  ),
                  child: Text(
                    '跳過',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageCtrl,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemCount: _slides.length,
                  itemBuilder: (_, i) => _Slide(slide: _slides[i]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _slides.length,
                        (i) => AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: i == _index ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _index
                                ? AppColors.primary
                                : AppColors.divider,
                            borderRadius:
                                BorderRadius.circular(AppRadius.pill),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      text: _index == _slides.length - 1
                          ? '開始收集'
                          : '繼續',
                      icon: _index == _slides.length - 1
                          ? CupertinoIcons.sparkles
                          : CupertinoIcons.arrow_right,
                      fullWidth: true,
                      onPressed: _next,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  final ({
    String eyebrow,
    String title,
    String body,
    IconData icon,
    Color color,
  }) slide;

  const _Slide({required this.slide});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: slide.color,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: [
                BoxShadow(
                  color: slide.color.withValues(alpha: 0.35),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(slide.icon, size: 38, color: AppColors.surface),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            slide.eyebrow.toUpperCase(),
            style: AppTextStyles.eyebrow.copyWith(color: slide.color),
          ),
          const SizedBox(height: 12),
          Text(slide.title, style: AppTextStyles.heroTitle),
          const SizedBox(height: AppSpacing.md),
          Text(
            slide.body,
            style: AppTextStyles.body.copyWith(
              color: AppColors.textSecondary,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }
}
