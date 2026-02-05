import 'package:flutter/material.dart';

/// App核心配色系统
/// 基于图片1的赛博朋克夜景城市风格提取
class AppColors {
  AppColors._();

  // ==================== 5种主题配色 ====================

  /// 配色1: 星空紫 (Starry Purple)
  /// 用途: 时间线主色调、重要按钮、回忆标记
  static const Color starryPurple = Color(0xFF6366F1);
  static const Color starryPurpleDark = Color(0xFF4F46E5);
  static const Color starryPurpleLight = Color(0xFF818CF8);
  static const Color starryPurpleAccent = Color(0xFFA5B4FC);

  /// 配色2: 深海蓝 (Deep Ocean)
  /// 用途: 编辑按钮、交互元素、链接
  static const Color deepOcean = Color(0xFF0EA5E9);
  static const Color deepOceanDark = Color(0xFF0284C7);
  static const Color deepOceanLight = Color(0xFF38BDF8);
  static const Color deepOceanAccent = Color(0xFF7DD3FC);

  /// 别名: oceanBlue
  static const Color oceanBlue = Color(0xFF0EA5E9);

  /// 配色: 森林绿 (Forest Green)
  static const Color forestGreen = Color(0xFF22C55E);

  /// 配色3: 琥珀暖橙 (Amber Warmth)
  /// 用途: 强调色、标签、高亮、温暖回忆
  static const Color amberWarmth = Color(0xFFF59E0B);
  static const Color amberWarmthDark = Color(0xFFD97706);
  static const Color amberWarmthLight = Color(0xFFFBBF24);
  static const Color amberWarmthAccent = Color(0xFFFCD34D);

  /// 配色4: 霓虹青绿 (Neon Teal)
  /// 用途: 成功状态、次要按钮、装饰元素
  static const Color neonTeal = Color(0xFF14B8A6);
  static const Color neonTealDark = Color(0xFF0D9488);
  static const Color neonTealLight = Color(0xFF2DD4BF);
  static const Color neonTealAccent = Color(0xFF5EEAD4);

  /// 配色5: 玫瑰粉紫 (Rose Pink)
  /// 用途: 特殊标记、情感元素、浪漫回忆
  static const Color rosePink = Color(0xFFEC4899);
  static const Color rosePinkDark = Color(0xFFDB2777);
  static const Color rosePinkLight = Color(0xFFF472B6);
  static const Color rosePinkAccent = Color(0xFFFBCFE8);

  // ==================== 深色背景系统 ====================

  /// 主背景色 - 模拟夜空
  static const Color darkBackground = Color(0xFF0F172A);

  /// 次级背景色 - 模拟城市夜景
  static const Color darkSurface = Color(0xFF1E293B);

  /// 三级背景色
  static const Color darkSurfaceVariant = Color(0xFF334155);

  /// 最深背景色
  static const Color darkBackgroundDeep = Color(0xFF020617);

  // ==================== 玻璃拟态效果 ====================

  /// 玻璃白色 - 用于半透明卡片
  static const Color glassWhite = Color(0x1AFFFFFF);

  /// 玻璃边框
  static const Color glassBorder = Color(0x33FFFFFF);

  /// 玻璃阴影
  static const Color glassShadow = Color(0x40000000);

  /// 高斯模糊背景
  static const Color blurBackground = Color(0xB30F172A);

  // ==================== 文字颜色 ====================

  /// 主文字 - 白色
  static const Color textPrimary = Color(0xFFFFFFFF);

  /// 次级文字 - 浅灰
  static const Color textSecondary = Color(0xB3FFFFFF);

  /// 三级文字 - 深灰
  static const Color textTertiary = Color(0x80FFFFFF);

  /// 禁用文字
  static const Color textDisabled = Color(0x4DFFFFFF);

  /// 深色文字（用于浅色背景）
  static const Color textDark = Color(0xFF0F172A);

  // ==================== 功能色 ====================

  /// 成功色
  static const Color success = Color(0xFF22C55E);

  /// 警告色
  static const Color warning = Color(0xFFF59E0B);

  /// 错误色
  static const Color error = Color(0xFFEF4444);

  /// 信息色
  static const Color info = Color(0xFF3B82F6);

  // ==================== 渐变预设 ====================

  /// 主背景渐变 - 模拟夜空到城市
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF0F172A),
      Color(0xFF1E293B),
      Color(0xFF0F172A),
    ],
  );

  /// 星空渐变
  static const LinearGradient starryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF6366F1),
      Color(0xFF818CF8),
    ],
  );

  /// 海洋渐变
  static const LinearGradient oceanGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0EA5E9),
      Color(0xFF38BDF8),
    ],
  );

  /// 暖阳渐变
  static const LinearGradient warmGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFF59E0B),
      Color(0xFFFBBF24),
    ],
  );

  /// 霓虹渐变
  static const LinearGradient neonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF14B8A6),
      Color(0xFF2DD4BF),
    ],
  );

  /// 玫瑰渐变
  static const LinearGradient roseGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFEC4899),
      Color(0xFFF472B6),
    ],
  );

  // ==================== 获取配色列表 ====================

  /// 获取所有主题色列表
  static List<Color> get themeColors => [
        starryPurple,
        deepOcean,
        amberWarmth,
        neonTeal,
        rosePink,
      ];

  /// 获取主题色名称
  static List<String> get themeColorNames => [
        '星空紫',
        '深海蓝',
        '琥珀橙',
        '霓虹青',
        '玫瑰粉',
      ];

  /// 根据索引获取颜色
  static Color getThemeColor(int index) {
    return themeColors[index % themeColors.length];
  }
}
