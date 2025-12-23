import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:window_manager/window_manager.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:screen_retriever/screen_retriever.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';
import 'services/preferences_service.dart';
import 'services/update_service.dart';
import 'services/audio_service.dart';

final preferencesService = PreferencesService();
final updateService = UpdateService();
final audioService = AudioService();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 初始化偏好设置
  await preferencesService.init();
  
  await windowManager.ensureInitialized();
  
  final isDark = preferencesService.isDarkMode;
  
  await windowManager.waitUntilReadyToShow(
    WindowOptions(
      size: const Size(1200, 800),
      minimumSize: const Size(800, 600),
      center: true,
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFFAFAFA),
      titleBarStyle: TitleBarStyle.hidden,
    ),
    () async {
      await windowManager.show();
      await windowManager.focus();
      // 设置为可以阻止关闭，这样才能拦截关闭事件
      await windowManager.setPreventClose(true);
      // 确保窗口可以调整大小
      await windowManager.setResizable(true);
    },
  );
  
  runApp(const PeaseApp());
}

class PeaseApp extends StatefulWidget {
  const PeaseApp({super.key});

  @override
  State<PeaseApp> createState() => _PeaseAppState();
  
  static _PeaseAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<_PeaseAppState>();
}

class _PeaseAppState extends State<PeaseApp> with TrayListener, WindowListener {
  late bool _dark;
  bool _isPlaying = false;
  VoidCallback? _onTogglePlay;
  VoidCallback? _onStopAll;
  
  // GlobalKey 用于获取 MaterialApp 的 context
  final _navigatorKey = GlobalKey<NavigatorState>();
  
  // 全局定时器
  Timer? _sleepTimer;
  int _timerRemainingSeconds = 0;
  
  // 保存声音状态（用于迷你模式切换）
  List<Map<String, dynamic>>? _savedSoundStates;
  
  // 主音量
  double _masterVolume = 0.5;
  
  int get timerRemainingSeconds => _timerRemainingSeconds;
  double get masterVolume => _masterVolume;
  
