import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// 白噪音数据
class SoundData {
  final IconData icon;
  final String title;
  final String subtitle;
  final String audioFile;  // 音频文件名
  bool playing;
  double volume;
  
  SoundData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.audioFile,
    this.playing = false,
    this.volume = 0.5,
  });
}

/// 白噪音卡片
class SoundCard extends StatefulWidget {
  final SoundData sound;
  final bool d;
  final VoidCallback? onPlay;
  final ValueChanged<double>? onVolume;
  
  const SoundCard({
    super.key,
    required this.sound,
    required this.d,
    this.onPlay,
    this.onVolume,
  });

  @override
  State<SoundCard> createState() => _SoundCardState();
}

class _SoundCardState extends State<SoundCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final d = widget.d;
    final s = widget.sound;
    
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: s.playing 
              ? AppTheme.accent.withOpacity(0.1)
              : AppTheme.card(d),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: s.playing
                ? AppTheme.accent.withOpacity(0.4)
                : (_hover ? AppTheme.cardBorder(d).withOpacity(0.8) : AppTheme.cardBorder(d)),
            width: s.playing ? 1.5 : 1,
          ),
          boxShadow: d ? null : [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 顶部行：图标 + 标题 + 播放按钮
              Row(
                children: [
                  // 图标
                  Icon(
                    s.icon,
                    size: 18,
                    color: s.playing ? AppTheme.accent : AppTheme.icon(d),
                  ),
                  const SizedBox(width: 10),
                  
                  // 标题和副标题
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.title,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: d ? FontWeight.w500 : FontWeight.w600,
                            color: s.playing ? AppTheme.accent : AppTheme.text1(d),
                          ),
                        ),
                        Text(
                          s.subtitle,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.text3(d),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // 播放按钮
                  _PlayButton(playing: s.playing, d: d, onTap: widget.onPlay),
                ],
              ),
              
              // 音量控制行
              Row(
                children: [
                  Icon(
                    Icons.volume_down_rounded,
                    size: 14,
                    color: AppTheme.text3(d),
                  ),
                  
                  Expanded(
                    child: SliderTheme(
                      data: Theme.of(context).sliderTheme,
                      child: Slider(
                        value: s.volume,
                        onChanged: widget.onVolume,
                      ),
                    ),
                  ),
                  
                  SizedBox(
                    width: 32,
                    child: Text(
                      '${(s.volume * 100).toInt()}%',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppTheme.text3(d),
                      ),
                      textAlign: TextAlign.right,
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

/// 播放按钮
class _PlayButton extends StatefulWidget {
  final bool playing;
  final bool d;
  final VoidCallback? onTap;
  const _PlayButton({required this.playing, required this.d, this.onTap});

  @override
  State<_PlayButton> createState() => _PlayButtonState();
}

class _PlayButtonState extends State<_PlayButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.playing 
                ? AppTheme.accent 
                : Colors.transparent,
            border: widget.playing 
                ? null 
                : Border.all(
                    color: _hover 
                        ? AppTheme.text2(widget.d) 
                        : AppTheme.cardBorder(widget.d),
                    width: 1,
                  ),
          ),
          child: Icon(
            widget.playing ? Icons.pause : Icons.play_arrow,
            size: 16,
            color: widget.playing 
                ? Colors.white 
                : AppTheme.icon(widget.d),
          ),
        ),
      ),
    );
  }
}
