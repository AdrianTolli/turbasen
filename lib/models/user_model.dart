import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String displayName;
  final String email;
  final String? photoUrl;
  final DateTime createdAt;
  final List<String> friendIds;
  final DateTime? consentedAt;
  final bool hideOnLeaderboards;
  final bool hideFromSearch;

  AppUser({
    required this.uid,
    required this.displayName,
    required this.email,
    this.photoUrl,
    required this.createdAt,
    this.friendIds = const [],
    this.consentedAt,
    this.hideOnLeaderboards = false,
    this.hideFromSearch = false,
  });

  bool get hasConsented => consentedAt != null;

  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppUser(
      uid: doc.id,
      displayName: data['displayName'] ?? '',
      email: data['email'] ?? '',
      photoUrl: data['photoUrl'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      friendIds: List<String>.from(data['friendIds'] ?? []),
      consentedAt: (data['consentedAt'] as Timestamp?)?.toDate(),
      hideOnLeaderboards: data['hideOnLeaderboards'] ?? false,
      hideFromSearch: data['hideFromSearch'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'displayName': displayName,
      'email': email,
      'photoUrl': photoUrl,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
