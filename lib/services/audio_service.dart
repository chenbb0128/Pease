import 'package:audioplayers/audioplayers.dart';

/// 音频服务 - 管理所有白噪音的播放
class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();
  
  // 每个声音对应一个播放器，支持同时播放多个
  final Map<String, AudioPlayer> _players = {};
  
  /// 检查是否有音频正在播放
  bool hasPlayingAudio() {
    for (final player in _players.values) {
      if (player.state == PlayerState.playing) {
        return true;
      }
    }
    return false;
  }
  
  /// 获取正在播放的音频文件列表
  List<String> getPlayingAudioFiles() {
    final playingFiles = <String>[];
    for (final entry in _players.entries) {
      if (entry.value.state == PlayerState.playing) {
        playingFiles.add(entry.key);
      }
    }
    return playingFiles;
  }
  
  /// 检查指定音频是否正在播放
  bool isPlaying(String audioFile) {
    final player = _players[audioFile];
    return player?.state == PlayerState.playing;
  }
  
  /// 播放指定音频
  Future<void> play(String audioFile, {double volume = 0.5}) async {
    if (!_players.containsKey(audioFile)) {
      final player = AudioPlayer();
      // 设置循环播放
      await player.setReleaseMode(ReleaseMode.loop);
      _players[audioFile] = player;
    }
    
    final player = _players[audioFile]!;
    await player.setVolume(volume);
    await player.play(AssetSource('audio/$audioFile'));
  }
  
  /// 暂停指定音频
  Future<void> pause(String audioFile) async {
    final player = _players[audioFile];
    if (player != null) {
      await player.pause();
    }
  }
  
  /// 恢复播放
  Future<void> resume(String audioFile) async {
    final player = _players[audioFile];
    if (player != null) {
      await player.resume();
    }
  }
  
  /// 停止指定音频
  Future<void> stop(String audioFile) async {
    final player = _players[audioFile];
    if (player != null) {
      await player.stop();
    }
  }
  
  /// 设置音量
  Future<void> setVolume(String audioFile, double volume) async {
    final player = _players[audioFile];
    if (player != null) {
      await player.setVolume(volume);
    }
  }
  
  /// 停止所有音频
  Future<void> stopAll() async {
    for (final player in _players.values) {
      await player.stop();
    }
  }
  
  /// 暂停所有音频
  Future<void> pauseAll() async {
    for (final player in _players.values) {
      await player.pause();
    }
  }
  
  /// 恢复所有音频
  Future<void> resumeAll() async {
    for (final player in _players.values) {
      await player.resume();
    }
  }
  
  /// 渐淡停止所有音频
  Future<void> fadeOutAll({Duration duration = const Duration(seconds: 3)}) async {
    final steps = 30;
    final stepDuration = duration.inMilliseconds ~/ steps;
    
    // 获取当前各播放器音量
    final volumes = <String, double>{};
    for (final entry in _players.entries) {
      volumes[entry.key] = 1.0; // 假设当前音量为1
    }
    
    for (int i = steps; i >= 0; i--) {
      final factor = i / steps;
      for (final entry in _players.entries) {
        final targetVolume = (volumes[entry.key] ?? 1.0) * factor;
        await entry.value.setVolume(targetVolume);
      }
      await Future.delayed(Duration(milliseconds: stepDuration));
    }
    
    await pauseAll();
  }
  
  /// 渐入播放
  Future<void> fadeIn(String audioFile, {
    double targetVolume = 0.5,
    Duration duration = const Duration(seconds: 2),
  }) async {
    if (!_players.containsKey(audioFile)) {
      final player = AudioPlayer();
      await player.setReleaseMode(ReleaseMode.loop);
      _players[audioFile] = player;
    }
    
    final player = _players[audioFile]!;
    await player.setVolume(0);
    await player.play(AssetSource('audio/$audioFile'));
    
    final steps = 20;
    final stepDuration = duration.inMilliseconds ~/ steps;
    
    for (int i = 1; i <= steps; i++) {
      final volume = targetVolume * (i / steps);
      await player.setVolume(volume);
      await Future.delayed(Duration(milliseconds: stepDuration));
    }
  }
  
  /// 释放资源
  Future<void> dispose() async {
    for (final player in _players.values) {
      await player.dispose();
    }
    _players.clear();
  }
}
