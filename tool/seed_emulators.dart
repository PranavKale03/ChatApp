// Fills the local Firebase emulators with made-up people and chats.
// Run with: dart run tool/seed_emulators.dart
// People who already exist, and their chats, are left as they are.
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
  await _create('users/$myId', _person(myId, 'Priya Kale', email, now, true));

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
    (
      'Ananya Deshpande',
      'ananya',
      true,
      12,
      3,
      [
        'I found the cafe you mentioned',
        'It has a rooftop!',
        'Sunday brunch? I can book a table for four.',
      ],
    ),
    ('Nikhil Shetty', 'nikhil', true, 41, 2, _longChat),
    (
      'Tara Fernandes',
      'tara',
      false,
      68,
      0,
      [
        'Your parcel came to my place again',
        '>Ha, sorry! I will pick it up this evening.',
      ],
    ),
    (
      'Arjun Nair',
      'arjun',
      true,
      130,
      5,
      [
        'Match at 6?',
        'We are two players short',
        'Bring your brother',
        'And the good ball',
        'Hello??',
      ],
    ),
    (
      'Zoya Khan',
      'zoya',
      false,
      215,
      0,
      ['>Slides are in the shared folder.', 'Perfect, reading them now.'],
    ),
    (
      'Vikram Subramaniam Iyer',
      'vikram',
      false,
      290,
      1,
      [
        'Could you look over the contract before Thursday? Page four has the part about notice periods that we discussed.',
      ],
    ),
    (
      'Leela Aunty',
      'leela',
      false,
      400,
      0,
      ['Happy birthday beta!', '>Thank you aunty! Come over for cake.'],
    ),
    (
      'Farhan Ali',
      'farhan',
      true,
      560,
      0,
      [
        'Landed in Pune',
        '>Welcome back! How was the flight?',
        'Long. Need chai.',
      ],
    ),
    (
      'Neha Kulkarni',
      'neha',
      false,
      900,
      0,
      ['>Is the yoga class still at 7?', 'Yes, same room.'],
    ),
    (
      'Omkar Jadhav',
      'omkar',
      false,
      1300,
      1,
      ['The bike is ready, you can collect it any time after ten.'],
    ),
    (
      'Riya Sen',
      'riya',
      true,
      1600,
      0,
      ['>Loved the painting!', 'It is yours if you want it.'],
    ),
    (
      'Samir Gupta',
      'samir',
      false,
      2100,
      0,
      ['Invoice sent.', '>Got it, paying today.'],
    ),
    (
      'Pooja Bhatt',
      'pooja',
      false,
      2900,
      0,
      ['Which school did you choose in the end?', '>The one near the park.'],
    ),
    (
      'Harsh Vora',
      'harsh',
      false,
      3500,
      0,
      ['>Can you share the recipe?', 'Sure, but it is mostly butter.'],
    ),
    (
      'Mitali Roy',
      'mitali',
      true,
      5800,
      0,
      ['New number, save this one.', '>Saved.'],
    ),
    (
      'Yash Thakur',
      'yash',
      false,
      8700,
      0,
      ['>Good luck for the interview!', 'It went well, I think.'],
    ),
    (
      'Gauri Pawar',
      'gauri',
      false,
      13000,
      0,
      ['The plants survived.', '>You are a hero.'],
    ),
    (
      'Ibrahim Shaikh',
      'ibrahim',
      false,
      21000,
      0,
      ['>Eid Mubarak!', 'Thank you! Come for biryani.'],
    ),
  ];

  for (final (name, user, online, minutesAgo, unread, messages) in people) {
    final id = 'demo${user[0].toUpperCase()}${user.substring(1)}';
    final seen = now.subtract(Duration(minutes: minutesAgo));
    await _create(
      'users/$id',
      _person(id, name, '$user@example.com', seen, online),
    );
    // Decided by the contact, so deleting the demo account and running this
    // again brings every chat back.
    if (!await _create('users/$myId/my_users/$id', {})) continue;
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
  await _create(
    'users/demoMeera',
    _person('demoMeera', 'Meera Joshi', 'meera@example.com', now, true),
  );
  _http.close();
  print('Ready. Sign in with $email / $password');
}

/// Long enough to scroll through.
const _longChat = [
  '>Goa plan: are we doing this or not?',
  'We are doing this.',
  'I already told my manager.',
  '>Brave. How many of us?',
  'Six. Maybe seven if Yash gets leave.',
  '>Train or road?',
  'Road. Two cars.',
  'Leaving Friday at 5 in the morning.',
  '>Five?!',
  'Four thirty if you want breakfast at the ghat.',
  '>Fine. Five it is.',
  'Who is driving the second car?',
  '>Me, if someone else does the way back.',
  'Arjun can do the way back.',
  '>Does Arjun know that?',
  'He will on Sunday.',
  '>Where are we staying?',
  'There is a house near Palolem. Four rooms, five minutes from the beach.',
  'It has a kitchen too.',
  '>Who cooks?',
  'Nobody. But it has one.',
  '>What does it cost each?',
  'About 3,200 for two nights.',
  'Less if Yash comes.',
  '>Okay, that is good.',
  '>Book it.',
  'Need an advance today.',
  '>Sending you my share now.',
  'Got it. Thanks!',
  '>Should I bring the speaker?',
  'Yes, and the long charging cable.',
  'And sunscreen. Last time was a disaster.',
  '>You looked like a tomato.',
  'We do not talk about that.',
  '>There is a photo.',
  'Delete the photo.',
  '>Never.',
  'House is booked!',
  'Sending everyone the address tonight.',
];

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
  final id = reply['localId'] as String;
  // Skips the confirmation email.
  await _send('POST', '$base:update', {'localId': id, 'emailVerified': true});
  return id;
}

/// False, changing nothing, when [path] is already there.
Future<bool> _create(String path, Map<String, Object> data) async {
  final reply = await _save('$path?currentDocument.exists=false', data);
  return reply['error'] == null;
}

Future<Map<String, dynamic>> _save(
  String path,
  Map<String, Object> data,
) => _send(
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
