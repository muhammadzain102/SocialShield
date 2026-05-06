class CommentModel {
  final String commentId;
  final String postId;
  final String postTitle;
  final String postMessage;
  final String message;
  final String from;
  final String createdTime;
  final String sentiment;
  final double confidence;
  final String riskLevel;
  final bool? canHide;
  final bool? isHidden;
  final String? action;

  CommentModel({
    required this.commentId,
    required this.postId,
    required this.postTitle,
    required this.postMessage,
    required this.message,
    required this.from,
    required this.createdTime,
    required this.sentiment,
    required this.confidence,
    required this.riskLevel,
    this.canHide,
    this.isHidden,
    this.action,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      commentId: json["comment_id"]?.toString() ?? "",
      postId: json["post_id"]?.toString() ?? "",
      postTitle: json["post_title"]?.toString() ?? "No post text",
      postMessage: json["post_message"]?.toString() ?? "",
      message: json["message"]?.toString() ?? "",
      from: json["from"]?.toString() ?? "Unknown",
      createdTime: json["created_time"]?.toString() ?? "",
      sentiment: json["sentiment"]?.toString() ?? "neutral",
      confidence: double.tryParse(json["confidence"]?.toString() ?? "0") ?? 0,
      riskLevel: json["risk_level"]?.toString() ?? "low",
      canHide: json["can_hide"],
      isHidden: json["is_hidden"],
      action: json["action"]?.toString(),
    );
  }
}