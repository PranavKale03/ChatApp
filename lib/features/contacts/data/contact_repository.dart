import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kinline/features/chat/data/message.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';

enum AddContactFailure implements Exception { notFound, isSelf, blocked }

/// The names are stored in reports, so keep them as they are.
enum ReportReason {
  spam('Spam or a scam'),
  harassment('Harassment or bullying'),
  impersonation('Pretending to be someone else'),
  inappropriate('Inappropriate or harmful content'),
  other('Something else');

  const ReportReason(this.label);

  final String label;
}

/// The people the signed-in user has chosen to talk to.
class ContactRepository {
  ContactRepository(this._firestore, this._userId);

  final FirebaseFirestore _firestore;
  final String _userId;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  CollectionReference<Map<String, dynamic>> get _mine =>
      _users.doc(_userId).collection('my_users');

  CollectionReference<Map<String, dynamic>> get _blocked =>
      _users.doc(_userId).collection('blocked');

  Stream<Set<String>> watchContactIds() => _watchIds(_mine);

  Stream<Set<String>> watchBlockedIds() => _watchIds(_blocked);

  static Stream<Set<String>> _watchIds(
    CollectionReference<Map<String, dynamic>> list,
  ) => list.snapshots().map(
    (snapshot) => {for (final doc in snapshot.docs) doc.id},
  );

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
    if ((await _blocked.doc(id).get()).exists) throw AddContactFailure.blocked;
    await _mine.doc(id).set({});
    return UserProfile.fromJson(match.docs.first.data());
  }

  /// The security rules then refuse their messages.
  Future<void> block(String id) => _saved(_blocked.doc(id).set({}));

  Future<void> unblock(String id) => _saved(_blocked.doc(id).delete());

  /// Offline, the change already shows here and is sent later, so don't wait.
  static Future<void> _saved(Future<void> write) =>
      write.timeout(const Duration(seconds: 5), onTimeout: () {});

  /// Read in the Firebase console. No one can read reports from the app.
  Future<void> report(
    String id, {
    required ReportReason reason,
    required String details,
    Message? message,
  }) async {
    // A transaction needs the server, so offline this fails instead of waiting.
    await _firestore.runTransaction((transaction) async {
      transaction.set(_firestore.collection('reports').doc(), {
        'reporterId': _userId,
        'reportedId': id,
        'reason': reason.name,
        'details': details,
        'createdAt': FieldValue.serverTimestamp(),
        if (message != null) ...{
          'messageId': message.id,
          'message': String.fromCharCodes(message.body.runes.take(2000)),
        },
      });
    });
  }

  /// Everyone who may hold messages from this person.
  Future<Set<String>> everyone() async {
    final contacts = await _mine.get(const GetOptions(source: Source.server));
    return {for (final doc in contacts.docs) doc.id};
  }

  /// Leaves [id]'s list, then takes them off this one.
  Future<void> forget(String id) =>
      (_firestore.batch()
            ..delete(_users.doc(id).collection('my_users').doc(_userId))
            ..delete(_mine.doc(id)))
          .commit();

  Future<void> eraseBlocked() async {
    final blocked = await _blocked.get(const GetOptions(source: Source.server));
    for (final doc in blocked.docs) {
      await doc.reference.delete();
    }
  }
}
