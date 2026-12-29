import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:kinline/core/avatar/avatar_design.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';

/// Reads and writes the signed-in user's own profile.
class ProfileRepository {
  ProfileRepository(
    this._firestore,
    this._storage,
    this._messaging,
    this._userId,
  );

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final FirebaseMessaging _messaging;
  final String _userId;

  DocumentReference<Map<String, dynamic>> get _doc =>
      _firestore.collection('users').doc(_userId);

  /// Creates the profile on first sign-in and leaves an existing one alone.
  Future<void> ensureExists({
    required String email,
    String? name,
    String? imageUrl,
  }) => _firestore.runTransaction((transaction) async {
    if ((await transaction.get(_doc)).exists) return;
    final now = DateTime.now();
    transaction.set(
      _doc,
      UserProfile(
        id: _userId,
        name: name ?? UserProfile.nameFromEmail(email),
        email: email.toLowerCase(),
        imageUrl: imageUrl ?? '',
        createdAt: now,
        lastActive: now,
      ).toJson(),
    );
  });

  Stream<UserProfile?> watch() => _doc.snapshots().map((doc) {
    final data = doc.data();
    return data == null ? null : UserProfile.fromJson(data);
  });

  Future<void> updateDetails({required String name, required String about}) =>
      _doc.update({'name': name, 'about': about});

  Future<void> chooseAvatar(AvatarDesign design) =>
      _doc.update({'image': design.stored});

  Future<void> updatePhoto(File file) async {
    final extension = file.path.split('.').last.toLowerCase();
    final ref = _storage.ref('profile_pictures/$_userId/photo');
    await ref.putFile(
      file,
      SettableMetadata(contentType: imageContentType(extension)),
    );
    await _doc.update({'image': await ref.getDownloadURL()});
  }

  Future<void> erase() async {
    await ignoreMissing(
      _storage.ref('profile_pictures/$_userId/photo').delete(),
    );
    await _doc.delete();
  }

  Future<void> setOnline(bool isOnline) => _doc.update({
    'is_online': isOnline,
    'last_active': millisFromDate(DateTime.now()),
  });

  /// Stores this device's push token so a server can notify it.
  Future<void> registerForPush() async {
    final settings = await _messaging.requestPermission();
    if (settings.authorizationStatus == AuthorizationStatus.denied) return;
    // register() needs installation-id targeting enabled on a server first.
    // ignore: deprecated_member_use
    final token = await _messaging.getToken();
    if (token != null) await _doc.update({'push_token': token});
  }
}

/// Deleting a file that is already gone is fine.
Future<void> ignoreMissing(Future<void> deletion) async {
  try {
    await deletion;
  } on FirebaseException catch (error) {
    if (error.code != 'object-not-found') rethrow;
  }
}

String imageContentType(String extension) =>
    'image/${extension == 'jpg' ? 'jpeg' : extension}';
