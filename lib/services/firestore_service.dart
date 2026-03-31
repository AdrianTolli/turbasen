import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/challenge_model.dart';
import '../models/destination_model.dart';
import '../models/checkin_model.dart';
import '../models/note_model.dart';
import '../models/friend_request_model.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Users
  Future<void> upsertUser({
    required String uid,
    required String displayName,
    required String email,
    String? photoUrl,
  }) async {
    final docRef = _db.collection(kUsersCollection).doc(uid);
    final doc = await docRef.get();

    if (!doc.exists) {
      await docRef.set({
        'displayName': displayName,
        'displayNameLower': displayName.toLowerCase(),
        'email': email,
        'photoUrl': photoUrl,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else {
      await docRef.update({
        'displayName': displayName,
        'displayNameLower': displayName.toLowerCase(),
        'photoUrl': photoUrl,
      });
    }
  }

  Future<void> deleteAllUserData(String uid) async {
    // Delete check-ins
    final checkins = await _db
        .collection(kCheckinsCollection)
        .where('userId', isEqualTo: uid)
        .get();
    for (final doc in checkins.docs) {
      await doc.reference.delete();
    }

    // Delete notes
    final notes = await _db
        .collection(kNotesCollection)
        .where('userId', isEqualTo: uid)
        .get();
    for (final doc in notes.docs) {
      await doc.reference.delete();
    }

    // Delete friend requests (both directions)
    final sentRequests = await _db
        .collection(kFriendRequestsCollection)
        .where('fromUserId', isEqualTo: uid)
        .get();
    for (final doc in sentRequests.docs) {
      await doc.reference.delete();
    }
    final receivedRequests = await _db
        .collection(kFriendRequestsCollection)
        .where('toUserId', isEqualTo: uid)
        .get();
    for (final doc in receivedRequests.docs) {
      await doc.reference.delete();
    }

    // Remove from friends' friendIds
    final userDoc = await _db.collection(kUsersCollection).doc(uid).get();
    if (userDoc.exists) {
      final friendIds =
          List<String>.from(userDoc.data()?['friendIds'] ?? []);
      for (final friendId in friendIds) {
        await _db.collection(kUsersCollection).doc(friendId).update({
          'friendIds': FieldValue.arrayRemove([uid]),
        });
      }
    }

    // Remove from leaderboards
    final leaderboards = await _db.collection(kLeaderboardsCollection).get();
    for (final doc in leaderboards.docs) {
      final data = doc.data();
      final rankings = (data['rankings'] as List<dynamic>?) ?? [];
      final filtered = rankings
          .where((r) => (r as Map<String, dynamic>)['userId'] != uid)
          .toList();
      if (filtered.length != rankings.length) {
        await doc.reference.update({'rankings': filtered});
      }
    }

    // Delete user document
    await _db.collection(kUsersCollection).doc(uid).delete();
  }

  Future<void> updateUserPrivacy(String uid, Map<String, bool> fields) async {
    await _db.collection(kUsersCollection).doc(uid).update(fields);
  }

  Future<void> updateHideOnLeaderboards(String uid, bool hidden) async {
    await _db.collection(kUsersCollection).doc(uid).update({
      'hideOnLeaderboards': hidden,
    });

    // Update all leaderboard entries for this user
    final leaderboards = await _db.collection(kLeaderboardsCollection).get();
    for (final doc in leaderboards.docs) {
      final data = doc.data();
      final rankings = ((data['rankings'] as List<dynamic>?) ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      var changed = false;
      for (final r in rankings) {
        if (r['userId'] == uid) {
          r['hidden'] = hidden;
          changed = true;
        }
      }
      if (changed) {
        await doc.reference.update({'rankings': rankings});
      }
    }
  }

  Future<void> recordConsent(String uid) async {
    await _db.collection(kUsersCollection).doc(uid).update({
      'consentedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<AppUser?> userStream(String uid) {
    return _db
        .collection(kUsersCollection)
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? AppUser.fromFirestore(doc) : null);
  }

  // Destinations
  Stream<List<Destination>> destinationsStream() {
    return _db.collection(kDestinationsCollection).snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => Destination.fromFirestore(doc))
              .toList(),
        );
  }

  // Check-ins
  Stream<List<CheckIn>> checkinsForDestination(String destinationId) {
    return _db
        .collection(kCheckinsCollection)
        .where('destinationId', isEqualTo: destinationId)
        .orderBy('timestamp', descending: true)
        .limit(500)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => CheckIn.fromFirestore(doc)).toList());
  }

  Stream<List<CheckIn>> userCheckins(String userId) {
    return _db
        .collection(kCheckinsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .limit(500)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => CheckIn.fromFirestore(doc)).toList());
  }

  Future<bool> hasCheckedInToday(String userId, String destinationId) async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);

    final query = await _db
        .collection(kCheckinsCollection)
        .where('userId', isEqualTo: userId)
        .where('destinationId', isEqualTo: destinationId)
        .where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .limit(1)
        .get();

    return query.docs.isNotEmpty;
  }

  Future<void> createCheckin(CheckIn checkin) async {
    await _db.collection(kCheckinsCollection).add(checkin.toMap());
  }

  Future<String?> getLatestCheckinImage(String userId, String destinationId) async {
    final query = await _db
        .collection(kCheckinsCollection)
        .where('userId', isEqualTo: userId)
        .where('destinationId', isEqualTo: destinationId)
        .orderBy('timestamp', descending: true)
        .limit(1)
        .get();
    if (query.docs.isEmpty) return null;
    final imageUrl = query.docs.first['imageUrl'] as String?;
    return (imageUrl != null && imageUrl.isNotEmpty) ? imageUrl : null;
  }

  Future<void> updateCheckinImageUrls(
      String userId, String destinationId, String newImageUrl) async {
    final query = await _db
        .collection(kCheckinsCollection)
        .where('userId', isEqualTo: userId)
        .where('destinationId', isEqualTo: destinationId)
        .get();
    final batch = _db.batch();
    for (final doc in query.docs) {
      batch.update(doc.reference, {'imageUrl': newImageUrl});
    }
    await batch.commit();
  }

  // Notes
  Stream<List<Note>> notesForDestination(String destinationId) {
    final oneWeekAgo = DateTime.now().subtract(const Duration(days: 7));
    return _db
        .collection(kNotesCollection)
        .where('destinationId', isEqualTo: destinationId)
        .where('timestamp',
            isGreaterThanOrEqualTo: Timestamp.fromDate(oneWeekAgo))
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Note.fromFirestore(doc)).toList());
  }

  Future<void> createOrReplaceNote(Note note) async {
    // Delete existing note by this user at this destination
    final existing = await _db
        .collection(kNotesCollection)
        .where('userId', isEqualTo: note.userId)
        .where('destinationId', isEqualTo: note.destinationId)
        .get();
    for (final doc in existing.docs) {
      await doc.reference.delete();
    }
    await _db.collection(kNotesCollection).add(note.toMap());
  }

  Future<void> upvoteNote(String noteId, String userId) async {
    final docRef = _db.collection(kNotesCollection).doc(noteId);
    await _db.runTransaction((transaction) async {
      final doc = await transaction.get(docRef);
      if (!doc.exists) return;
      final data = doc.data()!;
      final upvotedBy = List<String>.from(data['upvotedBy'] ?? []);
      final downvotedBy = List<String>.from(data['downvotedBy'] ?? []);

      if (upvotedBy.contains(userId)) return; // already upvoted

      upvotedBy.add(userId);
      downvotedBy.remove(userId);

      transaction.update(docRef, {
        'upvotedBy': upvotedBy,
        'downvotedBy': downvotedBy,
        'upvotes': upvotedBy.length,
        'downvotes': downvotedBy.length,
      });
    });
  }

  Future<void> downvoteNote(String noteId, String userId) async {
    final docRef = _db.collection(kNotesCollection).doc(noteId);
    await _db.runTransaction((transaction) async {
      final doc = await transaction.get(docRef);
      if (!doc.exists) return;
      final data = doc.data()!;
      final upvotedBy = List<String>.from(data['upvotedBy'] ?? []);
      final downvotedBy = List<String>.from(data['downvotedBy'] ?? []);

      if (downvotedBy.contains(userId)) return; // already downvoted

      downvotedBy.add(userId);
      upvotedBy.remove(userId);

      if (downvotedBy.length >= 5) {
        transaction.delete(docRef);
      } else {
        transaction.update(docRef, {
          'upvotedBy': upvotedBy,
          'downvotedBy': downvotedBy,
          'upvotes': upvotedBy.length,
          'downvotes': downvotedBy.length,
        });
      }
    });
  }

  // Challenges
  Stream<List<Challenge>> challengesStream() {
    return _db
        .collection(kChallengesCollection)
        .orderBy('startDate', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Challenge.fromFirestore(doc)).toList());
  }

  Future<void> createChallenge(Challenge challenge) async {
    await _db.collection(kChallengesCollection).add(challenge.toMap());
  }

  Future<void> updateChallenge(Challenge challenge) async {
    await _db
        .collection(kChallengesCollection)
        .doc(challenge.id)
        .update(challenge.toMap());
  }

  Future<void> deleteChallenge(String challengeId) async {
    await _db.collection(kChallengesCollection).doc(challengeId).delete();
  }

  // Leaderboards
  Future<List<Map<String, dynamic>>> getLeaderboard(String destinationId) async {
    final doc = await _db.collection(kLeaderboardsCollection).doc(destinationId).get();
    if (!doc.exists) return [];
    final data = doc.data()!;
    final rankings = (data['rankings'] as List<dynamic>?) ?? [];
    return rankings.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> incrementLeaderboard({
    required String destinationId,
    required String userId,
    required String userName,
    String? userPhotoUrl,
    bool hidden = false,
  }) async {
    final docRef = _db.collection(kLeaderboardsCollection).doc(destinationId);

    await _db.runTransaction((transaction) async {
      final doc = await transaction.get(docRef);
      List<Map<String, dynamic>> rankings = [];

      if (doc.exists) {
        rankings = ((doc.data()!['rankings'] as List<dynamic>?) ?? [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      }

      final existingIndex = rankings.indexWhere((r) => r['userId'] == userId);
      if (existingIndex >= 0) {
        rankings[existingIndex]['visitCount'] =
            (rankings[existingIndex]['visitCount'] as int) + 1;
        rankings[existingIndex]['userName'] = userName;
        rankings[existingIndex]['userPhotoUrl'] = userPhotoUrl;
        rankings[existingIndex]['hidden'] = hidden;
      } else {
        rankings.add({
          'userId': userId,
          'userName': userName,
          'userPhotoUrl': userPhotoUrl,
          'visitCount': 1,
          'hidden': hidden,
        });
      }

      rankings.sort(
          (a, b) => (b['visitCount'] as int).compareTo(a['visitCount'] as int));

      transaction.set(docRef, {
        'rankings': rankings,
        'lastUpdated': FieldValue.serverTimestamp(),
      });
    });
  }

  // Destination CRUD (admin)
  Future<void> createDestination(Destination destination) async {
    await _db.collection(kDestinationsCollection).add(destination.toMap());
  }

  Future<void> updateDestination(Destination destination) async {
    await _db.collection(kDestinationsCollection).doc(destination.id).update(destination.toMap());
  }

  Future<void> deleteDestination(String destinationId) async {
    await _db.collection(kDestinationsCollection).doc(destinationId).delete();
  }

  /// Returns the set of destination IDs the user has checked into.
  Stream<Set<String>> userVisitedDestinationIds(String userId) {
    return _db
        .collection(kCheckinsCollection)
        .where('userId', isEqualTo: userId)
        .limit(1000)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => doc['destinationId'] as String)
            .toSet());
  }

  // Friends
  Future<List<AppUser>> getUsersByIds(List<String> userIds) async {
    if (userIds.isEmpty) return [];
    final results = <AppUser>[];
    for (var i = 0; i < userIds.length; i += 30) {
      final batch = userIds.sublist(i, (i + 30).clamp(0, userIds.length));
      final snapshot = await _db
          .collection(kUsersCollection)
          .where(FieldPath.documentId, whereIn: batch)
          .get();
      results.addAll(snapshot.docs.map((doc) => AppUser.fromFirestore(doc)));
    }
    return results;
  }

  Future<List<AppUser>> searchUsers(String query) async {
    if (query.isEmpty) return [];
    final queryLower = query.toLowerCase();
    final end = queryLower.substring(0, queryLower.length - 1) +
        String.fromCharCode(queryLower.codeUnitAt(queryLower.length - 1) + 1);
    final snapshot = await _db
        .collection(kUsersCollection)
        .where('displayNameLower', isGreaterThanOrEqualTo: queryLower)
        .where('displayNameLower', isLessThan: end)
        .limit(20)
        .get();
    return snapshot.docs.map((doc) => AppUser.fromFirestore(doc)).toList();
  }

  Future<void> sendFriendRequest(String fromUserId, String toUserId) async {
    // Check if request already exists
    final existing = await _db
        .collection(kFriendRequestsCollection)
        .where('fromUserId', isEqualTo: fromUserId)
        .where('toUserId', isEqualTo: toUserId)
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) return;

    // Check reverse direction too
    final reverse = await _db
        .collection(kFriendRequestsCollection)
        .where('fromUserId', isEqualTo: toUserId)
        .where('toUserId', isEqualTo: fromUserId)
        .limit(1)
        .get();
    if (reverse.docs.isNotEmpty) return;

    await _db.collection(kFriendRequestsCollection).add(
      FriendRequest(
        id: '',
        fromUserId: fromUserId,
        toUserId: toUserId,
        status: 'pending',
        createdAt: DateTime.now(),
      ).toMap(),
    );
  }

  Future<void> acceptFriendRequest(String requestId, String fromUserId, String toUserId) async {
    await _db.collection(kFriendRequestsCollection).doc(requestId).update({
      'status': 'accepted',
    });

    // Add each user to the other's friendIds
    await _db.collection(kUsersCollection).doc(fromUserId).update({
      'friendIds': FieldValue.arrayUnion([toUserId]),
    });
    await _db.collection(kUsersCollection).doc(toUserId).update({
      'friendIds': FieldValue.arrayUnion([fromUserId]),
    });
  }

  Future<void> declineFriendRequest(String requestId) async {
    await _db.collection(kFriendRequestsCollection).doc(requestId).update({
      'status': 'declined',
    });
  }

  Stream<List<FriendRequest>> pendingRequestsStream(String userId) {
    return _db
        .collection(kFriendRequestsCollection)
        .where('toUserId', isEqualTo: userId)
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => FriendRequest.fromFirestore(doc))
            .toList());
  }

  Stream<List<CheckIn>> friendsCheckinsStream(List<String> friendIds) {
    if (friendIds.isEmpty) return Stream.value([]);
    // Firestore whereIn supports up to 30 values
    final ids = friendIds.length > 30 ? friendIds.sublist(0, 30) : friendIds;
    return _db
        .collection(kCheckinsCollection)
        .where('userId', whereIn: ids)
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => CheckIn.fromFirestore(doc)).toList());
  }

  Future<void> removeFriend(String userId, String friendId) async {
    await _db.collection(kUsersCollection).doc(userId).update({
      'friendIds': FieldValue.arrayRemove([friendId]),
    });
    await _db.collection(kUsersCollection).doc(friendId).update({
      'friendIds': FieldValue.arrayRemove([userId]),
    });

    // Delete old friend request docs in both directions
    final forward = await _db
        .collection(kFriendRequestsCollection)
        .where('fromUserId', isEqualTo: userId)
        .where('toUserId', isEqualTo: friendId)
        .get();
    for (final doc in forward.docs) {
      await doc.reference.delete();
    }
    final reverse = await _db
        .collection(kFriendRequestsCollection)
        .where('fromUserId', isEqualTo: friendId)
        .where('toUserId', isEqualTo: userId)
        .get();
    for (final doc in reverse.docs) {
      await doc.reference.delete();
    }
  }

  Future<AppUser?> getUser(String uid) async {
    final doc = await _db.collection(kUsersCollection).doc(uid).get();
    return doc.exists ? AppUser.fromFirestore(doc) : null;
  }
}
