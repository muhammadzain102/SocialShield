import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

class FacebookAuthService {
  Future<String?> loginAndGetToken() async {
    final LoginResult result = await FacebookAuth.instance.login(
      permissions: [
        'public_profile',
        'email',
        'pages_show_list',
        'pages_read_engagement',
        'pages_manage_engagement',
      ],
    );

    if (result.status == LoginStatus.success) {
      return result.accessToken?.tokenString;
    }

    return null;
  }

  Future<void> logout() async {
    await FacebookAuth.instance.logOut();
  }
}