import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';

enum AddContactFailure implements Exception { notFound, isSelf }

/// The people the signed-in user has chosen to talk to.
class ContactRepository {
  ContactRepository(this._firestore, this._userId);

  final FirebaseFirestore _firestore;
  final String _userId;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  Stream<Set<String>> watchContactIds() => _users
      .doc(_userId)
      .collection('my_users')
      .snapshots()
      .map((snapshot) => {for (final doc in snapshot.docs) doc.id});

  Stream<UserProfile?> watchProfile(String id) =>
      _users.doc(id).snapshots().map((doc) {
        final data = doc.data();
        return data == null ? null : UserProfile.fromJson(data);
      });

  /// Throws an [AddContactFailure] when there is no one to add.
  Future<UserProfile> addByEmail(String email) async {
    final match = await _users
        .where('email', isEqualTo: email.trim().toLowerCase())
        .limit(1)
        .get();
    if (match.docs.isEmpty) throw AddContactFailure.notFound;
    final id = match.docs.first.id;
    if (id == _userId) throw AddContactFailure.isSelf;
    await _users.doc(_userId).collection('my_users').doc(id).set({});
    return UserProfile.fromJson(match.docs.first.data());
  }
}
