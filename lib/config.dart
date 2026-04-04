import 'package:shared_preferences/shared_preferences.dart';

class AppConfig {
  static const _kBaseUrlKey = 'base_url';

  // เปลี่ยนจาก const -> String ปกติ
  static String baseUrl = "http://111.111.0.101:8000";

  static String get streamUrl => "$baseUrl/stream";
  static String get eventsUrl => "$baseUrl/events";
  static String get statusUrl => "$baseUrl/status";

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    baseUrl = prefs.getString(_kBaseUrlKey) ?? baseUrl;
  }

  static Future<void> setBaseUrl(String url) async {
    baseUrl = url;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kBaseUrlKey, url);
  }
}
