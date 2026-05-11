import 'package:flutter/material.dart';

import '../models/history_model.dart';
import '../services/api_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final ApiService apiService = ApiService();
  final TextEditingController searchController = TextEditingController();

  List<HistoryModel> history = [];
  bool isLoading = false;
  String? errorMessage;

  String selectedAction = 'all';
  String selectedRisk = 'all';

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
  static const Color deleteRed = Color(0xffDC2626);

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await apiService.getModerationHistory();

      if (!mounted) return;

      setState(() {
        history = result;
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

  bool get isDeleteFilter {
    return selectedAction == 'deleted' ||
        selectedAction == 'delete_failed' ||
        selectedAction == 'already_deleted' ||
        selectedAction == 'delete_not_allowed';
  }

  List<HistoryModel> get filteredHistory {
    final searchText = searchController.text.toLowerCase();

    return history.where((item) {
      final matchesSearch =
          item.commentMessage.toLowerCase().contains(searchText) ||
          item.fromName.toLowerCase().contains(searchText) ||
          item.postTitle.toLowerCase().contains(searchText) ||
          item.action.toLowerCase().contains(searchText);

      final matchesAction =
          selectedAction == 'all' || item.action == selectedAction;

      final matchesRisk =
          selectedRisk == 'all' || item.riskLevel == selectedRisk;

      return matchesSearch && matchesAction && matchesRisk;
    }).toList();
  }

  int get deletedCount {
    return history.where((item) => item.action == 'deleted').length;
  }

  int get deleteFailedCount {
    return history
        .where((item) =>
            item.action == 'delete_failed' ||
            item.action == 'delete_not_allowed')
        .length;
  }

  int get hiddenCount {
    return history.where((item) => item.action == 'hidden').length;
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

    if (action == 'deleted') return deleteRed;
    if (action == 'delete_failed') return dangerRed;
    if (action == 'already_deleted') return purple;
    if (action == 'delete_not_allowed') return dangerRed;

    return warningAmber;
  }

  IconData actionIcon(String action) {
    if (action == 'hidden') return Icons.visibility_off_outlined;
    if (action == 'already_hidden') return Icons.check_circle_outline;
    if (action == 'cannot_hide') return Icons.block_outlined;
    if (action == 'permission_denied') return Icons.lock_outline;
    if (action == 'already_marked_spam') return Icons.report_gmailerrorred;
    if (action == 'hide_failed') return Icons.error_outline;
    if (action == 'already_processed') return Icons.done_all_outlined;
    if (action == 'no_action') return Icons.hourglass_empty_rounded;

    if (action == 'deleted') return Icons.delete_forever_outlined;
    if (action == 'delete_failed') return Icons.delete_outline;
    if (action == 'already_deleted') return Icons.delete_sweep_outlined;
    if (action == 'delete_not_allowed') return Icons.no_accounts_outlined;

    return Icons.history_outlined;
  }

  String actionLabel(String action) {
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

      case 'deleted':
        return 'Deleted';
      case 'delete_failed':
        return 'Delete Failed';
      case 'already_deleted':
        return 'Already Deleted';
      case 'delete_not_allowed':
        return 'Delete Not Allowed';

      default:
        return action;
    }
  }

  String sourceLabel(String source) {
    if (source == 'manual_delete') return 'Manual Delete';
    if (source == 'manual_hide') return 'Manual Hide';
    if (source == 'auto_moderation') return 'Auto Moderation';
    if (source == 'facebook_login_manual_hide') return 'Facebook Login Hide';
    if (source == 'facebook_login_auto_moderation') {
      return 'Facebook Login Auto Moderation';
    }

    return source.isEmpty ? 'Not available' : source;
  }

  String formatDate(String value) {
    if (value.isEmpty) return 'No date';

    try {
      final date = DateTime.parse(value).toLocal();

      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final year = date.year.toString();

      final hour = date.hour.toString().padLeft(2, '0');
      final minute = date.minute.toString().padLeft(2, '0');

      return '$day-$month-$year $hour:$minute';
    } catch (_) {
      return value;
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
                    'History',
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
                    'Hide, delete, and moderation records',
                    maxLines: 1,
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
              onPressed: isLoading ? null : loadHistory,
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

  Widget actionFilterChip(String value, String label) {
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

  Widget riskFilterChip(String value, String label) {
    final isSelected = selectedRisk == value;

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
            selectedRisk = value;
          });
        },
      ),
    );
  }

  Widget _searchBox() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withOpacity(0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: TextField(
        controller: searchController,
        onChanged: (_) {
          setState(() {});
        },
        decoration: const InputDecoration(
          hintText: 'Search history...',
          hintStyle: TextStyle(
            color: textMuted,
            fontWeight: FontWeight.w600,
          ),
          prefixIcon: Icon(Icons.search_rounded, color: primaryBlue),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Widget _filterSection({
    required String title,
    required List<Widget> chips,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: textDark,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: chips),
          ),
        ],
      ),
    );
  }

  Widget _summaryTile({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(0.16)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryStrip(int visibleCount) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: lightBlue,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primaryBlue.withOpacity(0.12)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.history_outlined,
                  color: primaryBlue,
                  size: 20,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  '$visibleCount of ${history.length} records visible',
                  style: const TextStyle(
                    color: darkBlue,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              _summaryTile(
                label: 'Hidden',
                value: hiddenCount.toString(),
                icon: Icons.visibility_off_outlined,
                color: successGreen,
              ),
              const SizedBox(width: 10),
              _summaryTile(
                label: 'Deleted',
                value: deletedCount.toString(),
                icon: Icons.delete_forever_outlined,
                color: deleteRed,
              ),
              const SizedBox(width: 10),
              _summaryTile(
                label: 'Delete Failed',
                value: deleteFailedCount.toString(),
                icon: Icons.error_outline,
                color: dangerRed,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _deleteSectionHeader() {
    if (!isDeleteFilter) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.red.shade100),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.delete_forever_outlined, color: deleteRed),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Delete history shows comments permanently removed from Facebook, plus failed delete attempts with their action status.',
              style: TextStyle(
                color: deleteRed,
                fontWeight: FontWeight.w800,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget historyCard(HistoryModel item) {
    final isDeleteAction = item.action == 'deleted' ||
        item.action == 'delete_failed' ||
        item.action == 'already_deleted' ||
        item.action == 'delete_not_allowed';

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isDeleteAction
                ? deleteRed.withOpacity(0.22)
                : borderColor,
          ),
          boxShadow: [
            BoxShadow(
              color: (isDeleteAction ? deleteRed : primaryBlue).withOpacity(0.045),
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
              if (isDeleteAction) ...[
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: deleteRed.withOpacity(0.07),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: deleteRed.withOpacity(0.14)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.delete_forever_outlined,
                        color: deleteRed,
                        size: 20,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          actionLabel(item.action),
                          style: const TextStyle(
                            color: deleteRed,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 46,
                    width: 46,
                    decoration: BoxDecoration(
                      color: actionColor(item.action).withOpacity(0.10),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      actionIcon(item.action),
                      color: actionColor(item.action),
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
                          item.fromName.isEmpty
                              ? 'From: Unknown'
                              : 'From: ${item.fromName}',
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
                  item.commentMessage.isEmpty
                      ? 'No comment text'
                      : item.commentMessage,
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
                    text: actionLabel(item.action),
                    color: actionColor(item.action),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              _smallInfo(
                icon: Icons.access_time,
                label: 'Moderated',
                value: formatDate(item.moderatedAt),
              ),
              const SizedBox(height: 10),
              _smallInfo(
                icon: Icons.source_outlined,
                label: 'Source',
                value: sourceLabel(item.source),
              ),
              const SizedBox(height: 10),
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
                      icon: isDeleteAction
                          ? Icons.delete_forever_outlined
                          : Icons.check_circle_outline,
                      label: isDeleteAction ? 'Deleted' : 'Hidden',
                      value: isDeleteAction
                          ? (item.action == 'deleted' ||
                                  item.action == 'already_deleted'
                              ? 'Yes'
                              : 'No')
                          : (item.isHidden == true ? 'Yes' : 'No'),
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
              Icons.history_outlined,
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
            'Loading history...',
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
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visibleHistory = filteredHistory;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Column(
        children: [
          _header(),
          Expanded(
            child: RefreshIndicator(
              color: primaryBlue,
              onRefresh: loadHistory,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                children: [
                  _summaryStrip(visibleHistory.length),
                  const SizedBox(height: 14),
                  _searchBox(),
                  const SizedBox(height: 14),
                  _filterSection(
                    title: 'Action Filter',
                    chips: [
                      actionFilterChip('all', 'All'),
                      actionFilterChip('hidden', 'Hidden'),
                      actionFilterChip('deleted', 'Deleted'),
                      actionFilterChip('delete_failed', 'Delete Failed'),
                      actionFilterChip('already_deleted', 'Already Deleted'),
                      actionFilterChip('cannot_hide', 'Cannot Hide'),
                      actionFilterChip('permission_denied', 'Permission Denied'),
                      actionFilterChip('hide_failed', 'Hide Failed'),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _filterSection(
                    title: 'Risk Filter',
                    chips: [
                      riskFilterChip('all', 'All'),
                      riskFilterChip('high', 'High'),
                      riskFilterChip('medium', 'Medium'),
                      riskFilterChip('low', 'Low'),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _deleteSectionHeader(),
                  if (isLoading)
                    _loadingBox()
                  else if (errorMessage != null)
                    _errorBox()
                  else if (history.isEmpty)
                    _emptyCard('No moderation history found yet.')
                  else if (visibleHistory.isEmpty)
                    _emptyCard('No history found for this filter.')
                  else
                    ...visibleHistory.map(historyCard),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}