import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

/// 底部控制栏
class BottomControlBar extends StatefulWidget {
  final bool playing;
  final bool d;
  final double masterVolume;
  final int timerRemainingSeconds;
  final VoidCallback? onPlay;
  final VoidCallback? onStop;
  final ValueChanged<double>? onMasterVolumeChanged;
  final Function(int)? onSetTimer;
  final VoidCallback? onCancelTimer;
  
  const BottomControlBar({
    super.key,
    this.playing = false,
    required this.d,
    this.masterVolume = 0.5,
    this.timerRemainingSeconds = 0,
    this.onPlay,
    this.onStop,
    this.onMasterVolumeChanged,
    this.onSetTimer,
    this.onCancelTimer,
  });

  @override
  State<BottomControlBar> createState() => _BottomControlBarState();
}

class _BottomControlBarState extends State<BottomControlBar> {
  bool _showVolumeSlider = false;

  @override
  Widget build(BuildContext context) {
    return Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.s24),
          decoration: BoxDecoration(
            color: AppTheme.card(widget.d),
            border: Border(
              top: BorderSide(color: AppTheme.cardBorder(widget.d), width: 1),
            ),
          ),
          child: Row(
            children: [
              _PlayAllButton(playing: widget.playing, onTap: widget.onPlay),
              
              const Spacer(),
              
              _TimerButton(
                remainingSeconds: widget.timerRemainingSeconds,
                d: widget.d,
                onSetTimer: widget.onSetTimer ?? (_) {},
                onCancel: widget.onCancelTimer ?? () {},
              ),
              const SizedBox(width: 8),
              
              _IconBtn(
                icon: Icons.stop_circle_outlined,
                d: widget.d,
                tooltip: '停止全部',
                onTap: widget.onStop ?? () {},
              ),
              const SizedBox(width: 8),
              
              _VolumeControl(
                volume: widget.masterVolume,
                d: widget.d,
                showSlider: _showVolumeSlider,
                onToggle: () => setState(() {
                  _showVolumeSlider = !_showVolumeSlider;
                }),
              onChanged: widget.onMasterVolumeChanged,
            ),
          ],
        ),
      );
  }
}

/// 定时器按钮
class _TimerButton extends StatefulWidget {
  final int remainingSeconds;
  final bool d;
  final Function(int) onSetTimer;
  final VoidCallback onCancel;
  
  const _TimerButton({
    required this.remainingSeconds,
    required this.d,
    required this.onSetTimer,
    required this.onCancel,
  });

  @override
  State<_TimerButton> createState() => _TimerButtonState();
}

