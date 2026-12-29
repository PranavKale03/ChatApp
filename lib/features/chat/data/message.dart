import 'package:kinline/features/contacts/data/user_profile.dart';

enum MessageType { text, image }

/// One message, stored at `chats/{conversationId}/messages/{id}`.
class Message {
  const Message({
    required this.id,
    required this.fromId,
    required this.toId,
    required this.body,
    required this.sentAt,
    this.readAt,
    this.type = MessageType.text,
    this.isPending = false,
  });

  factory Message.fromJson(
    String id,
    Map<String, dynamic> json, {
    bool isPending = false,
  }) => Message(
    id: id,
    fromId: '${json['fromId']}',
    toId: '${json['toId']}',
    body: '${json['msg']}',
    sentAt: dateFromMillis(json['sent']) ?? DateTime(1970),
    readAt: dateFromMillis(json['read']),
    type: json['type'] == MessageType.image.name
        ? MessageType.image
        : MessageType.text,
    isPending: isPending,
  );

  final String id;
  final String fromId;
  final String toId;

  /// The text, or the download URL when [type] is an image.
  final String body;
  final DateTime sentAt;
  final DateTime? readAt;
  final MessageType type;

  /// True until the server has confirmed the message.
  final bool isPending;

  bool get isImage => type == MessageType.image;

  Map<String, dynamic> toJson() => {
    'fromId': fromId,
    'toId': toId,
    'msg': body,
    'sent': millisFromDate(sentAt),
    'read': millisFromDate(readAt),
    'type': type.name,
  };
}
