import 'package:flutter/material.dart';

import '../models/comment_model.dart';
import '../services/api_service.dart';
import '../services/selected_page_service.dart';
import 'facebook_connect_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ApiService apiService = ApiService();

  bool isLoading = false;
  String? errorMessage;

  List<CommentModel> comments = [];
  Map<String, dynamic> historySummary = {};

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
  static const Color warningAmber = Color(0xffF59E0B);
  static const Color dangerRed = Color(0xffEF4444);
  static const Color neutralSlate = Color(0xff64748B);
  static const Color purple = Color(0xff7C3AED);

  @override
  void initState() {
    super.initState();
    initializeDashboard();
  }

  Future<void> initializeDashboard() async {
    await SelectedPageService.loadSelectedPage();

    if (!mounted) return;

    if (SelectedPageService.hasSelectedPage) {
      await loadDashboardData();
    } else {
      setState(() {});
    }
  }

  Future<void> loadDashboardData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final fetchedComments = await apiService.fetchComments();
      final summary = await apiService.getHistorySummary();

      if (!mounted) return;

      setState(() {
        comments = fetchedComments;
        historySummary = summary;
      });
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

  Future<void> openFacebookConnect() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const FacebookConnectScreen(),
      ),
    );

    if (result == true) {
      await loadDashboardData();
    } else {
      if (mounted) {
        setState(() {});
      }
    }
  }

  int get positiveCount {
    return comments.where((item) => item.sentiment == 'positive').length;
  }

  int get negativeCount {
    return comments.where((item) => item.sentiment == 'negative').length;
  }

  int get neutralCount {
    return comments.where((item) => item.sentiment == 'neutral').length;
  }

  int get highRiskCount {
    return comments.where((item) => item.riskLevel == 'high').length;
  }

  int get mediumRiskCount {
    return comments.where((item) => item.riskLevel == 'medium').length;
  }

  int summaryValue(String key) {
    final value = historySummary[key];

    if (value is int) return value;
    if (value is double) return value.toInt();

    return int.tryParse(value?.toString() ?? '0') ?? 0;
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

  Widget _connectButton() {
    final connected = SelectedPageService.hasSelectedPage;
    final pageName = SelectedPageService.pageName ?? 'No page connected';

    return Container(
      margin: const EdgeInsets.fromLTRB(18, 16, 18, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: connected ? successGreen.withOpacity(0.12) : lightBlue,
            child: Icon(
              Icons.facebook,
              color: connected ? successGreen : primaryBlue,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  connected ? 'Connected Page' : 'Connect Your Page',
                  style: const TextStyle(
                    color: textDark,
                    fontWeight: FontWeight.w900,
                    fontSize: 14.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  connected ? pageName : 'Login with Facebook and select a page',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: textMuted,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: isLoading ? null : openFacebookConnect,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryBlue,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              connected ? 'Change' : 'Connect',
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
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
                    'SocialShield',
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
                    'AI Comment Moderation Dashboard',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: isLoading ? null : loadDashboardData,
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

  Widget _sectionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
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
        crossAxisAlignment: CrossAxisAlignment.start,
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: textDark,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: textMuted,
                        fontSize: 12.5,
                        height: 1.25,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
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

  Widget _metricTile({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 118),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 32,
                width: 32,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const Spacer(),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    value,
                    style: TextStyle(
                      color: color,
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: textDark,
              fontSize: 12,
              height: 1.25,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _twoColumnGrid(List<Widget> items) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = (constraints.maxWidth - 12) / 2;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: items
              .map(
                (item) => SizedBox(
                  width: itemWidth,
                  child: item,
                ),
              )
              .toList(),
        );
      },
    );
  }

  Widget _analyticsOverview() {
    final selectedName = SelectedPageService.pageName;

    return _sectionCard(
      title: 'Analytics Overview',
      subtitle: selectedName == null
          ? 'Live comment sentiment breakdown'
          : 'Showing comments from $selectedName',
      icon: Icons.analytics_outlined,
      children: [
        _twoColumnGrid([
          _metricTile(
            title: 'Total Live Comments',
            value: comments.length.toString(),
            icon: Icons.comment_outlined,
            color: primaryBlue,
          ),
          _metricTile(
            title: 'Positive Comments',
            value: positiveCount.toString(),
            icon: Icons.thumb_up_alt_outlined,
            color: successGreen,
          ),
          _metricTile(
            title: 'Negative Comments',
            value: negativeCount.toString(),
            icon: Icons.warning_amber_outlined,
            color: dangerRed,
          ),
          _metricTile(
            title: 'Neutral Comments',
            value: neutralCount.toString(),
            icon: Icons.remove_circle_outline,
            color: warningAmber,
          ),
        ]),
      ],
    );
  }

  Widget _riskOverview() {
    return _sectionCard(
      title: 'Risk Detection',
      subtitle: 'High and medium risk comments',
      icon: Icons.security_outlined,
      children: [
        _twoColumnGrid([
          _metricTile(
            title: 'High Risk Comments',
            value: highRiskCount.toString(),
            icon: Icons.shield_outlined,
            color: dangerRed,
          ),
          _metricTile(
            title: 'Medium Risk Comments',
            value: mediumRiskCount.toString(),
            icon: Icons.gpp_maybe_outlined,
            color: warningAmber,
          ),
        ]),
      ],
    );
  }

  Widget _historyOverview({
    required int hiddenCount,
    required int alreadyHiddenCount,
    required int cannotHideCount,
    required int totalHistory,
  }) {
    return _sectionCard(
      title: 'Moderation History',
      subtitle: 'Saved moderation action records',
      icon: Icons.history_outlined,
      children: [
        _twoColumnGrid([
          _metricTile(
            title: 'History Records',
            value: totalHistory.toString(),
            icon: Icons.history_toggle_off_outlined,
            color: purple,
          ),
          _metricTile(
            title: 'Hidden Successfully',
            value: hiddenCount.toString(),
            icon: Icons.visibility_off_outlined,
            color: successGreen,
          ),
          _metricTile(
            title: 'Already Hidden',
            value: alreadyHiddenCount.toString(),
            icon: Icons.check_circle_outline,
            color: primaryBlue,
          ),
          _metricTile(
            title: 'Cannot Hide',
            value: cannotHideCount.toString(),
            icon: Icons.block_outlined,
            color: neutralSlate,
          ),
        ]),
      ],
    );
  }

  Widget _actionButton({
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
            fontWeight: FontWeight.w800,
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

  Widget _quickActions() {
    return _sectionCard(
      title: 'Quick Actions',
      subtitle: 'Refresh the latest moderation data',
      icon: Icons.flash_on_outlined,
      children: [
        _actionButton(
          label: isLoading ? 'Refreshing...' : 'Refresh Dashboard',
          icon: Icons.refresh_rounded,
          onPressed: isLoading ? null : loadDashboardData,
        ),
      ],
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
      padding: const EdgeInsets.symmetric(vertical: 34),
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
            'Loading dashboard data...',
            style: TextStyle(
              color: textMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hiddenCount = summaryValue('hidden');
    final alreadyHiddenCount = summaryValue('already_hidden');
    final cannotHideCount = summaryValue('cannot_hide');
    final totalHistory = summaryValue('total_history');

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Column(
        children: [
          _header(),
          _connectButton(),
          Expanded(
            child: RefreshIndicator(
              color: primaryBlue,
              onRefresh: loadDashboardData,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                children: [
                  if (isLoading)
                    _loadingBox()
                  else if (errorMessage != null)
                    _errorBox()
                  else ...[
                    _analyticsOverview(),
                    const SizedBox(height: 16),
                    _riskOverview(),
                    const SizedBox(height: 16),
                    _historyOverview(
                      hiddenCount: hiddenCount,
                      alreadyHiddenCount: alreadyHiddenCount,
                      cannotHideCount: cannotHideCount,
                      totalHistory: totalHistory,
                    ),
                    const SizedBox(height: 16),
                    _quickActions(),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}