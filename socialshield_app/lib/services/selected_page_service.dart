import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SelectedPageService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static String? pageId;
  static String? pageName;
  static String? pageAccessToken;

  static String get _userKey {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
    return uid;
  }

  static String get _pageIdKey => 'selected_page_id_$_userKey';
  static String get _pageNameKey => 'selected_page_name_$_userKey';
  static String get _pageTokenKey => 'selected_page_token_$_userKey';

  static bool get hasSelectedPage {
    return pageId != null &&
        pageId!.isNotEmpty &&
        pageAccessToken != null &&
        pageAccessToken!.isNotEmpty;
  }

  static Future<void> loadSelectedPage() async {
    pageId = await _storage.read(key: _pageIdKey);
    pageName = await _storage.read(key: _pageNameKey);
    pageAccessToken = await _storage.read(key: _pageTokenKey);
  }

  static Future<void> selectPage({
    required String id,
    required String name,
    required String accessToken,
  }) async {
    pageId = id;
    pageName = name;
    pageAccessToken = accessToken;

    await _storage.write(key: _pageIdKey, value: id);
    await _storage.write(key: _pageNameKey, value: name);
    await _storage.write(key: _pageTokenKey, value: accessToken);
  }

  static Future<void> clear() async {
    pageId = null;
    pageName = null;
    pageAccessToken = null;

    await _storage.delete(key: _pageIdKey);
    await _storage.delete(key: _pageNameKey);
    await _storage.delete(key: _pageTokenKey);
  }
}