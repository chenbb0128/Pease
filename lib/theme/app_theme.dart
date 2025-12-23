import 'package:flutter/material.dart';

/// Pease 设计系统 - 参考界面风格
class AppTheme {
  // ============================================================
  // 强调色 - 绿色
  // ============================================================
  static const Color accent = Color(0xFF4CAF50);
  static const Color accentLight = Color(0xFF66BB6A);
  
  // ============================================================
  // 深色模式 - 统一深灰背景
  // ============================================================
  static const Color darkBg = Color(0xFF1A1A1A);
  static const Color darkCard = Color(0xFF252525);
  static const Color darkCardBorder = Color(0xFF333333);
  
  static const Color darkText1 = Color(0xDEFFFFFF);  // 主文字
  static const Color darkText2 = Color(0x8AFFFFFF);  // 次文字
  static const Color darkText3 = Color(0x52FFFFFF);  // 弱文字
  
  static const Color darkIcon = Color(0x8AFFFFFF);
  static const Color darkSliderTrack = Color(0xFF3A3A3A);
  
  // ============================================================
  // 浅色模式 - 顶部有绿色渐变
  // ============================================================
  static const Color lightBg = Color(0xFFF5F7F5);           // 略带绿的浅灰
  static const Color lightBgGreen = Color(0xFFE8F5E9);      // 淡绿色渐变
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightCardBorder = Color(0xFFE8E8E8);
  static const Color lightCardShadow = Color(0x0A000000);   // 极淡阴影
  
  static const Color lightText1 = Color(0xDE000000);  // 主文字 87% 不透明度
  static const Color lightText2 = Color(0xB3000000);  // 次文字 70% 不透明度（原来54%）
  static const Color lightText3 = Color(0x99000000);  // 弱文字 60% 不透明度（原来32%）
  
  static const Color lightIcon = Color(0xB3000000);   // 图标 70% 不透明度（原来54%）
  static const Color lightSliderTrack = Color(0xFFE0E0E0);
  
  // ============================================================
  // 间距
  // ============================================================
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s48 = 48;
  static const double s64 = 64;
  
  // ============================================================
  // 圆角
  // ============================================================
  static const double r8 = 8;
  static const double r12 = 12;
  static const double r16 = 16;
  static const double rFull = 100;
  
  // ============================================================
  // 颜色获取
  // ============================================================
  static Color bg(bool d) => d ? darkBg : lightBg;
  static Color card(bool d) => d ? darkCard : lightCard;
  static Color cardBorder(bool d) => d ? darkCardBorder : lightCardBorder;
  static Color text1(bool d) => d ? darkText1 : lightText1;
  static Color text2(bool d) => d ? darkText2 : lightText2;
  static Color text3(bool d) => d ? darkText3 : lightText3;
  static Color icon(bool d) => d ? darkIcon : lightIcon;
  static Color sliderTrack(bool d) => d ? darkSliderTrack : lightSliderTrack;
  
  // ============================================================
  // 卡片装饰
  // ============================================================
  static BoxDecoration cardDecoration(bool d) {
    if (d) {
      // 深色模式：边框
      return BoxDecoration(
        color: card(d),
        borderRadius: BorderRadius.circular(r12),
        border: Border.all(color: cardBorder(d), width: 1),
      );
    } else {
      // 浅色模式：白色卡片 + 柔和阴影
      return BoxDecoration(
        color: card(d),
        borderRadius: BorderRadius.circular(r12),
        boxShadow: const [
          BoxShadow(
            color: lightCardShadow,
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      );
    }
  }
  
  // ============================================================
  // Pill 按钮
  // ============================================================
  static BoxDecoration pillOutline(bool d) => BoxDecoration(
    color: Colors.transparent,
    borderRadius: BorderRadius.circular(rFull),
    border: Border.all(color: cardBorder(d), width: 1),
  );
  
  static BoxDecoration pillSelected(bool d) => BoxDecoration(
    color: accent.withOpacity(0.15),
    borderRadius: BorderRadius.circular(rFull),
    border: Border.all(color: accent.withOpacity(0.4), width: 1),
  );
  
  // ============================================================
  // Theme
  // ============================================================
  static ThemeData theme(bool d) => ThemeData(
    useMaterial3: true,
    brightness: d ? Brightness.dark : Brightness.light,
    scaffoldBackgroundColor: bg(d),
    fontFamily: 'Inter',
    colorScheme: d
        ? ColorScheme.dark(primary: accent, surface: darkCard)
        : ColorScheme.light(primary: accent, surface: lightCard),
    sliderTheme: SliderThemeData(
      activeTrackColor: accent,
      inactiveTrackColor: sliderTrack(d),
      thumbColor: Colors.white,
      overlayColor: accent.withOpacity(0.1),
      trackHeight: 3,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
    ),
  );
}
