// Fills the local Firebase emulators with made-up people and chats.
// Run with: dart run tool/seed_emulators.dart
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

const project = 'wechat-24b14';
const email = 'demo@example.com';
const password = 'demo1234';

final _http = HttpClient();

Future<void> main() async {
  final myId = await _createAccount();
  final now = DateTime.now();
  await _save('users/$myId', _person(myId, 'Priya Kale', email, now, true));

  // (name, email, online, minutes since the last message, unread, messages).
  // A leading ">" marks a message from the demo account.
  final people = [
    (
      'Aai',
      'aai',
      true,
      6,
      2,
      [
        '>Did you reach?',
        'Yes, just now. The train was on time for once.',
        '>Good! Rest a little.',
        'Reached home. Dinner at 8?',
        'Baba is making his famous dal, so be on time.',
      ],
    ),
    (
      'Rohan Mehta',
      'rohan',
      true,
      24,
      1,
      [
        '>Is the release branch ready?',
        'Almost. Two reviews left.',
        'Pushed the build, please check when you get a minute.',
      ],
    ),
    (
      'Sana Qureshi',
      'sana',
      false,
      95,
      0,
      [
        'Are we still on for Saturday?',
        '>Yes! 7:30 show.',
        '>Tickets are booked.',
      ],
    ),
    (
      'Dev Patil',
      'dev',
      true,
      160,
      0,
      ['Can we move standup to 11?', '>Works for me.'],
    ),
    (
      'Ishita Rao',
      'ishita',
      false,
      1500,
      0,
      ['Sending the trip photos tonight'],
    ),
    ('Baba', 'baba', false, 1720, 0, ['>Will call after lunch.']),
    ('Kabir Anand', 'kabir', false, 4600, 0, ['That works for me, thanks.']),
  ];

  for (final (name, user, online, minutesAgo, unread, messages) in people) {
    final id = 'demo${user[0].toUpperCase()}${user.substring(1)}';
    final seen = now.subtract(Duration(minutes: minutesAgo));
    await _save(
      'users/$id',
      _person(id, name, '$user@example.com', seen, online),
    );
    await _save('users/$myId/my_users/$id', {});
    for (final (index, raw) in messages.indexed) {
      final left = messages.length - 1 - index;
      final isMine = raw.startsWith('>');
      final sent = seen.subtract(Duration(minutes: left * 3));
      final conversation = ([myId, id]..sort()).join('_');
      await _save('chats/$conversation/messages/${_millis(sent)}', {
        'fromId': isMine ? myId : id,
        'toId': isMine ? id : myId,
        'msg': isMine ? raw.substring(1) : raw,
        'type': 'text',
        'sent': _millis(sent),
        'read': !isMine && left < unread ? '' : _millis(sent),
      });
    }
  }

  // Not a contact yet, so there is someone to find with "New chat".
  await _save(
    'users/demoMeera',
    _person('demoMeera', 'Meera Joshi', 'meera@example.com', now, true),
  );
  _http.close();
  print('Ready. Sign in with $email / $password');
}

String _millis(DateTime date) => '${date.millisecondsSinceEpoch}';

Map<String, Object> _person(
  String id,
  String name,
  String email,
  DateTime seen,
  bool online,
) => {
  'id': id,
  'name': name,
  'email': email,
  'about': "Hey, I'm on Kinline",
  'image': '',
  'created_at': _millis(seen.subtract(const Duration(days: 90))),
  'last_active': _millis(seen),
  'is_online': online,
};

Future<String> _createAccount() async {
  const base =
      'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts';
  final body = {
    'email': email,
    'password': password,
    'returnSecureToken': true,
  };
  var reply = await _send('POST', '$base:signUp?key=local', body);
  if (reply['localId'] == null) {
    reply = await _send('POST', '$base:signInWithPassword?key=local', body);
  }
  return reply['localId'] as String;
}

Future<void> _save(String path, Map<String, Object> data) => _send(
  'PATCH',
  'http://127.0.0.1:8080/v1/projects/$project/databases/(default)/documents/$path',
  {
    'fields': {
      for (final MapEntry(:key, :value) in data.entries)
        key: value is bool ? {'booleanValue': value} : {'stringValue': value},
    },
  },
);

Future<Map<String, dynamic>> _send(
  String method,
  String url,
  Object body,
) async {
  final request = await _http.openUrl(method, Uri.parse(url));
  // The emulators treat this token as an administrator.
  request.headers
    ..set('Authorization', 'Bearer owner')
    ..contentType = ContentType.json;
  request.write(jsonEncode(body));
  final response = await request.close();
  final text = await response.transform(utf8.decoder).join();
  return jsonDecode(text) as Map<String, dynamic>;
}
