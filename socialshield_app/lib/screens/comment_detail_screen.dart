import 'package:flutter/material.dart';

import '../models/comment_model.dart';
import '../services/api_service.dart';

class CommentDetailScreen extends StatefulWidget {
  final CommentModel comment;

  const CommentDetailScreen({
    super.key,
    required this.comment,
  });

  @override
  State<CommentDetailScreen> createState() => _CommentDetailScreenState();
}

class _CommentDetailScreenState extends State<CommentDetailScreen> {
  final ApiService apiService = ApiService();

  bool isLoading = false;
  String? errorMessage;
  String? successMessage;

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
  static const Color deleteRed = Color(0xffDC2626);

  bool get canManuallyHide {
    return widget.comment.sentiment == 'negative' &&
        widget.comment.canHide == true &&
        widget.comment.isHidden != true;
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

  String formatValue(String value) {
    if (value.trim().isEmpty) return 'Not available';
    return value;
  }

  String formatBool(bool? value) {
    if (value == true) return 'Yes';
    if (value == false) return 'No';
    return 'Unknown';
  }

  String formatDate(String value) {
    if (value.isEmpty) return 'Not available';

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

  Future<void> hideComment() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
      successMessage = null;
    });

    try {
      final result = await apiService.hideComment(widget.comment.commentId);

      if (!mounted) return;

      final action = result['action']?.toString() ?? 'hide_requested';

      setState(() {
        successMessage = 'Hide request completed: $action';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(successMessage!),
          backgroundColor: primaryBlue,
        ),
      );

      await Future.delayed(const Duration(milliseconds: 700));

      if (mounted) {
        Navigator.pop(context, true);
      }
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

  Future<void> confirmDeleteComment() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      barrierDismissible: !isLoading,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Delete Comment?',
            style: TextStyle(
              color: textDark,
              fontWeight: FontWeight.w900,
            ),
          ),
          content: const Text(
            'This will permanently delete the comment from the selected Facebook Page. This action will also be saved in moderation history.',
            style: TextStyle(
              color: textMuted,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(
                'Cancel',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context, true),
              icon: const Icon(Icons.delete_forever_outlined, size: 18),
              label: const Text(
                'Delete',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: deleteRed,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      await deleteComment();
    }
  }

  Future<void> deleteComment() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
      successMessage = null;
    });

    try {
      final result = await apiService.deleteComment(widget.comment);

      if (!mounted) return;

      final action = result['action']?.toString() ?? 'delete_requested';

      setState(() {
        successMessage = 'Delete request completed: $action';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(successMessage!),
          backgroundColor: deleteRed,
        ),
      );

      await Future.delayed(const Duration(milliseconds: 700));

      if (mounted) {
        Navigator.pop(context, true);
      }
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

  Widget _header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(8, 18, 18, 24),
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
              onPressed: isLoading ? null : () => Navigator.pop(context),
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 4),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Comment Details',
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
                    'Review, hide, or delete comment',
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
            Container(
              height: 46,
              width: 46,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.comment_bank_outlined,
                color: Colors.white,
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
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withOpacity(0.24)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget sectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(17),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: lightBlue,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: primaryBlue, size: 21),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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

  Widget detailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xffF8FAFC),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xffE2E8F0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 34,
            width: 34,
            decoration: BoxDecoration(
              color: lightBlue,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: primaryBlue,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: textDark,
                    fontSize: 14,
                    height: 1.35,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget messageBox(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        message.isEmpty ? 'No comment text' : message,
        style: const TextStyle(
          color: textDark,
          fontSize: 16,
          height: 1.45,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget alertBox({
    required String text,
    required bool isError,
  }) {
    final bgColor = isError ? Colors.red.shade50 : Colors.green.shade50;
    final boxBorderColor = isError ? Colors.red.shade100 : Colors.green.shade100;
    final textColor = isError ? dangerRed : successGreen;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: boxBorderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.check_circle_outline,
            color: textColor,
            size: 20,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _manualHideButton() {
    return SizedBox(
      height: 54,
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: isLoading ? null : hideComment,
        style: ElevatedButton.styleFrom(
          backgroundColor: dangerRed,
          foregroundColor: Colors.white,
          disabledBackgroundColor: dangerRed.withOpacity(0.45),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        icon: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.visibility_off_outlined),
        label: Text(
          isLoading ? 'Hiding Comment...' : 'Hide Comment',
          style: const TextStyle(
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }

  Widget _deleteButton() {
    return SizedBox(
      height: 54,
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: isLoading ? null : confirmDeleteComment,
        style: ElevatedButton.styleFrom(
          backgroundColor: deleteRed,
          foregroundColor: Colors.white,
          disabledBackgroundColor: deleteRed.withOpacity(0.45),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        icon: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.delete_forever_outlined),
        label: Text(
          isLoading ? 'Deleting Comment...' : 'Delete Comment',
          style: const TextStyle(
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }

  Widget _infoBox() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: lightBlue,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: primaryBlue.withOpacity(0.10)),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.info_outline,
            color: primaryBlue,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Hide is available only for negative comments Facebook allows this app to hide. Delete is available for connected pages where the account has moderation access.',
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

  Widget _dangerZone() {
    return sectionCard(
      title: 'Danger Zone',
      icon: Icons.delete_forever_outlined,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.red.shade100),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.warning_amber_rounded, color: deleteRed),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Deleting a comment is permanent on Facebook. A delete record will be saved in the History page.',
                  style: TextStyle(
                    color: deleteRed,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _deleteButton(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final comment = widget.comment;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Column(
        children: [
          _header(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
              children: [
                if (errorMessage != null)
                  alertBox(text: errorMessage!, isError: true),
                if (successMessage != null)
                  alertBox(text: successMessage!, isError: false),
                sectionCard(
                  title: 'Comment',
                  icon: Icons.chat_bubble_outline,
                  children: [
                    Text(
                      formatValue(comment.postTitle),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: primaryBlue,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 12),
                    messageBox(comment.message),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        badge(
                          text: comment.sentiment.toUpperCase(),
                          color: sentimentColor(comment.sentiment),
                        ),
                        badge(
                          text: '${comment.riskLevel.toUpperCase()} RISK',
                          color: riskColor(comment.riskLevel),
                        ),
                        badge(
                          text:
                              'Confidence ${(comment.confidence * 100).round()}%',
                          color: primaryBlue,
                        ),
                      ],
                    ),
                  ],
                ),
                sectionCard(
                  title: 'User & Time',
                  icon: Icons.person_outline,
                  children: [
                    detailRow(
                      icon: Icons.person_outline,
                      label: 'Comment From',
                      value: formatValue(comment.from),
                    ),
                    detailRow(
                      icon: Icons.access_time,
                      label: 'Created Time',
                      value: formatDate(comment.createdTime),
                    ),
                  ],
                ),
                sectionCard(
                  title: 'Moderation Status',
                  icon: Icons.rule_folder_outlined,
                  children: [
                    detailRow(
                      icon: Icons.visibility_off_outlined,
                      label: 'Can Hide',
                      value: formatBool(comment.canHide),
                    ),
                    detailRow(
                      icon: Icons.check_circle_outline,
                      label: 'Already Hidden',
                      value: formatBool(comment.isHidden),
                    ),
                    detailRow(
                      icon: Icons.rule_folder_outlined,
                      label: 'Action',
                      value: comment.action ?? 'Not moderated yet',
                    ),
                  ],
                ),
                sectionCard(
                  title: 'Technical Details',
                  icon: Icons.code_outlined,
                  children: [
                    detailRow(
                      icon: Icons.tag_outlined,
                      label: 'Comment ID',
                      value: formatValue(comment.commentId),
                    ),
                    detailRow(
                      icon: Icons.article_outlined,
                      label: 'Post ID',
                      value: formatValue(comment.postId),
                    ),
                  ],
                ),
                sectionCard(
                  title: 'Moderation Actions',
                  icon: Icons.admin_panel_settings_outlined,
                  children: [
                    if (canManuallyHide) _manualHideButton() else _infoBox(),
                  ],
                ),
                _dangerZone(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}