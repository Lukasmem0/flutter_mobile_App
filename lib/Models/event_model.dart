class EventModel {
  final int id;
  final String title;
  final String description;

  EventModel({required this.id, required this.title, required this.description});

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'],
      // Lấy trực tiếp từ json vì dữ liệu của bạn không có bọc 'attributes'
      title: json['Title'] ?? "Không có tiêu đề",
      description: json['Description'] ?? "Không có mô tả",
    );
  }
}