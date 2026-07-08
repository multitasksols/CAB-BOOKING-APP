class NotificationModel {
  final int id;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final String date;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.date,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] ?? 0,

      title: json['title'] ?? "",

      message: json['message'] ?? "",

      type: json['type'] ?? "",

      isRead: json['is_read'] ?? false,

      date: json['created_at'] ?? "",
    );
  }
}
