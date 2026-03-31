import 'package:cloud_firestore/cloud_firestore.dart';

enum ChallengeType { countBased, destinationSpecific }

class Challenge {
  final String id;
  final String name;
  final String description;
  final ChallengeType type;
  final int? requiredCount;
  final int? windowDays;
  final String? destinationId;
  final DateTime startDate;
  final DateTime endDate;

  Challenge({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    this.requiredCount,
    this.windowDays,
    this.destinationId,
    required this.startDate,
    required this.endDate,
  });

  factory Challenge.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Challenge(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      type: data['type'] == 'destinationSpecific'
          ? ChallengeType.destinationSpecific
          : ChallengeType.countBased,
      requiredCount: data['requiredCount'] as int?,
      windowDays: data['windowDays'] as int?,
      destinationId: data['destinationId'] as String?,
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: (data['endDate'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'type': type == ChallengeType.destinationSpecific
          ? 'destinationSpecific'
          : 'countBased',
      'requiredCount': requiredCount,
      'windowDays': windowDays,
      'destinationId': destinationId,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
    };
  }

  Challenge copyWith({
    String? id,
    String? name,
    String? description,
    ChallengeType? type,
    int? requiredCount,
    int? windowDays,
    String? destinationId,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return Challenge(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      requiredCount: requiredCount ?? this.requiredCount,
      windowDays: windowDays ?? this.windowDays,
      destinationId: destinationId ?? this.destinationId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }
}
