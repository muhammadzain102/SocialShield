import 'package:flutter/material.dart';

import '../models/comment_model.dart';
import '../services/api_service.dart';

class ModerationScreen extends StatefulWidget {
  const ModerationScreen({super.key});

  @override
  State<ModerationScreen> createState() => _ModerationScreenState();
}

class _ModerationScreenState extends State<ModerationScreen> {
  final ApiService apiService = ApiService();

  List<CommentModel> results = [];
  bool isLoading = false;
  String? errorMessage;
  String selectedAction = 'all';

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

  Future<void> moderateComments() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final data = await apiService.moderateComments();

      if (!mounted) return;

      setState(() {
        results = data;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  List<CommentModel> get filteredResults {
    if (selectedAction == 'all') {
      return results;
    }

    return results.where((item) => item.action == selectedAction).toList();
  }

  Color sentimentColor(String sentiment) {
    if (sentiment == 'positive') return successGreen;
    if (sentiment == 'negative') return dangerRed;
    return warningAmber;
  }

  Color riskColor(String risk) {
    if (risk == 'high') return dangerRed;
    if (risk == 'medium') return warningAmber;
    return successGreen;
  }

  Color actionColor(String action) {
    if (action == 'hidden') return successGreen;
    if (action == 'already_hidden') return primaryBlue;
    if (action == 'cannot_hide') return neutralSlate;
    if (action == 'permission_denied') return dangerRed;
    if (action == 'already_marked_spam') return purple;
    if (action == 'hide_failed') return dangerRed;
    if (action == 'already_processed') return primaryBlue;
    if (action == 'no_action') return warningAmber;
    return warningAmber;
  }

  String actionLabel(String? action) {
    switch (action) {
      case 'hidden':
        return 'Hidden Successfully';
      case 'already_hidden':
        return 'Already Hidden';
      case 'cannot_hide':
        return 'Cannot Hide';
      case 'permission_denied':
        return 'Permission Denied';
      case 'already_marked_spam':
        return 'Already Marked Spam';
      case 'already_processed':
        return 'Already Processed';
      case 'hide_failed':
        return 'Hide Failed';
      case 'no_action':
        return 'No Action';
      default:
        return action ?? 'Unknown';
    }
  }

  int get hiddenCount {
    return results.where((item) => item.action == 'hidden').length;
  }

  int get alreadyHiddenCount {
    return results.where((item) => item.action == 'already_hidden').length;
  }

  int get cannotHideCount {
    return results.where((item) => item.action == 'cannot_hide').length;
  }

  int get failedCount {
    return results
        .where(
          (item) =>
              item.action == 'hide_failed' ||
              item.action == 'permission_denied',
        )
        .length;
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
                    'Moderation',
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
                    'AI-powered comment actions',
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
              onPressed: isLoading ? null : moderateComments,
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

  Widget badge({
    required String text,
    required Color color,
  }) {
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

  Widget filterChip(String value, String label) {
    final isSelected = selectedAction == value;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        selectedColor: lightBlue,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        labelStyle: TextStyle(
          color: isSelected ? darkBlue : textMuted,
          fontWeight: FontWeight.w900,
          fontSize: 13,
        ),
        side: BorderSide(
          color: isSelected ? primaryBlue.withOpacity(0.35) : borderColor,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        onSelected: (_) {
          setState(() {
            selectedAction = value;
          });
        },
      ),
    );
  }

  Widget _filterBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          filterChip('all', 'All'),
          filterChip('hidden', 'Hidden'),
          filterChip('already_hidden', 'Already Hidden'),
          filterChip('cannot_hide', 'Cannot Hide'),
          filterChip('permission_denied', 'Permission Denied'),
          filterChip('hide_failed', 'Failed'),
          filterChip('no_action', 'No Action'),
        ],
      ),
    );
  }

  Widget _summaryCard() {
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
                child: const Icon(
                  Icons.security_outlined,
                  color: primaryBlue,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Moderation Summary',
                      style: TextStyle(
                        color: textDark,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Latest AI action results',
                      style: TextStyle(
                        color: textMuted,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = (constraints.maxWidth - 12) / 2;

              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: itemWidth,
                    child: _miniStat(
                      title: 'Total Results',
                      value: results.length.toString(),
                      icon: Icons.list_alt_outlined,
                      color: primaryBlue,
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _miniStat(
                      title: 'Hidden',
                      value: hiddenCount.toString(),
                      icon: Icons.visibility_off_outlined,
                      color: successGreen,
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _miniStat(
                      title: 'Already Hidden',
                      value: alreadyHiddenCount.toString(),
                      icon: Icons.check_circle_outline,
                      color: primaryBlue,
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _miniStat(
                      title: 'Cannot / Failed',
                      value: (cannotHideCount + failedCount).toString(),
                      icon: Icons.block_outlined,
                      color: dangerRed,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _miniStat({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 112),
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
          const SizedBox(height: 14),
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

  Widget _moderateButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton.icon(
        onPressed: isLoading ? null : moderateComments,
        icon: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.security_outlined),
        label: Text(
          isLoading ? 'Moderating...' : 'Moderate Now',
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

  Widget resultCard(CommentModel item) {
    final action = item.action ?? 'no_action';

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: primaryBlue.withOpacity(0.045),
              blurRadius: 18,
              offset: const Offset(0, 9),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 46,
                    width: 46,
                    decoration: BoxDecoration(
                      color: actionColor(action).withOpacity(0.10),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      action == 'hidden'
                          ? Icons.visibility_off_outlined
                          : action == 'already_hidden'
                              ? Icons.check_circle_outline
                              : action == 'cannot_hide' ||
                                      action == 'permission_denied' ||
                                      action == 'hide_failed'
                                  ? Icons.block_outlined
                                  : Icons.security_outlined,
                      color: actionColor(action),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.postTitle.isEmpty
                              ? 'Facebook Post'
                              : item.postTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: primaryBlue,
                            fontSize: 14,
                            height: 1.25,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          item.from.isEmpty ? 'From: Unknown' : 'From: ${item.from}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: textMuted,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderColor),
                ),
                child: Text(
                  item.message.isEmpty ? 'No comment text' : item.message,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: textDark,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 13),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  badge(
                    text: item.sentiment.toUpperCase(),
                    color: sentimentColor(item.sentiment),
                  ),
                  badge(
                    text: '${item.riskLevel.toUpperCase()} RISK',
                    color: riskColor(item.riskLevel),
                  ),
                  badge(
                    text: 'Confidence ${(item.confidence * 100).round()}%',
                    color: primaryBlue,
                  ),
                  badge(
                    text: actionLabel(action),
                    color: actionColor(action),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              Row(
                children: [
                  Expanded(
                    child: _smallInfo(
                      icon: Icons.visibility_off_outlined,
                      label: 'Can hide',
                      value: item.canHide == true ? 'Yes' : 'No',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _smallInfo(
                      icon: Icons.check_circle_outline,
                      label: 'Hidden',
                      value: item.isHidden == true ? 'Yes' : 'No',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _smallInfo({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xffF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xffE2E8F0)),
      ),
      child: Row(
        children: [
          Icon(icon, color: neutralSlate, size: 17),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              '$label: $value',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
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

  Widget _emptyCard(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Container(
            height: 54,
            width: 54,
            decoration: BoxDecoration(
              color: lightBlue,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.security_outlined,
              color: primaryBlue,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: textMuted,
              fontWeight: FontWeight.w800,
              height: 1.35,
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
            'Moderating comments...',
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
    final visibleResults = filteredResults;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Column(
        children: [
          _header(),
          Expanded(
            child: RefreshIndicator(
              color: primaryBlue,
              onRefresh: moderateComments,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                children: [
                  _moderateButton(),
                  const SizedBox(height: 16),
                  if (results.isNotEmpty) ...[
                    _summaryCard(),
                    const SizedBox(height: 16),
                  ],
                  _filterBar(),
                  const SizedBox(height: 18),
                  if (isLoading)
                    _loadingBox()
                  else if (errorMessage != null)
                    _errorBox()
                  else if (results.isEmpty)
                    _emptyCard(
                      'No moderation results yet. Tap “Moderate Now” to start.',
                    )
                  else if (visibleResults.isEmpty)
                    _emptyCard('No results found for this filter.')
                  else
                    ...visibleResults.map(resultCard),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}