  void setSleepTimer(int minutes) {
    _sleepTimer?.cancel();
    
    setState(() {
      _timerRemainingSeconds = minutes * 60;
    });
    
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (_timerRemainingSeconds > 0) {
        setState(() => _timerRemainingSeconds--);
        
        if (_timerRemainingSeconds == 10) {
          await audioService.fadeOutAll(duration: const Duration(seconds: 10));
          setState(() => _isPlaying = false);
          timer.cancel();
        }
      } else {
        timer.cancel();
        await audioService.stopAll();
        setState(() => _isPlaying = false);
      }
    });
  }
  
  void cancelSleepTimer() {
    _sleepTimer?.cancel();
    setState(() => _timerRemainingSeconds = 0);
  }
  
  void saveSoundStates(List<Map<String, dynamic>> states) {
    _savedSoundStates = states;
  }
  
  List<Map<String, dynamic>>? getSavedSoundStates() {
    return _savedSoundStates;
  }
  
  @override
  void initState() {
    super.initState();
    _dark = preferencesService.isDarkMode;
    _initTray();
    windowManager.addListener(this);
    
    // 获取初始窗口尺寸
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final currentSize = await windowManager.getSize();
      _normalSize = currentSize;
      _checkForUpdate();
    });
  }
  
  Future<void> _checkForUpdate() async {
    await Future.delayed(const Duration(seconds: 2)); // 延迟检查
    
    final update = await updateService.checkForUpdate();
    if (update != null && update.hasNewVersion && mounted) {
      // 检查是否跳过了该版本
      final skippedVersion = preferencesService.skippedVersion;
      if (skippedVersion == update.latestVersion && !update.forceUpdate) {
        return; // 用户选择跳过该版本
      }
      _showUpdateDialog(update);
    }
  }
  
  void _showUpdateDialog(UpdateInfo update) {
    final context = _navigatorKey.currentContext;
    if (context == null) return;
    
    showDialog(
      context: context,
      barrierDismissible: !update.forceUpdate,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          width: 420,
          decoration: BoxDecoration(
            color: AppTheme.card(_dark),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 标题区域
              Container(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppTheme.accent.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.system_update,
                        color: AppTheme.accent,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '发现新版本',
                            style: TextStyle(
                              color: AppTheme.text1(_dark),
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '有新功能和改进等你体验',
                            style: TextStyle(
                              color: AppTheme.text3(_dark),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // 分隔线
              Divider(
                height: 1,
                color: AppTheme.cardBorder(_dark),
              ),
              
              // 内容区域
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 版本信息
                    Row(
                      children: [
                        Expanded(
                          child: _buildVersionInfo(
                            '当前版本',
                            update.currentVersion,
                            AppTheme.text3(_dark),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildVersionInfo(
                            '最新版本',
                            update.latestVersion,
                            AppTheme.accent,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // 更新内容
                    Text(
                      '更新内容',
                      style: TextStyle(
                        color: AppTheme.text2(_dark),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _dark 
                            ? const Color(0xFF1A1A1A) 
                            : const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        update.releaseNotes,
                        style: TextStyle(
                          color: AppTheme.text2(_dark),
                          fontSize: 13,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // 分隔线
              Divider(
                height: 1,
                color: AppTheme.cardBorder(_dark),
              ),
              
              // 按钮区域
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // 跳过该版本按钮（仅非强制更新时显示）
                    if (!update.forceUpdate)
                      Expanded(
                        child: _buildDialogButton(
                          text: '跳过该版本',
                          isPrimary: false,
                          onTap: () {
                            preferencesService.setSkippedVersion(update.latestVersion);
                            Navigator.pop(context);
                          },
                        ),
                      ),
                    
                    if (!update.forceUpdate) const SizedBox(width: 12),
                    
                    // 稍后按钮（仅非强制更新时显示）
                    if (!update.forceUpdate)
                      Expanded(
                        child: _buildDialogButton(
                          text: '稍后',
                          isPrimary: false,
                          onTap: () => Navigator.pop(context),
                        ),
                      ),
                    
                    if (!update.forceUpdate) const SizedBox(width: 12),
                    
                    // 立即更新按钮
                    Expanded(
                      flex: update.forceUpdate ? 1 : 1,
                      child: _buildDialogButton(
                        text: '立即更新',
                        isPrimary: true,
                        onTap: () {
                          Navigator.pop(context);
                          updateService.openDownloadUrl(update.downloadUrl);
                        },
                      ),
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
  
  Widget _buildVersionInfo(String label, String version, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _dark 
            ? const Color(0xFF1A1A1A) 
            : const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppTheme.text3(_dark),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            version,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildDialogButton({
    required String text,
    required bool isPrimary,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 44,
          decoration: BoxDecoration(
            color: isPrimary 
                ? AppTheme.accent 
                : (_dark 
                    ? const Color(0xFF2A2A2A) 
                    : const Color(0xFFE8E8E8)),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: TextStyle(
              color: isPrimary 
                  ? Colors.white 
                  : AppTheme.text2(_dark),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
  
  Future<void> _initTray() async {
    await trayManager.setIcon('assets/icons/app_icon.ico');
    
    final menu = Menu(
      items: [
        MenuItem(key: 'show', label: '显示窗口'),
        MenuItem.separator(),
        MenuItem(key: 'play', label: '播放/暂停'),
        MenuItem(key: 'stop', label: '停止全部'),
        MenuItem.separator(),
        MenuItem(key: 'exit', label: '退出'),
      ],
    );
    await trayManager.setContextMenu(menu);
    trayManager.addListener(this);
  }
  
  @override
  void dispose() {
    _sleepTimer?.cancel();
    trayManager.removeListener(this);
    windowManager.removeListener(this);
    super.dispose();
  }
  
  @override
  void onTrayIconMouseDown() {
    windowManager.show();
    windowManager.focus();
  }
  
  @override
  void onTrayIconRightMouseDown() {
    trayManager.popUpContextMenu();
  }
  
  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    switch (menuItem.key) {
      case 'show':
        windowManager.show();
        windowManager.focus();
        break;
      case 'play':
        _onTogglePlay?.call();
        break;
      case 'stop':
        _onStopAll?.call();
        break;
      case 'exit':
        windowManager.destroy();
        break;
    }
  }
  
  // WindowListener 实现
  @override
  void onWindowClose() async {
    // 拦截关闭事件，隐藏窗口而不是关闭
    await windowManager.hide();
  }
  
  bool get isDarkMode => _dark;
  
  void toggleTheme() {
    setState(() => _dark = !_dark);
    preferencesService.setDarkMode(_dark);
    windowManager.setBackgroundColor(
      _dark ? const Color(0xFF121212) : const Color(0xFFFAFAFA),
    );
  }
  
  // 用于从 HomeScreen 注册回调
  void registerCallbacks({
    required VoidCallback onTogglePlay,
    required VoidCallback onStopAll,
  }) {
    _onTogglePlay = onTogglePlay;
    _onStopAll = onStopAll;
  }
  
  void updatePlayingState(bool isPlaying) {
    _isPlaying = isPlaying;
  }
  
  void updateMasterVolume(double volume) {
    setState(() {
      _masterVolume = volume;
    });
  }
  
  // ===== 窗口尺寸管理 =====
  static const Size _defaultSize = Size(1200, 800);
  static const Size _minimumNormalSize = Size(800, 600);
  static const Size _miniSize = Size(300, 60);
  
  // ===== 迷你模式 =====
  bool _isMiniMode = false;
  double _windowOpacity = 1.0; // 窗口不透明度
  bool _isTransitioning = false; // 是否正在过渡
  Size _normalSize = _defaultSize; // 记录大窗口尺寸，初始为默认值
  Offset? _normalPosition;
  
  bool get isMiniMode => _isMiniMode;
  
  @override
  void onWindowResize() {
    // 当用户调整窗口大小时，如果不是迷你模式，记录新的尺寸
    if (!_isMiniMode) {
      windowManager.getSize().then((size) {
        _normalSize = size;
      });
    }
  }
  
  Future<void> toggleMiniMode() async {
    if (_isMiniMode) {
      // 恢复正常模式
      await _exitMiniMode();
    } else {
      // 进入迷你模式
      await _enterMiniMode();
    }
  }
  
  Future<void> _enterMiniMode() async {
    if (_isTransitioning) return; // 防止重复调用
    _isTransitioning = true;
    
    // 1. 保存当前窗口位置（尺寸已经通过 onWindowResize 实时保存）
    _normalPosition = await windowManager.getPosition();
    
    // 2. 保存当前的播放状态
    final wasPlaying = _isPlaying || audioService.hasPlayingAudio();
    
    // 3. 计算目标位置
    Offset targetPosition = const Offset(100, 100);
    try {
      final primaryDisplay = await screenRetriever.getPrimaryDisplay();
      final screenSize = primaryDisplay.visibleSize ?? primaryDisplay.size;
      final screenPosition = primaryDisplay.visiblePosition ?? const Offset(0, 0);
      targetPosition = Offset(
        screenPosition.dx + screenSize.width - _miniSize.width - 20,
        screenPosition.dy + 20,
      );
    } catch (e) {
      // 使用默认位置
    }
    
    // 4. 隐藏窗口
    await windowManager.hide();
    
    // 5. 隐藏任务栏图标
    await windowManager.setSkipTaskbar(true);
    
    // 6. 移动到目标位置并设置尺寸
    await windowManager.setPosition(targetPosition);
    await windowManager.setResizable(false);
    await windowManager.setMinimumSize(_miniSize);
    await windowManager.setMaximumSize(_miniSize);
    await windowManager.setSize(_miniSize);
    await windowManager.setAlwaysOnTop(true);
    await windowManager.setTitleBarStyle(TitleBarStyle.hidden);
    
    // 7. 切换UI状态
    setState(() {
      _isMiniMode = true;
      _isPlaying = wasPlaying;
    });
    
    // 8. 显示窗口
    await windowManager.show();
    
    _isTransitioning = false;
  }
  
  Future<void> _exitMiniMode() async {
    if (_isTransitioning) return; // 防止重复调用
    
    // 计算恢复尺寸（确保不小于最小尺寸）
    final restoreSize = Size(
      _normalSize.width < _minimumNormalSize.width ? _minimumNormalSize.width : _normalSize.width,
      _normalSize.height < _minimumNormalSize.height ? _minimumNormalSize.height : _normalSize.height,
    );
    
    // 1. 开始淡出动画
    setState(() {
      _isTransitioning = true;
      _windowOpacity = 0.0;
    });
    
    // 2. 等待淡出动画完成
    await Future.delayed(const Duration(milliseconds: 200));
    
    // 3. 隐藏窗口
    await windowManager.hide();
    
    // 4. 移除尺寸限制
    await windowManager.setMinimumSize(const Size(100, 100));
    await windowManager.setMaximumSize(const Size(9999, 9999));
    
    // 5. 恢复可调整大小
    await windowManager.setResizable(true);
    
    // 6. 恢复标题栏样式
    await windowManager.setTitleBarStyle(TitleBarStyle.hidden);
    
    // 7. 恢复窗口大小
    await windowManager.setSize(restoreSize);
    
    // 8. 设置正确的最小尺寸
    await windowManager.setMinimumSize(_minimumNormalSize);
    
    // 9. 恢复窗口位置
    if (_normalPosition != null) {
      await windowManager.setPosition(_normalPosition!);
    } else {
      await windowManager.center();
    }
    
    // 10. 取消置顶
    await windowManager.setAlwaysOnTop(false);
    
    // 11. 显示任务栏图标
    await windowManager.setSkipTaskbar(false);
    
    // 12. 切换UI状态
    setState(() {
      _isMiniMode = false;
      _windowOpacity = 1.0;
    });
    
    // 13. 显示窗口
    await windowManager.show();
    await windowManager.focus();
    
    // 14. 结束过渡
    setState(() {
      _isTransitioning = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'Pease',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme(_dark),
      home: KeyboardListener(
        focusNode: FocusNode(),
        autofocus: true,
        onKeyEvent: _handleKeyEvent,
        child: _isMiniMode 
            ? MiniPlayerWidget(
                isDarkMode: _dark,
                isPlaying: _isPlaying,
                masterVolume: _masterVolume,
                timerRemainingSeconds: _timerRemainingSeconds,
                onTogglePlay: _miniTogglePlay,
                onMasterVolumeChanged: _setMiniMasterVolume,
                onExpand: _exitMiniMode,
              )
            : AnimatedOpacity(
                opacity: _windowOpacity,
                duration: const Duration(milliseconds: 200),
                child: HomeScreen(
                  isDarkMode: _dark,
                ),
              ),
      ),
    );
  }
  
  void _miniTogglePlay() async {
    if (_isPlaying) {
      await audioService.pauseAll();
      setState(() => _isPlaying = false);
      
      // 更新保存的声音状态
      if (_savedSoundStates != null) {
        for (var state in _savedSoundStates!) {
          state['playing'] = false;
        }
      }
    } else {
      await audioService.resumeAll();
      setState(() => _isPlaying = true);
      
      // 更新保存的声音状态
      if (_savedSoundStates != null) {
        for (var state in _savedSoundStates!) {
          state['playing'] = true;
        }
      }
    }
  }
  
  void _setMiniMasterVolume(double volume) async {
    setState(() {
      _masterVolume = volume;
    });
    
    // 更新所有正在播放的音频的音量
    final playingFiles = audioService.getPlayingAudioFiles();
    for (final file in playingFiles) {
      await audioService.setVolume(file, volume);
    }
  }
  
  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      // 空格键: 播放/暂停
      if (event.logicalKey == LogicalKeyboardKey.space) {
        _onTogglePlay?.call();
      }
      // Escape: 停止全部 或 退出迷你模式
      else if (event.logicalKey == LogicalKeyboardKey.escape) {
        if (_isMiniMode) {
          _exitMiniMode();
        } else {
          _onStopAll?.call();
        }
      }
      // 数字键 1-7: 切换分类
      else if (event.logicalKey.keyId >= LogicalKeyboardKey.digit1.keyId &&
               event.logicalKey.keyId <= LogicalKeyboardKey.digit7.keyId) {
        final index = event.logicalKey.keyId - LogicalKeyboardKey.digit1.keyId;
        // 通过 HomeScreen 处理
      }
    }
  }
}

/// 迷你播放器组件 - 参考样式重新设计
class MiniPlayerWidget extends StatelessWidget {
  final bool isDarkMode;
  final bool isPlaying;
  final double masterVolume;
  final int timerRemainingSeconds;
  final VoidCallback onTogglePlay;
  final ValueChanged<double> onMasterVolumeChanged;
  final VoidCallback onExpand;
  
  const MiniPlayerWidget({
    super.key,
    required this.isDarkMode,
    required this.isPlaying,
    required this.masterVolume,
    required this.timerRemainingSeconds,
    required this.onTogglePlay,
    required this.onMasterVolumeChanged,
    required this.onExpand,
  });

  @override
  Widget build(BuildContext context) {
    final d = isDarkMode;
    final bgColor = d ? const Color(0xFF1E1E1E) : const Color(0xFFF5F5F5);
    
    return Material(
      color: bgColor,
      child: GestureDetector(
        onPanStart: (details) {
          windowManager.startDragging();
        },
        child: Container(
          color: bgColor,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
            // 播放/暂停按钮
            GestureDetector(
              onTap: onTogglePlay,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.accent,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isPlaying ? Icons.pause : Icons.play_arrow,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
            
            const SizedBox(width: 16),
            
            // 音量图标
            Icon(
              Icons.volume_up,
              color: AppTheme.text2(d),
              size: 20,
            ),
            
            const SizedBox(width: 10),
            
            // 音量滑块
            Expanded(
              child: SliderTheme(
                data: SliderThemeData(
                  trackHeight: 3,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                  overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                  activeTrackColor: AppTheme.accent,
                  inactiveTrackColor: d 
                      ? const Color(0xFF3A3A3A) 
                      : const Color(0xFFD0D0D0),
                  thumbColor: AppTheme.accent,
                  overlayColor: AppTheme.accent.withOpacity(0.2),
                ),
                child: Slider(
                  value: masterVolume,
                  onChanged: onMasterVolumeChanged,
                ),
              ),
            ),
            
            const SizedBox(width: 10),
            
            // 定时器显示（如果有）
            if (timerRemainingSeconds > 0) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.accent.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.timer,
                      size: 12,
                      color: AppTheme.accent,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatTime(timerRemainingSeconds),
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.accent,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
            ],
            
            // 展开按钮
            GestureDetector(
              onTap: onExpand,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: d 
                      ? const Color(0xFF2A2A2A) 
                      : const Color(0xFFE0E0E0),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  Icons.open_in_full,
                  color: AppTheme.text2(d),
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
  
  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
}
