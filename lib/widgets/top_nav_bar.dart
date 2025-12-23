import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';
import '../theme/app_theme.dart';
import '../main.dart';

/// 顶部导航栏
class TopNavBar extends StatefulWidget {
  final bool isDarkMode;
  const TopNavBar({super.key, required this.isDarkMode});

  @override
  State<TopNavBar> createState() => _TopNavBarState();
}

class _TopNavBarState extends State<TopNavBar> with WindowListener {
  bool _isMaximized = false;

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    _init();
  }

  Future<void> _init() async {
    final isMax = await windowManager.isMaximized();
    _isMaximized = isMax == true;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }

  @override
  void onWindowMaximize() => setState(() => _isMaximized = true);
  @override
  void onWindowUnmaximize() => setState(() => _isMaximized = false);

  @override
  Widget build(BuildContext context) {
    final d = widget.isDarkMode;
    
    return GestureDetector(
      onPanStart: (_) => windowManager.startDragging(),
      onDoubleTap: () async {
        final isMax = await windowManager.isMaximized();
        if (isMax == true) {
          windowManager.unmaximize();
        } else {
          windowManager.maximize();
        }
      },
      child: Container(
        height: 44,
        color: d ? AppTheme.bg(d) : Colors.transparent,
        padding: const EdgeInsets.only(left: AppTheme.s16),
        child: Row(
          children: [
            // Logo
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: AppTheme.accent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(
                Icons.all_inclusive,
                size: 14,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Pease',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppTheme.text1(d),
              ),
            ),
            
            const Spacer(),
            
            // 右侧图标
            _NavIcon(icon: Icons.help_outline_rounded, d: d, onTap: () {}),
            _NavIcon(icon: Icons.email_outlined, d: d, onTap: () {}),
            _NavIcon(icon: Icons.settings_outlined, d: d, onTap: () {}),
            _NavIcon(
              icon: d ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              d: d,
              onTap: () => PeaseApp.of(context)?.toggleTheme(),
            ),
            
            const SizedBox(width: 8),
            
            // 窗口控制
            _WinBtn(
              icon: Icons.picture_in_picture_alt_outlined,
              d: d,
              onTap: () => PeaseApp.of(context)?.toggleMiniMode(),
              tooltip: '迷你模式',
            ),
            _WinBtn(icon: Icons.remove, d: d, onTap: windowManager.minimize),
            _WinBtn(
              icon: _isMaximized ? Icons.filter_none : Icons.crop_square,
              d: d,
              size: 14,
              onTap: () async {
                final isMax = await windowManager.isMaximized();
                if (isMax == true) {
                  windowManager.unmaximize();
                } else {
                  windowManager.maximize();
                }
              },
            ),
            _WinBtn(
              icon: Icons.close,
              d: d,
              isClose: true,
              onTap: windowManager.close,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavIcon extends StatefulWidget {
  final IconData icon;
  final bool d;
  final VoidCallback onTap;
  final String? tooltip;
  const _NavIcon({required this.icon, required this.d, required this.onTap, this.tooltip});

  @override
  State<_NavIcon> createState() => _NavIconState();
}

class _NavIconState extends State<_NavIcon> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    Widget iconWidget = MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          width: 32,
          height: 32,
          color: Colors.transparent,
          child: Opacity(
            opacity: _hover ? 0.9 : 0.5,
            child: Icon(
              widget.icon,
              size: 18,
              color: AppTheme.text1(widget.d),
            ),
          ),
        ),
      ),
    );
    
    if (widget.tooltip != null) {
      return Tooltip(
        message: widget.tooltip!,
        child: iconWidget,
      );
    }
    
    return iconWidget;
  }
}

class _WinBtn extends StatefulWidget {
  final IconData icon;
  final bool d;
  final bool isClose;
  final double size;
  final VoidCallback onTap;
  final String? tooltip;
  const _WinBtn({
    required this.icon,
    required this.d,
    required this.onTap,
    this.isClose = false,
    this.size = 16,
    this.tooltip,
  });

  @override
  State<_WinBtn> createState() => _WinBtnState();
}

class _WinBtnState extends State<_WinBtn> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    Widget btnWidget = MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          width: 40,
          height: 44,
          color: _hover && widget.isClose 
              ? const Color(0xFFE81123) 
              : Colors.transparent,
          child: Opacity(
            opacity: _hover ? 0.95 : 0.5,
            child: Icon(
              widget.icon,
              size: widget.size,
              color: _hover && widget.isClose 
                  ? Colors.white 
                  : AppTheme.text1(widget.d),
            ),
          ),
        ),
      ),
    );
    
    if (widget.tooltip != null) {
      return Tooltip(
        message: widget.tooltip!,
        child: btnWidget,
      );
    }
    
    return btnWidget;
  }
}
