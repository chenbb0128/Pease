import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// 用户偏好设置服务
class PreferencesService {
  static const _keyDarkMode = 'dark_mode';
  static const _keyLastCategory = 'last_category';
  static const _keyLastSounds = 'last_sounds';
  static const _keyCustomPresets = 'custom_presets';
  static const _keySkippedVersion = 'skipped_version';
  
  SharedPreferences? _prefs;
  
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }
  
  // ===== 主题模式 =====
  bool get isDarkMode => _prefs?.getBool(_keyDarkMode) ?? true;
  
  Future<void> setDarkMode(bool value) async {
    await _prefs?.setBool(_keyDarkMode, value);
  }
  
  // ===== 上次选择的分类 =====
  int get lastCategory => _prefs?.getInt(_keyLastCategory) ?? 0;
  
  Future<void> setLastCategory(int value) async {
    await _prefs?.setInt(_keyLastCategory, value);
  }
  
  // ===== 上次播放的声音状态 =====
  /// 保存声音状态: [{title: volume, playing: bool}]
  Future<void> saveLastSounds(List<Map<String, dynamic>> sounds) async {
    final json = jsonEncode(sounds);
    await _prefs?.setString(_keyLastSounds, json);
  }
  
  List<Map<String, dynamic>>? getLastSounds() {
    final json = _prefs?.getString(_keyLastSounds);
    if (json == null) return null;
    try {
      final list = jsonDecode(json) as List;
      return list.cast<Map<String, dynamic>>();
    } catch (e) {
      return null;
    }
  }
  
  // ===== 自定义预设 =====
  Future<void> saveCustomPresets(List<Map<String, dynamic>> presets) async {
    final json = jsonEncode(presets);
    await _prefs?.setString(_keyCustomPresets, json);
  }
  
  List<Map<String, dynamic>> getCustomPresets() {
    final json = _prefs?.getString(_keyCustomPresets);
    if (json == null) return [];
    try {
      final list = jsonDecode(json) as List;
      return list.cast<Map<String, dynamic>>();
    } catch (e) {
      return [];
    }
  }
  
  Future<void> addCustomPreset(String name, Map<String, double> sounds) async {
    final presets = getCustomPresets();
    presets.add({'name': name, 'sounds': sounds});
    await saveCustomPresets(presets);
  }
  
  Future<void> removeCustomPreset(int index) async {
    final presets = getCustomPresets();
    if (index >= 0 && index < presets.length) {
      presets.removeAt(index);
      await saveCustomPresets(presets);
    }
  }
  
  // ===== 跳过的版本 =====
  String? get skippedVersion => _prefs?.getString(_keySkippedVersion);
  
  Future<void> setSkippedVersion(String version) async {
    await _prefs?.setString(_keySkippedVersion, version);
  }
  
  Future<void> clearSkippedVersion() async {
    await _prefs?.remove(_keySkippedVersion);
  }
}
