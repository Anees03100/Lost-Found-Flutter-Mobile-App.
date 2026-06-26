class ItemModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String status;
  final String location;
  final String imageUrl;
  final String postedByUserId;
  final String contactInfo;
  final DateTime timestamp;
  final bool isResolved;

  ItemModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.status,
    required this.imageUrl,
    required this.postedByUserId,
    required this.contactInfo,
    required this.timestamp,
    this.isResolved = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'status': status,
      'imageUrl': imageUrl,
      'contactInfo': contactInfo,
      'timestamp': timestamp,
      'isResolved': isResolved,
      'location': location,
      'postedByUserId': postedByUserId,
    };
  }

  factory ItemModel.fromMap(Map<String, dynamic> map, String docId) {
    return ItemModel(
      id: docId,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? 'Other',
      status: map['status'] ?? 'lost',
      imageUrl: map['imageUrl'] ?? '',
      contactInfo: map['contactInfo'] ?? '',
      postedByUserId: map['postedByUserId'] ?? '',
      location: map['location'] ?? '',
      timestamp: map['timestamp'] != null
          ? map['timestamp'].toDate()
          : DateTime.now(),
      isResolved: map['isResolved'] ?? false,
    );
  }
}
