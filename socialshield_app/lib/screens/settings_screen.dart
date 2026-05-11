import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/facebook_auth_service.dart';
import '../utils/app_constants.dart';
import 'change_password_screen.dart';
import 'delete_account_screen.dart';
import '../services/selected_page_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AuthService authService = AuthService();
  final ApiService apiService = ApiService();
  final FacebookAuthService facebookAuthService = FacebookAuthService();

  bool isLoading = false;
  String? errorMessage;
  Map<String, dynamic>? healthData;

  static const Color primaryBlue = Color(0xff1554B8);
  static const Color darkBlue = Color(0xff0E3E8A);
  static const Color accentBlue = Color(0xff2F76FF);
  static const Color lightBlue = Color(0xffEAF2FF);
  static const Color backgroundColor = Color(0xffF6F8FB);
  static const Color cardColor = Colors.white;
  static const Color textDark = Color(0xff111827);
  static const Color textMuted = Color(0xff6B7280);
  static const Color borderColor = Color(0xffE5E7EB);

  static const Color successGreen = Color(0xff10B981);
  static const Color dangerRed = Color(0xffEF4444);

  @override
  void initState() {
    super.initState();
    checkBackendHealth();
  }

  Future<void> checkBackendHealth() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await apiService.checkHealth();

      if (!mounted) return;

      setState(() {
        healthData = result;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage =
            'Backend connection failed. Make sure Flask server is running.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> connectFacebookPage() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final token = await facebookAuthService.loginAndGetToken();

      if (token == null) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Facebook login was cancelled or failed.'),
          ),
        );

        return;
      }

      final pages = await apiService.getFacebookPages(token);

      if (!mounted) return;

      if (pages.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No Facebook Pages found for this account.'),
          ),
        );

        return;
      }

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (_) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Select Facebook Page',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Choose the page you want to connect with SocialShield.',
                      style: TextStyle(
                        color: textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...pages.map((page) {
                      final pageMap = page as Map<String, dynamic>;
                      final pageName =
                          pageMap['name']?.toString() ?? 'Unnamed Page';
                      final pageId = pageMap['id']?.toString() ?? 'No ID';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xffF8FAFC),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: borderColor),
                        ),
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: lightBlue,
                            child: Icon(
                              Icons.facebook,
                              color: primaryBlue,
                            ),
                          ),
                          title: Text(
                            pageName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              color: textDark,
                            ),
                          ),
                          subtitle: Text(
                            'Page ID: $pageId',
                            style: const TextStyle(
                              color: textMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () {
                            Navigator.pop(context);

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content:
                                    Text('$pageName connected successfully.'),
                              ),
                            );
                          },
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),
          );
        },
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Widget _appLogo() {
    return Container(
      height: 48,
      width: 48,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.14),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Image.asset(
        'assets/images/app_icon.png',
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [darkBlue, primaryBlue, accentBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(34),
          bottomRight: Radius.circular(34),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            _appLogo(),
            const SizedBox(width: 13),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Settings',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.3,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Account and system status',
                    maxLines: 2,
                    overflow: TextOverflow.visible,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12.5,
                      height: 1.25,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: isLoading ? null : checkBackendHealth,
              icon: const Icon(Icons.refresh_rounded),
              color: Colors.white,
              style: IconButton.styleFrom(
                backgroundColor: Colors.white24,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget statusBadge({
    required String text,
    required bool isOk,
  }) {
    final color = isOk ? successGreen : dangerRed;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.24)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11.5,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: lightBlue,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: primaryBlue, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: textDark,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget infoTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    Color iconColor = primaryBlue,
    Color iconBackground = lightBlue,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xffF8FAFC),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xffE2E8F0)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  height: 42,
                  width: 42,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    icon,
                    color: iconColor,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: textDark,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: textMuted,
                          fontSize: 12.5,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 10),
                  trailing,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _errorBox() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.red.shade100),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: dangerRed),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              errorMessage ?? 'Something went wrong.',
              style: const TextStyle(
                color: dangerRed,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _loadingBox() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor),
      ),
      child: const Column(
        children: [
          CircularProgressIndicator(color: primaryBlue),
          SizedBox(height: 14),
          Text(
            'Checking backend health...',
            style: TextStyle(
              color: textMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _primaryButton({
    required String label,
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w900,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          disabledBackgroundColor: primaryBlue.withOpacity(0.45),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }

  Widget _logoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton.icon(
        onPressed: () async {
          await SelectedPageService.clear();
          await authService.logout();
        },
        style: OutlinedButton.styleFrom(
          foregroundColor: dangerRed,
          side: const BorderSide(color: dangerRed),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        icon: const Icon(Icons.logout_rounded),
        label: const Text(
          'Logout',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
    );
  }

  Widget _securityNote() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: lightBlue,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: primaryBlue.withOpacity(0.10)),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.verified_user_outlined,
            color: primaryBlue,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Facebook Page Access Token is stored securely in the Flask backend and never exposed inside the mobile app.',
              style: TextStyle(
                color: darkBlue,
                fontWeight: FontWeight.w800,
                fontSize: 13,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _providerLabel(List<String> providers) {
    if (providers.contains('password')) return 'Email / Password';
    if (providers.contains('google.com')) return 'Google';
    if (providers.isEmpty) return 'Unknown';
    return providers.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    final displayName = user?.displayName?.trim().isNotEmpty == true
        ? user!.displayName!
        : 'SocialShield User';

    final providers =
        user?.providerData.map((provider) => provider.providerId).toList() ??
            [];

    final isPasswordUser = providers.contains('password');
    final isGoogleUser = providers.contains('google.com');

    final backendConnected = healthData?['backend'] == 'connected';
    final aiLoaded = healthData?['ai_model'] == 'loaded';
    final firebaseConnected = healthData?['firebase'] == 'connected';
    final pageId = healthData?['page_id']?.toString() ?? 'Not available';

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Column(
        children: [
          _header(),
          Expanded(
            child: RefreshIndicator(
              color: primaryBlue,
              onRefresh: checkBackendHealth,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                children: [
                  _sectionCard(
                    title: 'Account',
                    icon: Icons.person_outline,
                    children: [
                      infoTile(
                        icon: Icons.account_circle_outlined,
                        title: displayName,
                        subtitle: user?.email ?? 'No email available',
                        trailing: statusBadge(
                          text: 'Logged In',
                          isOk: true,
                        ),
                      ),
                      infoTile(
                        icon: isGoogleUser && !isPasswordUser
                            ? Icons.g_mobiledata
                            : Icons.lock_outline,
                        title: 'Sign-in Method',
                        subtitle: _providerLabel(providers),
                        trailing: statusBadge(
                          text: isGoogleUser && !isPasswordUser
                              ? 'Google'
                              : 'Password',
                          isOk: true,
                        ),
                      ),
                    ],
                  ),
                  _sectionCard(
                    title: 'Account Security',
                    icon: Icons.lock_reset_outlined,
                    children: [
                      if (isPasswordUser)
                        infoTile(
                          icon: Icons.password_outlined,
                          title: 'Change Password',
                          subtitle:
                              'Update your password using your current password.',
                          trailing: const Icon(
                            Icons.chevron_right_rounded,
                            color: textMuted,
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ChangePasswordScreen(),
                              ),
                            );
                          },
                        )
                      else
                        infoTile(
                          icon: Icons.g_mobiledata,
                          title: 'Password Managed by Google',
                          subtitle:
                              'You signed in with Google. Change your password from your Google Account settings.',
                          trailing: statusBadge(
                            text: 'Google',
                            isOk: true,
                          ),
                        ),
                      infoTile(
                        icon: Icons.delete_forever_outlined,
                        title: 'Delete Account',
                        subtitle:
                            'Permanently delete your SocialShield account.',
                        iconColor: dangerRed,
                        iconBackground: Colors.redAccent.withOpacity(0.10),
                        trailing: const Icon(
                          Icons.chevron_right_rounded,
                          color: dangerRed,
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const DeleteAccountScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  _sectionCard(
                    title: 'Backend Status',
                    icon: Icons.cloud_done_outlined,
                    children: [
                      if (isLoading)
                        _loadingBox()
                      else if (errorMessage != null)
                        _errorBox()
                      else ...[
                        infoTile(
                          icon: Icons.cloud_done_outlined,
                          title: 'Backend Connection',
                          subtitle: backendConnected
                              ? 'Flask backend is connected successfully.'
                              : 'Backend is not connected.',
                          trailing: statusBadge(
                            text: backendConnected ? 'Connected' : 'Offline',
                            isOk: backendConnected,
                          ),
                        ),
                        infoTile(
                          icon: Icons.psychology_outlined,
                          title: 'AI Model',
                          subtitle: aiLoaded
                              ? 'Sentiment model is loaded and ready.'
                              : 'AI model is not loaded.',
                          trailing: statusBadge(
                            text: aiLoaded ? 'Loaded' : 'Failed',
                            isOk: aiLoaded,
                          ),
                        ),
                        infoTile(
                          icon: Icons.storage_outlined,
                          title: 'Firebase Firestore',
                          subtitle: firebaseConnected
                              ? 'Firestore moderation history is connected.'
                              : 'Firebase connection failed.',
                          trailing: statusBadge(
                            text: firebaseConnected ? 'Connected' : 'Offline',
                            isOk: firebaseConnected,
                          ),
                        ),
                        infoTile(
                          icon: Icons.facebook_outlined,
                          title: 'Facebook Page ID',
                          subtitle: pageId,
                          trailing: statusBadge(
                            text: pageId == 'Not available'
                                ? 'Missing'
                                : 'Active',
                            isOk: pageId != 'Not available',
                          ),
                        ),
                      ],
                    ],
                  ),
                  _sectionCard(
                    title: 'Configuration',
                    icon: Icons.settings_outlined,
                    children: [
                      infoTile(
                        icon: Icons.link_outlined,
                        title: 'Backend URL',
                        subtitle: AppConstants.baseUrl,
                      ),
                      _securityNote(),
                    ],
                  ),
                  _sectionCard(
                    title: 'Facebook Login',
                    icon: Icons.facebook_outlined,
                    children: [
                      infoTile(
                        icon: Icons.facebook,
                        title: 'Connect Facebook Page',
                        subtitle:
                            'Login with Facebook and select a page for moderation.',
                        trailing: const Icon(
                          Icons.chevron_right_rounded,
                          color: textMuted,
                        ),
                        onTap: isLoading ? null : connectFacebookPage,
                      ),
                    ],
                  ),
                  _primaryButton(
                    label: isLoading
                        ? 'Testing Connection...'
                        : 'Test Backend Connection',
                    icon: Icons.health_and_safety_outlined,
                    onPressed: isLoading ? null : checkBackendHealth,
                  ),
                  const SizedBox(height: 12),
                  _logoutButton(),
                  const SizedBox(height: 18),
                  const Text(
                    'SocialShield uses Firebase Authentication for user access and Flask APIs for AI moderation.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: textMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}