class _TimerButtonState extends State<_TimerButton> {
  bool _hover = false;
  final _customController = TextEditingController();
  
  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }
  
  static const _options = [
    (10, '10 分钟'),
    (30, '30 分钟'),
    (60, '1 小时'),
    (120, '2 小时'),
  ];
  
  String _formatTime(int seconds) {
    final hours = seconds ~/ 3600;
    final mins = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;
    
    if (hours > 0) {
      return '$hours:${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    } else {
      return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
  }
  
  void _showTimerDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 150),
      pageBuilder: (context, animation, secondaryAnimation) {
        return _TimerDialog(
          d: widget.d,
          remainingSeconds: widget.remainingSeconds,
          onSetTimer: widget.onSetTimer,
          onCancel: widget.onCancel,
          customController: _customController,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasTimer = widget.remainingSeconds > 0;
    
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: _showTimerDialog,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: hasTimer
                ? AppTheme.accent.withOpacity(0.15)
                : (_hover ? AppTheme.text1(widget.d).withOpacity(0.08) : Colors.transparent),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.timer_outlined,
                size: 20,
                color: hasTimer
                    ? AppTheme.accent
                    : AppTheme.text1(widget.d).withOpacity(_hover ? 0.9 : 0.5),
              ),
              if (hasTimer)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppTheme.accent,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.card(widget.d), width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 定时器对话框 - 独立组件用于实时更新
class _TimerDialog extends StatefulWidget {
  final bool d;
  final int remainingSeconds;
  final Function(int) onSetTimer;
  final VoidCallback onCancel;
  final TextEditingController customController;
  
  const _TimerDialog({
    required this.d,
    required this.remainingSeconds,
    required this.onSetTimer,
    required this.onCancel,
    required this.customController,
  });

  @override
  State<_TimerDialog> createState() => _TimerDialogState();
}

class _TimerDialogState extends State<_TimerDialog> {
  static const _options = [
    (10, '10 分钟'),
    (30, '30 分钟'),
    (60, '1 小时'),
    (120, '2 小时'),
  ];
  
  late int _displaySeconds;
  Timer? _updateTimer;
  
  @override
  void initState() {
    super.initState();
    _displaySeconds = widget.remainingSeconds;
    
    // 每秒更新显示
    if (_displaySeconds > 0) {
      _updateTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_displaySeconds > 0) {
          setState(() {
            _displaySeconds--;
          });
        } else {
          timer.cancel();
        }
      });
    }
  }
  
  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }
  
  String _formatTime(int seconds) {
    final hours = seconds ~/ 3600;
    final mins = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;
    
    if (hours > 0) {
      return '$hours:${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    } else {
      return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasTimer = _displaySeconds > 0;
    
    return Stack(
      children: [
        // 点击外部关闭
        Positioned.fill(
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(color: Colors.transparent),
          ),
        ),
        // 菜单
        Positioned(
          bottom: 70,
          right: 24,
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: 180,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.card(widget.d),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.cardBorder(widget.d)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 标题
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    child: Row(
                      children: [
                        Icon(Icons.bedtime_outlined, size: 14, color: AppTheme.text3(widget.d)),
                        const SizedBox(width: 6),
                        Text('睡眠定时', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.text3(widget.d))),
                      ],
                    ),
                  ),
                  
                  // 当前倒计时 - 运行时只显示这部分
                  if (hasTimer) ...[
                    const SizedBox(height: 12),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 14),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.accent.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Text('剩余时间', style: TextStyle(fontSize: 12, color: AppTheme.text3(widget.d))),
                          const SizedBox(height: 8),
                          Text(
                            _formatTime(_displaySeconds),
                            style: TextStyle(fontSize: 32, fontWeight: FontWeight.w600, color: AppTheme.accent),
                          ),
                          const SizedBox(height: 16),
                          InkWell(
                            onTap: () {
                              widget.onCancel();
                              Navigator.pop(context);
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text('取消定时', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.red)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  
                  // 没有定时器时显示选项
                  if (!hasTimer) ...[
                    const SizedBox(height: 8),
                    
                    // 选项
                    ..._options.map((opt) => InkWell(
                      onTap: () {
                        widget.onSetTimer(opt.$1);
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        child: Text(
                          opt.$2,
                          style: TextStyle(fontSize: 13, color: AppTheme.text1(widget.d)),
                        ),
                      ),
                    )),
                    
                    // 分隔线
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      child: Container(height: 1, color: AppTheme.cardBorder(widget.d)),
                    ),
                    
                    // 自定义时间输入
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 36,
                              child: TextField(
                                controller: widget.customController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                style: TextStyle(fontSize: 13, color: AppTheme.text1(widget.d)),
                                decoration: InputDecoration(
                                  hintText: '自定义分钟',
                                  hintStyle: TextStyle(fontSize: 12, color: AppTheme.text3(widget.d)),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(6),
                                    borderSide: BorderSide(color: AppTheme.cardBorder(widget.d)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(6),
                                    borderSide: BorderSide(color: AppTheme.accent, width: 2),
                                  ),
                                ),
                                onSubmitted: (value) {
                                  final minutes = int.tryParse(value);
                                  if (minutes != null && minutes > 0) {
                                    widget.onSetTimer(minutes);
                                    Navigator.pop(context);
                                  }
                                },
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () {
                              final minutes = int.tryParse(widget.customController.text);
                              if (minutes != null && minutes > 0) {
                                widget.onSetTimer(minutes);
                                Navigator.pop(context);
                              }
                            },
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AppTheme.accent,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Icon(Icons.check, size: 18, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 定时器选择菜单
class _TimerMenu extends StatefulWidget {
  final bool d;
  final int remainingSeconds;
  final Function(int) onSelect;
  final VoidCallback onCancel;
  
  const _TimerMenu({
    required this.d,
    required this.remainingSeconds,
    required this.onSelect,
    required this.onCancel,
  });

  @override
  State<_TimerMenu> createState() => _TimerMenuState();
}

class _TimerMenuState extends State<_TimerMenu> {
  final _customController = TextEditingController();
  bool _showCustomInput = false;
  
  // 不同的时间选项配置
  static const _options = [
    (10, '10 分钟', Icons.looks_one_outlined, Color(0xFF64B5F6)),
    (30, '30 分钟', Icons.looks_two_outlined, Color(0xFF81C784)),
    (60, '1 小时', Icons.looks_3_outlined, Color(0xFFFFB74D)),
    (120, '2 小时', Icons.looks_4_outlined, Color(0xFFE57373)),
  ];
  
  String _formatTime(int seconds) {
    final hours = seconds ~/ 3600;
    final mins = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;
    
    if (hours > 0) {
      return '$hours:${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    } else {
      return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
  }
  
  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }
  
  void _submitCustom() {
    final minutes = int.tryParse(_customController.text);
    if (minutes != null && minutes > 0) {
      widget.onSelect(minutes);
    }
    _customController.clear();
    setState(() => _showCustomInput = false);
  }

  @override
  Widget build(BuildContext context) {
    final hasTimer = widget.remainingSeconds > 0;
    
    return Listener(
      behavior: HitTestBehavior.opaque,
      child: Container(
      width: 180,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.card(widget.d),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.cardBorder(widget.d)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 标题
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Row(
                children: [
                  Icon(
                    Icons.bedtime_outlined,
                    size: 14,
                    color: AppTheme.text3(widget.d),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '睡眠定时',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.text3(widget.d),
                    ),
                  ),
                ],
              ),
            ),
            
            // 当前倒计时显示
            if (hasTimer) ...[
              const SizedBox(height: 8),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 14),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.accent.withOpacity(0.15),
                      AppTheme.accent.withOpacity(0.08),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.accent.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Text(
                      '剩余时间',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.text3(widget.d),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatTime(widget.remainingSeconds),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.accent,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 8),
                    _CancelTimerButton(onTap: widget.onCancel),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Container(
                  height: 1,
                  color: AppTheme.cardBorder(widget.d),
                ),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: Text(
                  '重新设置',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.text3(widget.d),
                  ),
                ),
              ),
            ],
            
            const SizedBox(height: 4),
            
            // 快捷选项
            ..._options.map((opt) => _TimerOption(
              minutes: opt.$1,
              label: opt.$2,
              icon: opt.$3,
              color: opt.$4,
              d: widget.d,
              onTap: () => widget.onSelect(opt.$1),
            )),
            
            // 分隔线
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Container(
                height: 1,
                color: AppTheme.cardBorder(widget.d),
              ),
            ),
            
            // 自定义时间
            if (_showCustomInput)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 32,
                        child: TextField(
                          controller: _customController,
                          autofocus: true,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          style: TextStyle(
                            fontSize: 13,
                            color: AppTheme.text1(widget.d),
                          ),
                          decoration: InputDecoration(
                            hintText: '输入分钟',
                            hintStyle: TextStyle(
                              fontSize: 12,
                              color: AppTheme.text3(widget.d),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: BorderSide(color: AppTheme.cardBorder(widget.d)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: BorderSide(color: AppTheme.accent, width: 2),
                            ),
                          ),
                          onSubmitted: (_) => _submitCustom(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _SmallButton(
                      icon: Icons.check,
                      d: widget.d,
                      onTap: _submitCustom,
                    ),
                  ],
                ),
              )
            else
              _CustomOption(
                d: widget.d,
                onTap: () => setState(() => _showCustomInput = true),
              ),
          ],
        ),
      ),
    );
  }
}

