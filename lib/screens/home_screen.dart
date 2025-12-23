import 'package:flutter/material.dart';
import '../main.dart';
import '../theme/app_theme.dart';
import '../services/preferences_service.dart';
import '../widgets/top_nav_bar.dart';
import '../widgets/category_pills.dart';
import '../widgets/sound_card.dart';
import '../widgets/bottom_control_bar.dart';

class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  const HomeScreen({super.key, required this.isDarkMode});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _playing = false;
  double _masterVolume = 0.5;
  int _selectedCategory = 0;
  
  // 使用动态类型避免访问私有类
  dynamic _app;
  
  final _sounds = <SoundData>[
    SoundData(icon: Icons.water_drop_outlined, title: '雨声', subtitle: '细雨绵绵', audioFile: 'rain.m4a'),
    SoundData(icon: Icons.bolt, title: '雷声', subtitle: '远方雷鸣', audioFile: 'thunder.m4a'),
    SoundData(icon: Icons.air, title: '风声', subtitle: '山间清风', audioFile: 'wind.m4a'),
    SoundData(icon: Icons.fireplace_outlined, title: '壁炉', subtitle: '炉火噼啪', audioFile: 'fire.m4a'),
    SoundData(icon: Icons.waves, title: '海浪', subtitle: '沙滩涌浪', audioFile: 'waves.m4a'),
    SoundData(icon: Icons.flutter_dash, title: '鸟鸣', subtitle: '森林鸟语', audioFile: 'birds.m4a'),
    SoundData(icon: Icons.graphic_eq, title: '白噪音', subtitle: '舒适背景音', audioFile: 'whitenoise.m4a'),
    SoundData(icon: Icons.local_cafe_outlined, title: '咖啡馆', subtitle: '轻柔环绕', audioFile: 'cafe.m4a'),
    SoundData(icon: Icons.forest_outlined, title: '森林', subtitle: '自然风光', audioFile: 'forest.m4a'),
    SoundData(icon: Icons.music_note_outlined, title: '颂钵', subtitle: '清新音心', audioFile: 'singing-bowl.m4a'),
    SoundData(icon: Icons.mode_fan_off_outlined, title: '风扇', subtitle: '柔和吹拂', audioFile: 'fan.m4a'),
    SoundData(icon: Icons.piano_outlined, title: '钢琴', subtitle: '轻柔音调', audioFile: 'piano.m4a'),
  ];

  static const _presets = <Map<String, double>>[
    {'风声': 0.25, '海浪': 0.40, '钢琴': 0.45},           // 放松
    {'风声': 0.30, '颂钵': 0.55},                         // 冥想
    {'雨声': 0.60, '雷声': 0.15, '风扇': 0.25},           // 助眠
    {'白噪音': 0.40, '风扇': 0.30},                       // 专注模式
    {'雨声': 0.50, '白噪音': 0.20, '森林': 0.35},         // 学习
    {'海浪': 0.60, '鸟鸣': 0.40},                         // 海洋
    {'咖啡馆': 0.60, '钢琴': 0.30},                       // 咖啡馆
    {'雨声': 0.40, '咖啡馆': 0.50},                       // 工作
  ];
  
  List<Map<String, dynamic>> _customPresets = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _app = PeaseApp.of(context);
      _app?.registerCallbacks(
        onTogglePlay: _toggleAll,
        onStopAll: _stopAll,
      );
      
      // 从全局状态同步主音量
      if (_app != null) {
        setState(() {
          _masterVolume = _app.masterVolume;
        });
      }
      
      // 尝试恢复保存的声音状态（从迷你模式返回时）
      _restoreSoundStates();
    });
    
    // 确保分类索引在有效范围内
    final savedCategory = preferencesService.lastCategory;
    _selectedCategory = (savedCategory >= 0 && savedCategory < _presets.length) 
        ? savedCategory 
        : 0;
    
    _customPresets = preferencesService.getCustomPresets();
  }

  @override
  void dispose() {
    // 保存当前声音状态到全局（用于迷你模式切换）
    _saveCurrentSoundStates();
    _saveCurrentState();
    super.dispose();
  }
  
  void _saveCurrentState() {
    preferencesService.setLastCategory(_selectedCategory);
  }
  
  void _saveCurrentSoundStates() {
    if (_app == null) return;
    
    final states = _sounds.map((s) => {
      'title': s.title,
      'playing': s.playing,
      'volume': s.volume,
    }).toList();
    
    _app.saveSoundStates(states);
  }
  
  void _restoreSoundStates() async {
    if (_app == null) return;
    
    final savedStates = _app.getSavedSoundStates();
    
    // 如果有保存的状态，使用保存的状态
    if (savedStates != null && savedStates.isNotEmpty) {
      for (var state in savedStates) {
        final title = state['title'] as String?;
        final playing = state['playing'] as bool? ?? false;
        final volume = state['volume'] as double? ?? 0.5;
        
        final sound = _sounds.firstWhere(
          (s) => s.title == title,
          orElse: () => _sounds.first,
        );
        
        if (sound.title == title) {
          sound.playing = playing;
          sound.volume = volume;
        }
      }
    } else {
      // 如果没有保存的状态，从 audioService 同步实际播放状态
      final playingFiles = audioService.getPlayingAudioFiles();
      for (var sound in _sounds) {
        sound.playing = playingFiles.contains(sound.audioFile);
      }
    }
    
    if (mounted) {
      setState(() {
        _playing = _sounds.any((s) => s.playing);
      });
      _app?.updatePlayingState(_playing);
    }
  }

  void _toggleSound(SoundData sound) async {
    if (!mounted) return;
    setState(() => sound.playing = !sound.playing);
    
    if (sound.playing) {
      await audioService.play(sound.audioFile, volume: sound.volume);
    } else {
      await audioService.pause(sound.audioFile);
    }
    
    if (mounted) {
      setState(() => _playing = _sounds.any((s) => s.playing));
      _app?.updatePlayingState(_playing);
    }
  }
  
  void _setVolume(SoundData sound, double volume) async {
    if (!mounted) return;
    setState(() => sound.volume = volume);
    if (sound.playing) {
      await audioService.setVolume(sound.audioFile, volume);
    }
  }
  
  void _toggleAll() async {
    if (!mounted) return;
    
    final anyPlaying = _sounds.any((s) => s.playing);
    
    if (anyPlaying) {
      if (mounted) {
        setState(() {
          _playing = false;
          for (var s in _sounds) {
            s.playing = false;
          }
        });
      }
      await audioService.pauseAll();
    } else {
      _applyPreset(_selectedCategory);
    }
    
    _app?.updatePlayingState(_playing);
  }
  
  void _stopAll() async {
    if (!mounted) return;
    await audioService.stopAll();
    if (mounted) {
      setState(() {
        _playing = false;
        for (var s in _sounds) {
          s.playing = false;
        }
      });
    }
    _app?.updatePlayingState(false);
  }
  
  void _setMasterVolume(double v) async {
    if (!mounted) return;
    setState(() => _masterVolume = v);
    
    // 同步到全局状态
    _app?.updateMasterVolume(v);
    
    for (var s in _sounds) {
      if (s.playing) {
        await audioService.setVolume(s.audioFile, s.volume * v);
      }
    }
  }
  
  void _setSleepTimer(int minutes) {
    if (_app == null) return;
    
    _app.setSleepTimer(minutes);
    
    if (!_playing) {
      _toggleAll();
    }
  }
  
  void _cancelSleepTimer() {
    _app?.cancelSleepTimer();
  }
  
  void _saveCurrentAsPreset() {
    final playingSounds = _sounds.where((s) => s.playing).toList();
    if (playingSounds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先选择要播放的声音')),
      );
      return;
    }
    
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.card(widget.isDarkMode),
        title: Text('保存预设', style: TextStyle(color: AppTheme.text1(widget.isDarkMode))),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: TextStyle(color: AppTheme.text1(widget.isDarkMode)),
          decoration: InputDecoration(
            hintText: '输入预设名称',
            hintStyle: TextStyle(color: AppTheme.text3(widget.isDarkMode)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('取消', style: TextStyle(color: AppTheme.text2(widget.isDarkMode))),
          ),
          TextButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isEmpty) return;
              
              final sounds = <String, double>{};
              for (var s in playingSounds) {
                sounds[s.title] = s.volume;
              }
              
              preferencesService.addCustomPreset(name, sounds);
              setState(() {
                _customPresets = preferencesService.getCustomPresets();
              });
              
              Navigator.pop(ctx);
            },
            child: Text('保存', style: TextStyle(color: AppTheme.accent)),
          ),
        ],
      ),
    );
  }
  
  void _applyCustomPreset(int index) async {
    if (!mounted) return;
    if (index < 0 || index >= _customPresets.length) return;
    
    final preset = _customPresets[index];
    final sounds = Map<String, double>.from(preset['sounds'] ?? {});
    
    await audioService.pauseAll();
    
    if (!mounted) return;
    
    setState(() {
      for (var s in _sounds) {
        s.playing = false;
        s.volume = 0.5;
      }
      
      for (var entry in sounds.entries) {
        final sound = _sounds.firstWhere(
          (s) => s.title == entry.key,
          orElse: () => _sounds.first,
        );
        if (sound.title == entry.key) {
          sound.volume = entry.value;
          sound.playing = true;
        }
      }
      
      _playing = _sounds.any((s) => s.playing);
    });
    
    for (var s in _sounds) {
      if (s.playing) {
        await audioService.play(s.audioFile, volume: s.volume);
      }
    }
    
    _app?.updatePlayingState(_playing);
  }
  
  void _deleteCustomPreset(int index) async {
    await preferencesService.removeCustomPreset(index);
    setState(() {
      _customPresets = preferencesService.getCustomPresets();
    });
  }
  
  void _applyPreset(int index) async {
    if (!mounted) return;
    if (index < 0 || index >= _presets.length) return;
    
    final preset = _presets[index];
    
    await audioService.pauseAll();
    
    if (!mounted) return;
    
    setState(() {
      _selectedCategory = index;
      
      for (var s in _sounds) {
        s.playing = false;
        s.volume = 0.5;
      }
      
      for (var entry in preset.entries) {
        final sound = _sounds.firstWhere(
          (s) => s.title == entry.key,
          orElse: () => _sounds.first,
        );
        if (sound.title == entry.key) {
          sound.volume = entry.value;
          sound.playing = true;
        }
      }
      
      _playing = _sounds.any((s) => s.playing);
    });
    
    for (var s in _sounds) {
      if (s.playing) {
        await audioService.play(s.audioFile, volume: s.volume);
      }
    }
    
    _app?.updatePlayingState(_playing);
  }
  
  void _showDeleteConfirm(int index, String name) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.card(widget.isDarkMode),
        title: Text('删除预设', style: TextStyle(color: AppTheme.text1(widget.isDarkMode))),
        content: Text('确定要删除 "$name" 吗？', style: TextStyle(color: AppTheme.text2(widget.isDarkMode))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('取消', style: TextStyle(color: AppTheme.text2(widget.isDarkMode))),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _deleteCustomPreset(index);
            },
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.isDarkMode;
    
    return Container(
      decoration: d ? null : const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.center,
          colors: [Color(0xFFE0F2E0), Color(0xFFF5F7F5)],
        ),
      ),
      child: Scaffold(
        backgroundColor: d ? AppTheme.bg(d) : Colors.transparent,
        body: Column(
          children: [
            TopNavBar(isDarkMode: d),
            
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: _padding(context)),
                child: Column(
                  children: [
                    const SizedBox(height: AppTheme.s48),
                    
                    Text(
                      'Pease',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 2,
                        color: AppTheme.accent,
                      ),
                    ),
                    
                    const SizedBox(height: AppTheme.s8),
                    
                    Text(
                      '轻松找到属于你的宁静',
                      style: TextStyle(fontSize: 13, color: AppTheme.text3(d)),
                    ),
                    
                    const SizedBox(height: AppTheme.s32),
                    
                    CategoryPills(
                      isDarkMode: d,
                      initialSelected: _selectedCategory,
                      onSelect: _applyPreset,
                      customPresets: _customPresets,
                      onSelectCustom: _applyCustomPreset,
                      onSavePreset: _saveCurrentAsPreset,
                      onDeleteCustom: (i) => _showDeleteConfirm(i, _customPresets[i]['name'] ?? ''),
                    ),
                    
                    const SizedBox(height: AppTheme.s32),
                    
                    _buildGrid(d),
                    
                    const SizedBox(height: AppTheme.s32),
                  ],
                ),
              ),
            ),
            
            BottomControlBar(
              playing: _playing,
              d: d,
              masterVolume: _masterVolume,
              timerRemainingSeconds: _app?.timerRemainingSeconds ?? 0,
              onPlay: _toggleAll,
              onStop: _stopAll,
              onMasterVolumeChanged: _setMasterVolume,
              onSetTimer: _setSleepTimer,
              onCancelTimer: _cancelSleepTimer,
            ),
          ],
        ),
      ),
    );
  }
  
  double _padding(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    if (w > 1200) return 120;
    if (w > 900) return 80;
    if (w > 600) return 40;
    return 16;
  }
  
  int _columns(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    if (w > 1200) return 4;
    if (w > 900) return 3;
    if (w > 600) return 2;
    return 1;
  }
  
  Widget _buildGrid(bool d) {
    final cols = _columns(context);
    final rows = (_sounds.length / cols).ceil();
    
    return Column(
      children: List.generate(rows, (row) {
        final start = row * cols;
        final end = (start + cols).clamp(0, _sounds.length);
        final rowSounds = _sounds.sublist(start, end);
        
        return Padding(
          padding: const EdgeInsets.only(bottom: AppTheme.s16),
          child: Row(
            children: rowSounds.map((sound) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: SoundCard(
                    sound: sound,
                    d: d,
                    onPlay: () => _toggleSound(sound),
                    onVolume: (v) => _setVolume(sound, v),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }),
    );
  }
}
