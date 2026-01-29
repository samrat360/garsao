class MaintenanceRequest {
  final int? id;
  final String title;
  final String description;
  final String priority;
  final String status;
  final String createdAt;
  final List<String>? photos;

  MaintenanceRequest({
    this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.status,
    required this.createdAt,
    this.photos,
  });

  factory MaintenanceRequest.fromJson(Map<String, dynamic> json) {
    return MaintenanceRequest(
      id: json['id'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      priority: json['priority'] ?? 'LOW',
      status: json['status'] ?? 'OPEN',
      createdAt: json['created_at'] ?? '',
      photos: (json['photos'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'priority': priority,
      'photos': photos,
    };
  }
}