/// 取消定时按钮
class _CancelTimerButton extends StatefulWidget {
  final VoidCallback onTap;
  const _CancelTimerButton({required this.onTap});

  @override
  State<_CancelTimerButton> createState() => _CancelTimerButtonState();
}

class _CancelTimerButtonState extends State<_CancelTimerButton> {
  bool _hover = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          transform: Matrix4.identity()..scale(_pressed ? 0.95 : 1.0),
          transformAlignment: Alignment.center,
          decoration: BoxDecoration(
            color: _pressed 
                ? Colors.red.withOpacity(0.25)
                : (_hover ? Colors.red.withOpacity(0.15) : Colors.red.withOpacity(0.1)),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: _hover ? Colors.red.withOpacity(0.4) : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.close,
                size: 14,
                color: Colors.red.withOpacity(_hover ? 1 : 0.8),
              ),
              const SizedBox(width: 4),
              Text(
                '取消定时',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.red.withOpacity(_hover ? 1 : 0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 时间选项 - 带不同颜色
class _TimerOption extends StatefulWidget {
  final int minutes;
  final String label;
  final IconData icon;
  final Color color;
  final bool d;
  final VoidCallback onTap;
  
  const _TimerOption({
    required this.minutes,
    required this.label,
    required this.icon,
    required this.color,
    required this.d,
    required this.onTap,
  });

  @override
  State<_TimerOption> createState() => _TimerOptionState();
}

class _TimerOptionState extends State<_TimerOption> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: () {
            debugPrint('点击了: ${widget.label}');
            widget.onTap();
          },
          onHover: (hover) => setState(() => _hover = hover),
          borderRadius: BorderRadius.circular(8),
          hoverColor: widget.color.withOpacity(0.12),
          splashColor: widget.color.withOpacity(0.2),
          highlightColor: widget.color.withOpacity(0.1),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _hover ? widget.color.withOpacity(0.5) : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: _hover ? widget.color.withOpacity(0.2) : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Icon(
                    widget.icon,
                    size: 16,
                    color: _hover ? widget.color : AppTheme.text2(widget.d),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: _hover ? FontWeight.w600 : FontWeight.w400,
                      color: _hover ? widget.color : AppTheme.text1(widget.d),
                    ),
                  ),
                ),
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 150),
                  opacity: _hover ? 1 : 0,
                  child: Icon(
                    Icons.arrow_forward_ios,
                    size: 12,
                    color: widget.color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 自定义选项
class _CustomOption extends StatefulWidget {
  final bool d;
  final VoidCallback onTap;
  
  const _CustomOption({required this.d, required this.onTap});

  @override
  State<_CustomOption> createState() => _CustomOptionState();
}

class _CustomOptionState extends State<_CustomOption> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: widget.onTap,
          onHover: (hover) => setState(() => _hover = hover),
          borderRadius: BorderRadius.circular(8),
          hoverColor: AppTheme.accent.withOpacity(0.1),
          splashColor: AppTheme.accent.withOpacity(0.15),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _hover 
                    ? AppTheme.accent.withOpacity(0.4) 
                    : AppTheme.cardBorder(widget.d).withOpacity(0.5),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.edit_outlined,
                  size: 16,
                  color: _hover ? AppTheme.accent : AppTheme.text2(widget.d),
                ),
                const SizedBox(width: 10),
                Text(
                  '自定义时间',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: _hover ? FontWeight.w500 : FontWeight.w400,
                    color: _hover ? AppTheme.accent : AppTheme.text2(widget.d),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SmallButton extends StatefulWidget {
  final IconData icon;
  final bool d;
  final VoidCallback onTap;
  
  const _SmallButton({
    required this.icon,
    required this.d,
    required this.onTap,
  });

  @override
  State<_SmallButton> createState() => _SmallButtonState();
}

class _SmallButtonState extends State<_SmallButton> {
  bool _hover = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          width: 32,
          height: 32,
          transform: Matrix4.identity()..scale(_pressed ? 0.9 : 1.0),
          transformAlignment: Alignment.center,
          decoration: BoxDecoration(
            color: _pressed 
                ? AppTheme.accent.withOpacity(0.9)
                : (_hover ? AppTheme.accent : AppTheme.accent.withOpacity(0.85)),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(
            widget.icon,
            size: 18,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

/// 主音量控制
class _VolumeControl extends StatefulWidget {
  final double volume;
  final bool d;
  final bool showSlider;
  final VoidCallback onToggle;
  final ValueChanged<double>? onChanged;
  
  const _VolumeControl({
    required this.volume,
    required this.d,
    required this.showSlider,
    required this.onToggle,
    this.onChanged,
  });

  @override
  State<_VolumeControl> createState() => _VolumeControlState();
}

class _VolumeControlState extends State<_VolumeControl> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: widget.showSlider ? 120 : 0,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 150),
            opacity: widget.showSlider ? 1 : 0,
            child: Row(
              children: [
                Expanded(
                  child: SliderTheme(
                    data: SliderThemeData(
                      activeTrackColor: AppTheme.accent,
                      inactiveTrackColor: AppTheme.sliderTrack(widget.d),
                      thumbColor: Colors.white,
                      trackHeight: 3,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                    ),
                    child: Slider(
                      value: widget.volume,
                      onChanged: widget.onChanged,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                SizedBox(
                  width: 28,
                  child: Text(
                    '${(widget.volume * 100).toInt()}%',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppTheme.text3(widget.d),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        
        MouseRegion(
          onEnter: (_) => setState(() => _hover = true),
          onExit: (_) => setState(() => _hover = false),
          cursor: SystemMouseCursors.click,
          child: Tooltip(
            message: '总音量',
            child: GestureDetector(
              onTap: widget.onToggle,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: widget.showSlider 
                      ? AppTheme.accent.withOpacity(_hover ? 0.25 : 0.15)
                      : (_hover ? AppTheme.text1(widget.d).withOpacity(0.08) : Colors.transparent),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: AnimatedScale(
                  duration: const Duration(milliseconds: 100),
                  scale: _hover ? 1.1 : 1.0,
                  child: Icon(
                    widget.volume > 0.5 
                        ? Icons.volume_up_outlined
                        : widget.volume > 0 
                            ? Icons.volume_down_outlined
                            : Icons.volume_off_outlined,
                    size: 20,
                    color: widget.showSlider 
                        ? AppTheme.accent 
                        : AppTheme.text1(widget.d).withOpacity(_hover ? 0.9 : 0.5),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PlayAllButton extends StatefulWidget {
  final bool playing;
  final VoidCallback? onTap;
  const _PlayAllButton({required this.playing, this.onTap});

  @override
  State<_PlayAllButton> createState() => _PlayAllButtonState();
}

class _PlayAllButtonState extends State<_PlayAllButton> {
  bool _hover = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          transform: Matrix4.identity()..scale(_pressed ? 0.95 : 1.0),
          transformAlignment: Alignment.center,
          decoration: BoxDecoration(
            color: _pressed 
                ? AppTheme.accent.withOpacity(0.8)
                : (_hover ? AppTheme.accentLight : AppTheme.accent),
            borderRadius: BorderRadius.circular(AppTheme.r8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                widget.playing ? Icons.pause : Icons.play_arrow,
                size: 18,
                color: Colors.white,
              ),
              const SizedBox(width: 6),
              Text(
                widget.playing ? '暂停全部' : '播放全部',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconBtn extends StatefulWidget {
  final IconData icon;
  final bool d;
  final String tooltip;
  final VoidCallback onTap;
  const _IconBtn({
    required this.icon,
    required this.d,
    required this.onTap,
    this.tooltip = '',
  });

  @override
  State<_IconBtn> createState() => _IconBtnState();
}

class _IconBtnState extends State<_IconBtn> {
  bool _hover = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      cursor: SystemMouseCursors.click,
      child: Tooltip(
        message: widget.tooltip,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            width: 36,
            height: 36,
            transform: Matrix4.identity()..scale(_pressed ? 0.9 : 1.0),
            transformAlignment: Alignment.center,
            decoration: BoxDecoration(
              color: _pressed 
                  ? AppTheme.text1(widget.d).withOpacity(0.15)
                  : (_hover ? AppTheme.text1(widget.d).withOpacity(0.08) : Colors.transparent),
              borderRadius: BorderRadius.circular(6),
            ),
            child: AnimatedScale(
              duration: const Duration(milliseconds: 100),
              scale: _hover ? 1.1 : 1.0,
              child: Icon(
                widget.icon,
                size: 20,
                color: AppTheme.text1(widget.d).withOpacity(_hover ? 0.9 : 0.5),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
