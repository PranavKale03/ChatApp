import 'dart:convert';

import 'package:kinline/features/contacts/data/user_profile.dart';

/// Whose chat a notification belongs to, and who it was sent to.
class AlertChat {
  const AlertChat({
    required this.myId,
    required this.peerId,
    required this.name,
    required this.image,
  });

  AlertChat.of(UserProfile peer, {required this.myId})
    : peerId = peer.id,
      name = peer.name,
      image = peer.imageUrl;

  /// Null when [payload] isn't one of ours.
  static AlertChat? tryParse(String? payload) {
    try {
      return AlertChat._read(jsonDecode(payload!) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static AlertChat? _read(Map<String, dynamic> data) => switch (data) {
    {'toId': final String myId, 'fromId': final String peerId}
        when myId.isNotEmpty && peerId.isNotEmpty =>
      AlertChat(
        myId: myId,
        peerId: peerId,
        name: '${data['name'] ?? ''}',
        image: '${data['image'] ?? ''}',
      ),
    _ => null,
  };

  final String myId;
  final String peerId;
  final String name;

  /// As stored in the profile: an avatar design, a photo's address, or empty.
  final String image;

  String get payload => jsonEncode({
    'toId': myId,
    'fromId': peerId,
    'name': name,
    'image': image,
  });
}

/// One message worth telling someone about.
class ChatAlert {
  const ChatAlert({
    required this.chat,
    required this.text,
    required this.sentAt,
  });

  /// Reads what `functions/push.js` sends. Keep the two in step.
  static ChatAlert? tryParse(Map<String, dynamic> data) {
    final chat = AlertChat._read(data);
    final sentAt = dateFromMillis(data['sent']);
    if (chat == null || sentAt == null) return null;
    return ChatAlert(
      chat: chat,
      text: data['type'] == 'image' ? photoText : '${data['text'] ?? ''}',
      sentAt: sentAt,
    );
  }

  static const photoText = 'Sent a photo';

  final AlertChat chat;
  final String text;
  final DateTime sentAt;
}
