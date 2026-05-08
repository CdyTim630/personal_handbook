import 'package:flutter/cupertino.dart';

import '../core/theme/app_colors.dart';
import 'collection/collection_page.dart';
import 'create_fragment/create_fragment_page.dart';
import 'feed/feed_page.dart';
import 'map/explore_map_page.dart';
import 'profile/profile_page.dart';
import 'today/today_page.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  final _controller = CupertinoTabController(initialIndex: 0);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onCreatePressed({bool quick = false}) {
    Navigator.of(context, rootNavigator: true).push(
      CupertinoPageRoute(
        fullscreenDialog: true,
        builder: (_) => CreateFragmentPage(quick: quick),
      ),
    );
  }

  void _onCreateLongPressed() {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: const Text('新增碎片'),
        message: const Text('要慢慢記，還是先存起來等等再補？'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.of(ctx).pop();
              _onCreatePressed();
            },
            child: const Text('完整收藏流程'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.of(ctx).pop();
              _onCreatePressed(quick: true);
            },
            child: const Text('快速儲存（之後再補）'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(ctx).pop(),
          isDefaultAction: true,
          child: const Text('取消'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CupertinoTabScaffold(
          controller: _controller,
          tabBar: CupertinoTabBar(
            backgroundColor:
                AppColors.surface.withValues(alpha: 0.92),
            activeColor: AppColors.primary,
            inactiveColor: AppColors.textTertiary,
            border: const Border(
              top: BorderSide(color: AppColors.divider, width: 0.4),
            ),
            height: 56,
            iconSize: 26,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.sun_min),
                activeIcon: Icon(CupertinoIcons.sun_min_fill),
                label: '今日',
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.map),
                activeIcon: Icon(CupertinoIcons.map_fill),
                label: '地圖',
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.square_grid_2x2),
                activeIcon: Icon(CupertinoIcons.square_grid_2x2_fill),
                label: '收藏',
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.heart),
                activeIcon: Icon(CupertinoIcons.heart_fill),
                label: '動態',
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.person),
                activeIcon: Icon(CupertinoIcons.person_fill),
                label: '我的',
              ),
            ],
          ),
          tabBuilder: (context, index) {
            return CupertinoTabView(
              builder: (_) => switch (index) {
                0 => const TodayPage(),
                1 => const ExploreMapPage(),
                2 => const CollectionPage(),
                3 => const FeedPage(),
                4 => const ProfilePage(),
                _ => const TodayPage(),
              },
            );
          },
        ),
        Positioned(
          bottom: 76,
          right: 20,
          child: _CreateFab(
            onTap: _onCreatePressed,
            onLongPress: _onCreateLongPressed,
          ),
        ),
      ],
    );
  }
}

class _CreateFab extends StatelessWidget {
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  const _CreateFab({required this.onTap, this.onLongPress});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.35),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: const Icon(
          CupertinoIcons.add,
          color: AppColors.surface,
          size: 28,
        ),
      ),
    );
  }
}
