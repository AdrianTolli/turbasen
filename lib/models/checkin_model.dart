import 'package:cloud_firestore/cloud_firestore.dart';

class CheckIn {
  final String id;
  final String userId;
  final String destinationId;
  final String userName;
  final String? userPhotoUrl;
  final String imageUrl;
  final DateTime timestamp;

  CheckIn({
    required this.id,
    required this.userId,
    required this.destinationId,
    required this.userName,
    this.userPhotoUrl,
    required this.imageUrl,
    required this.timestamp,
  });

  factory CheckIn.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CheckIn(
      id: doc.id,
      userId: data['userId'] ?? '',
      destinationId: data['destinationId'] ?? '',
      userName: data['userName'] ?? '',
      userPhotoUrl: data['userPhotoUrl'],
      imageUrl: data['imageUrl'] ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'destinationId': destinationId,
      'userName': userName,
      'userPhotoUrl': userPhotoUrl,
      'imageUrl': imageUrl,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}
