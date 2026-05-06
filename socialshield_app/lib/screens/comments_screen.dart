import 'package:flutter/material.dart';

import '../models/comment_model.dart';
import '../services/api_service.dart';
import 'comment_detail_screen.dart';

class CommentsScreen extends StatefulWidget {
  const CommentsScreen({super.key});

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  final ApiService apiService = ApiService();
  final TextEditingController searchController = TextEditingController();

  List<CommentModel> comments = [];
  bool isLoading = false;
  String? errorMessage;
  String selectedFilter = 'all';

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

  @override
  void initState() {
    super.initState();
    fetchComments();
  }

  Future<void> fetchComments() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await apiService.fetchComments();

      if (!mounted) return;

      setState(() {
        comments = result;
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

  Future<void> openCommentDetail(CommentModel comment) async {
    final shouldRefresh = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CommentDetailScreen(comment: comment),
      ),
    );

    if (shouldRefresh == true) {
      fetchComments();
    }
  }

  List<CommentModel> get filteredComments {
    final searchText = searchController.text.toLowerCase();

    return comments.where((comment) {
      final matchesSearch =
          comment.message.toLowerCase().contains(searchText) ||
          comment.from.toLowerCase().contains(searchText) ||
          comment.postTitle.toLowerCase().contains(searchText);

      final matchesFilter =
          selectedFilter == 'all' || comment.sentiment == selectedFilter;

      return matchesSearch && matchesFilter;
    }).toList();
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
                    'Comments',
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
                    'Facebook Page comments review',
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
              onPressed: isLoading ? null : fetchComments,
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
    final isSelected = selectedFilter == value;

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
            selectedFilter = value;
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
          hintText: 'Search by comment, user, or post...',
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

  Widget _filterBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          filterChip('all', 'All'),
          filterChip('positive', 'Positive'),
          filterChip('negative', 'Negative'),
          filterChip('neutral', 'Neutral'),
        ],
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
      child: Row(
        children: [
          Container(
            height: 38,
            width: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.comment_outlined,
              color: primaryBlue,
              size: 20,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              '$visibleCount of ${comments.length} comments visible',
              style: const TextStyle(
                color: darkBlue,
                fontSize: 13,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const Icon(
            Icons.touch_app_outlined,
            color: primaryBlue,
            size: 20,
          ),
        ],
      ),
    );
  }

  Widget commentCard(CommentModel comment) {
    final canHide = comment.sentiment == 'negative' &&
        comment.canHide == true &&
        comment.isHidden != true;

    final sentiment = comment.sentiment.toUpperCase();
    final risk = '${comment.riskLevel.toUpperCase()} RISK';

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        onTap: () => openCommentDetail(comment),
        borderRadius: BorderRadius.circular(24),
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
                        color: sentimentColor(comment.sentiment)
                            .withOpacity(0.10),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        comment.sentiment == 'negative'
                            ? Icons.warning_amber_outlined
                            : comment.sentiment == 'positive'
                                ? Icons.thumb_up_alt_outlined
                                : Icons.remove_circle_outline,
                        color: sentimentColor(comment.sentiment),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            comment.postTitle.isEmpty
                                ? 'Facebook Post'
                                : comment.postTitle,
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
                            comment.from.isEmpty
                                ? 'From: Unknown'
                                : 'From: ${comment.from}',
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
                    const SizedBox(width: 8),
                    Container(
                      height: 32,
                      width: 32,
                      decoration: BoxDecoration(
                        color: backgroundColor,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(
                        Icons.chevron_right_rounded,
                        color: textMuted,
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
                    comment.message.isEmpty
                        ? 'No comment text'
                        : comment.message,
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
                      text: sentiment,
                      color: sentimentColor(comment.sentiment),
                    ),
                    badge(
                      text: risk,
                      color: riskColor(comment.riskLevel),
                    ),
                    badge(
                      text: 'Confidence ${(comment.confidence * 100).round()}%',
                      color: primaryBlue,
                    ),
                    if (comment.isHidden == true)
                      badge(
                        text: 'HIDDEN',
                        color: primaryBlue,
                      ),
                    if (canHide)
                      badge(
                        text: 'HIDE AVAILABLE',
                        color: dangerRed,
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
                        value: comment.canHide == true ? 'Yes' : 'No',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _smallInfo(
                        icon: Icons.check_circle_outline,
                        label: 'Hidden',
                        value: comment.isHidden == true ? 'Yes' : 'No',
                      ),
                    ),
                  ],
                ),
              ],
            ),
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

  Widget errorCard() {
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

  Widget emptyCard(String text) {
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
              Icons.inbox_outlined,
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
            'Loading comments...',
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
    final visibleComments = filteredComments;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Column(
        children: [
          _header(),
          Expanded(
            child: RefreshIndicator(
              color: primaryBlue,
              onRefresh: fetchComments,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                children: [
                  _summaryStrip(visibleComments.length),
                  const SizedBox(height: 14),
                  _searchBox(),
                  const SizedBox(height: 14),
                  _filterBar(),
                  const SizedBox(height: 18),
                  if (isLoading)
                    _loadingBox()
                  else if (errorMessage != null)
                    errorCard()
                  else if (comments.isEmpty)
                    emptyCard('No comments found yet.')
                  else if (visibleComments.isEmpty)
                    emptyCard('No comments found for this search or filter.')
                  else
                    ...visibleComments.map(commentCard),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}