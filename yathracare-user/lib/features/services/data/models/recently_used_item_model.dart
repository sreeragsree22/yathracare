class RecentlyUsedItemModel {
  final String id;
  final String title;
  final String rating;
  final String reviews;
  final String location;
  final String imagePath;
  final String serviceType;
  final DateTime visitedAt;
  final String? phoneNumber;
  final String? whatsappNumber;

  const RecentlyUsedItemModel({
    required this.id,
    required this.title,
    required this.rating,
    required this.reviews,
    required this.location,
    required this.imagePath,
    required this.serviceType,
    required this.visitedAt,
    this.phoneNumber,
    this.whatsappNumber,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'rating': rating,
      'reviews': reviews,
      'location': location,
      'imagePath': imagePath,
      'serviceType': serviceType,
      'visitedAt': visitedAt.toIso8601String(),
      'phoneNumber': phoneNumber,
      'whatsappNumber': whatsappNumber,
    };
  }

  factory RecentlyUsedItemModel.fromMap(Map<String, dynamic> map) {
    return RecentlyUsedItemModel(
      id: map['id'] as String,
      title: map['title'] as String,
      rating: map['rating'] as String? ?? '4.8',
      reviews: map['reviews'] as String? ?? '126 reviews',
      location: map['location'] as String? ?? 'Vengode, Kerala',
      imagePath: map['imagePath'] as String,
      serviceType: map['serviceType'] as String? ?? 'general',
      visitedAt: map['visitedAt'] != null
          ? DateTime.parse(map['visitedAt'] as String)
          : DateTime.now(),
      phoneNumber: map['phoneNumber'] as String?,
      whatsappNumber: map['whatsappNumber'] as String?,
    );
  }
}
