import 'package:flutter/cupertino.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/models/task_pack.dart';

class MockTaskPacks {
  static const List<TaskPack> all = [
    TaskPack(
      id: 'rainy_taipei',
      name: '雨天台北',
      tagline: '雨來了，城市才慢下來。',
      description: '雨天是台北最有層次的天氣。下雨那天打開這個包，跟著任務走，雨會比你想像中可愛。',
      icon: CupertinoIcons.cloud_rain,
      color: AppColors.rainBlue,
      districtFocus: null,
      estimatedDuration: '一個下雨的下午',
      highlights: [
        '7 個雨天才能完成的任務',
        '專屬的「雨天紀錄員」徽章',
        '完成後解鎖一張只給你的雨天分享卡',
      ],
      tasks: [
        TaskPackItem(
            title: '找一個躲雨的地方', hint: '騎樓、屋簷、便利商店外', themeId: 'rainy_taipei'),
        TaskPackItem(
            title: '拍一張雨後的路面', hint: '反光最美的那種', themeId: 'rainy_taipei'),
        TaskPackItem(
            title: '收集一個雨天的招牌', hint: '燈是亮的最好看', themeId: 'old_signboard'),
        TaskPackItem(
            title: '記錄一個躲雨的人',
            hint: '不要拍臉，拍感覺',
            themeId: 'rainy_taipei'),
        TaskPackItem(
            title: '找一個雨天才有的味道', hint: '泥土、木頭、咖啡', themeId: 'cafe'),
        TaskPackItem(
            title: '拍一張你想對未來自己說的雨天', hint: '為什麼今天值得記得', themeId: 'rainy_taipei'),
        TaskPackItem(
            title: '雨後的街貓', hint: '牠們會在乾的地方等你', themeId: 'street_cat'),
      ],
      price: TaskPackPrice.free,
    ),
    TaskPack(
      id: 'datong_afternoon',
      name: '大稻埕午後散步',
      tagline: '把一個下午留給老台北。',
      description: '從中藥行的味道、紅磚窗櫺，到夕陽下的淡水河岸。一個慢慢長出來的下午，給你老台北的節奏。',
      icon: CupertinoIcons.sun_min,
      color: AppColors.oldSign,
      districtFocus: '大同區',
      estimatedDuration: '3 小時',
      highlights: [
        '5 站老台北精選地點',
        '在地人推薦的非觀光路線',
        '完成後拿「大稻埕散步者」徽章',
      ],
      tasks: [
        TaskPackItem(
            title: '迪化街的招牌堆疊',
            hint: '一棟樓上會有 5 個以上招牌打架',
            themeId: 'old_signboard'),
        TaskPackItem(
            title: '一家中藥行的味道', hint: '不一定要拍照，可以是聲音', themeId: 'old_signboard'),
        TaskPackItem(
            title: '霞海城隍廟的氣氛', hint: '無論你信不信，都待 5 分鐘', themeId: 'alley'),
        TaskPackItem(
            title: '台北橋下的機車流', hint: '上班時間最壯觀', themeId: 'weird'),
        TaskPackItem(
            title: '淡水河岸的傍晚', hint: '17:30 之後，整片是金的', themeId: 'riverside'),
      ],
      price: TaskPackPrice(amount: 60),
    ),
    TaskPack(
      id: 'wanhua_old_taipei',
      name: '萬華老派散步',
      tagline: '一個城市最誠實的角落。',
      description: '艋舺、龍山寺、廣州街、青草巷、剝皮寮。萬華沒有要表演給你看，它就只是它自己。',
      icon: CupertinoIcons.flame,
      color: AppColors.error,
      districtFocus: '萬華區',
      estimatedDuration: '半天',
      highlights: [
        '6 個只有萬華有的場景',
        '在地阿伯背書的早餐店',
        '解鎖「萬華老派人」徽章',
      ],
      tasks: [
        TaskPackItem(
            title: '青草巷', hint: '老闆會請你聞一束你叫不出名字的草', themeId: 'old_signboard'),
        TaskPackItem(
            title: '剝皮寮的紅磚牆', hint: '陽光斜的時候最好看', themeId: 'alley'),
        TaskPackItem(
            title: '龍山寺的香煙', hint: '不一定要拜，看人就夠了', themeId: 'alley'),
        TaskPackItem(
            title: '康樂市場早餐', hint: '6:50 鹹豆漿是答案', themeId: 'breakfast'),
        TaskPackItem(
            title: '廣州街夜市的剉冰', hint: '芋頭芋圓加紅豆', themeId: 'market'),
        TaskPackItem(
            title: '一個讓你停下來的招牌', hint: '萬華的招牌最誠實', themeId: 'old_signboard'),
      ],
      price: TaskPackPrice(amount: 60),
    ),
    TaskPack(
      id: 'metro_red_line',
      name: '捷運紅線探索',
      tagline: '從淡水到象山，下一站隨你選。',
      description: '一張悠遊卡 + 一個下午 = 12 個你從沒下車過的站。每一站走 10 分鐘就回車上，下一站見。',
      icon: CupertinoIcons.tram_fill,
      color: AppColors.rainBlue,
      districtFocus: null,
      estimatedDuration: '一個悠遊卡有電的下午',
      highlights: [
        '12 個紅線站任務',
        '完成 6 站解鎖「紅線觀察員」',
        '完成 12 站解鎖「紅線通勤者 Lv.MAX」',
      ],
      tasks: [
        TaskPackItem(title: '淡水站 1 號出口的風', hint: '冬天最強', themeId: 'metro'),
        TaskPackItem(title: '紅樹林站的木棧道', hint: '一個人走也不寂寞', themeId: 'riverside'),
        TaskPackItem(title: '北投站的硫磺味', hint: '下車就能聞到', themeId: 'metro'),
        TaskPackItem(title: '士林站的夜市味道', hint: '不一定要吃', themeId: 'market'),
        TaskPackItem(title: '雙連站的早餐車', hint: '蛋餅 30 元', themeId: 'breakfast'),
        TaskPackItem(title: '中山站 4 號出口', hint: '書店、咖啡、唱片行', themeId: 'metro'),
        TaskPackItem(title: '台大醫院站的綠地', hint: '比你想像的安靜', themeId: 'alley'),
        TaskPackItem(title: '中正紀念堂的台灣藍鵲', hint: '14:00 之後會出現', themeId: 'street_cat'),
        TaskPackItem(title: '東門站的永康街', hint: '永康公園的傍晚', themeId: 'alley'),
        TaskPackItem(title: '大安站到信義安和的人潮', hint: '17:30', themeId: 'metro'),
        TaskPackItem(title: '信義安和的咖啡店', hint: '挑一家窗邊', themeId: 'cafe'),
        TaskPackItem(title: '象山站的夜景', hint: '20:00 之後', themeId: 'late_night'),
      ],
      price: TaskPackPrice.free,
    ),
  ];

  static TaskPack byId(String id) =>
      all.firstWhere((p) => p.id == id, orElse: () => all.first);
}
