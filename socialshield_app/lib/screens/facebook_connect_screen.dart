import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/facebook_auth_service.dart';
import '../services/selected_page_service.dart';

class FacebookConnectScreen extends StatefulWidget {
  const FacebookConnectScreen({super.key});

  @override
  State<FacebookConnectScreen> createState() => _FacebookConnectScreenState();
}

class _FacebookConnectScreenState extends State<FacebookConnectScreen> {
  final FacebookAuthService facebookAuthService = FacebookAuthService();
  final ApiService apiService = ApiService();

  bool isLoading = false;
  String? errorMessage;
  List<dynamic> pages = [];

  static const Color primaryBlue = Color(0xff1554B8);
  static const Color darkBlue = Color(0xff0E3E8A);
  static const Color accentBlue = Color(0xff2F76FF);
  static const Color lightBlue = Color(0xffEAF2FF);
  static const Color backgroundColor = Color(0xffF6F8FB);
  static const Color cardColor = Colors.white;
  static const Color textDark = Color(0xff111827);
  static const Color textMuted = Color(0xff6B7280);
  static const Color borderColor = Color(0xffE5E7EB);
  static const Color dangerRed = Color(0xffEF4444);
  static const Color successGreen = Color(0xff10B981);

  Future<void> loginAndLoadPages() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
      pages = [];
    });

    try {
      final token = await facebookAuthService.loginAndGetToken();

      if (token == null) {
        if (!mounted) return;

        setState(() {
          errorMessage = 'Facebook login was cancelled or failed.';
        });

        return;
      }

      final result = await apiService.getFacebookPages(token);

      if (!mounted) return;

      setState(() {
        pages = result;
      });

      if (result.isEmpty) {
        setState(() {
          errorMessage = 'No Facebook Pages found for this account.';
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> selectPage(Map<String, dynamic> page) async {
    final pageId = page['id']?.toString();
    final pageName = page['name']?.toString() ?? 'Unnamed Page';
    final pageAccessToken = page['access_token']?.toString();

    if (pageId == null || pageId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This page does not have a valid page ID.'),
        ),
      );
      return;
    }

    if (pageAccessToken == null || pageAccessToken.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This page does not have a valid access token.'),
        ),
      );
      return;
    }

    await SelectedPageService.selectPage(
      id: pageId,
      name: pageName,
      accessToken: pageAccessToken,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$pageName connected successfully.'),
      ),
    );

    Navigator.pop(context, true);
  }

  Widget _header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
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
            IconButton(
              onPressed: () => Navigator.pop(context, false),
              icon: const Icon(Icons.arrow_back_rounded),
              color: Colors.white,
              style: IconButton.styleFrom(
                backgroundColor: Colors.white24,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Connect Your Page',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Login with Facebook and select a page',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _connectCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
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
          const Icon(
            Icons.facebook,
            size: 50,
            color: primaryBlue,
          ),
          const SizedBox(height: 12),
          const Text(
            'Connect Facebook Page',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textDark,
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Login with your Facebook account. SocialShield will show the pages you manage in real time, then you can choose which page to moderate.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textMuted,
              fontSize: 13,
              height: 1.4,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: isLoading ? null : loginAndLoadPages,
              icon: const Icon(Icons.login_rounded),
              label: Text(
                isLoading ? 'Connecting...' : 'Login with Facebook',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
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
          ),
        ],
      ),
    );
  }

  Widget _errorBox() {
    if (errorMessage == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.red.shade100),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline,
            color: dangerRed,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              errorMessage!,
              style: const TextStyle(
                color: dangerRed,
                fontWeight: FontWeight.w800,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _selectedInfoBox() {
    if (!SelectedPageService.hasSelectedPage) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: successGreen.withOpacity(0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: successGreen.withOpacity(0.20)),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Color(0xffD1FAE5),
            child: Icon(
              Icons.check_rounded,
              color: successGreen,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Currently connected: ${SelectedPageService.pageName}',
              style: const TextStyle(
                color: textDark,
                fontWeight: FontWeight.w800,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pageCard(Map<String, dynamic> page) {
    final pageName = page['name']?.toString() ?? 'Unnamed Page';
    final pageId = page['id']?.toString() ?? 'No ID';
    final picture = page['picture']?.toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 8,
        ),
        leading: CircleAvatar(
          backgroundColor: lightBlue,
          backgroundImage:
              picture != null && picture.isNotEmpty ? NetworkImage(picture) : null,
          child: picture == null || picture.isEmpty
              ? const Icon(Icons.facebook, color: primaryBlue)
              : null,
        ),
        title: Text(
          pageName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: textDark,
            fontWeight: FontWeight.w900,
          ),
        ),
        subtitle: Text(
          'Page ID: $pageId',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => selectPage(page),
      ),
    );
  }

  Widget _pagesList() {
    if (pages.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 18),
        const Text(
          'Your Facebook Pages',
          style: TextStyle(
            color: textDark,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Select the page you want SocialShield to moderate.',
          style: TextStyle(
            color: textMuted,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        ...pages.map((page) => _pageCard(page as Map<String, dynamic>)),
      ],
    );
  }

  Widget _loadingBox() {
    if (!isLoading) return const SizedBox.shrink();

    return const Padding(
      padding: EdgeInsets.only(top: 18),
      child: Center(
        child: Column(
          children: [
            CircularProgressIndicator(color: primaryBlue),
            SizedBox(height: 12),
            Text(
              'Fetching your Facebook pages...',
              style: TextStyle(
                color: textMuted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _helpText() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 18),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: lightBlue,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: primaryBlue.withOpacity(0.10)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: primaryBlue,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Only pages managed by your Facebook account will appear here. After selecting a page, dashboard comments will load from that selected page.',
              style: TextStyle(
                color: darkBlue,
                fontWeight: FontWeight.w700,
                fontSize: 13,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Column(
        children: [
          _header(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
              children: [
                _selectedInfoBox(),
                _connectCard(),
                _errorBox(),
                _loadingBox(),
                _pagesList(),
                _helpText(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}