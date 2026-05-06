class HistoryModel {
  final String id;
  final String commentId;
  final String postId;
  final String postTitle;
  final String commentMessage;
  final String fromName;
  final String sentiment;
  final double confidence;
  final String riskLevel;
  final String action;
  final bool? canHide;
  final bool? isHidden;
  final String source;
  final String moderatedAt;

  HistoryModel({
    required this.id,
    required this.commentId,
    required this.postId,
    required this.postTitle,
    required this.commentMessage,
    required this.fromName,
    required this.sentiment,
    required this.confidence,
    required this.riskLevel,
    required this.action,
    this.canHide,
    this.isHidden,
    required this.source,
    required this.moderatedAt,
  });

  factory HistoryModel.fromJson(Map<String, dynamic> json) {
    return HistoryModel(
      id: json["id"]?.toString() ?? "",
      commentId: json["comment_id"]?.toString() ?? "",
      postId: json["post_id"]?.toString() ?? "",
      postTitle: json["post_title"]?.toString() ?? "No post text",
      commentMessage: json["comment_message"]?.toString() ?? "",
      fromName: json["from_name"]?.toString() ?? "Unknown",
      sentiment: json["sentiment"]?.toString() ?? "neutral",
      confidence: double.tryParse(json["confidence"]?.toString() ?? "0") ?? 0,
      riskLevel: json["risk_level"]?.toString() ?? "low",
      action: json["action"]?.toString() ?? "no_action",
      canHide: json["can_hide"],
      isHidden: json["is_hidden"],
      source: json["source"]?.toString() ?? "",
      moderatedAt: json["moderated_at"]?.toString() ?? "",
    );
  }
}