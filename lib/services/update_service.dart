import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// 更新信息
class UpdateInfo {
  final String latestVersion;
  final String currentVersion;
  final String downloadUrl;
  final String releaseNotes;
  final bool forceUpdate;
  
  UpdateInfo({
    required this.latestVersion,
    required this.currentVersion,
    required this.downloadUrl,
    required this.releaseNotes,
    required this.forceUpdate,
  });
  
  bool get hasNewVersion => _compareVersions(latestVersion, currentVersion) > 0;
  
  /// 比较版本号 (返回: 1=v1>v2, 0=相等, -1=v1<v2)
  static int _compareVersions(String v1, String v2) {
    final parts1 = v1.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final parts2 = v2.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    
    final maxLen = parts1.length > parts2.length ? parts1.length : parts2.length;
    
    for (int i = 0; i < maxLen; i++) {
      final p1 = i < parts1.length ? parts1[i] : 0;
      final p2 = i < parts2.length ? parts2[i] : 0;
      
      if (p1 > p2) return 1;
      if (p1 < p2) return -1;
    }
    
    return 0;
  }
}

/// 更新服务
class UpdateService {
  // TODO: 替换为你的服务器地址
  // Mock 地址用于测试
  static const _versionCheckUrl = 'https://example.com/api/pease/version.json';
  
  /// Mock 数据 (开发时使用)
  static const _useMock = true;
  static const _mockResponse = '''
  {
    "latest_version": "1.0.1",
    "download_url": "https://example.com/download/Pease_Setup_1.0.1.exe",
    "release_notes": "- 新增自定义预设功能\\n- 优化定时器体验\\n- 修复若干问题",
    "force_update": false
  }
  ''';
  
  /// 检查更新
  Future<UpdateInfo?> checkForUpdate() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;
      
      String jsonStr;
      
      if (_useMock) {
        // 使用 Mock 数据
        jsonStr = _mockResponse;
      } else {
        // 从服务器获取
        final response = await http.get(Uri.parse(_versionCheckUrl));
        if (response.statusCode != 200) {
          return null;
        }
        jsonStr = response.body;
      }
      
      final data = jsonDecode(jsonStr);
      
      return UpdateInfo(
        latestVersion: data['latest_version'] ?? currentVersion,
        currentVersion: currentVersion,
        downloadUrl: data['download_url'] ?? '',
        releaseNotes: data['release_notes'] ?? '',
        forceUpdate: data['force_update'] ?? false,
      );
    } catch (e) {
      print('检查更新失败: $e');
      return null;
    }
  }
  
  /// 打开下载链接
  Future<void> openDownloadUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}
