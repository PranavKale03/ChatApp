import 'package:flutter_test/flutter_test.dart';
import 'package:kinline/core/utils/date_labels.dart';
import 'package:kinline/core/utils/validators.dart';
import 'package:kinline/core/widgets/person_avatar.dart';
import 'package:kinline/features/chat/data/chat_repository.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';

void main() {
  test('both people get the same conversation id', () {
    expect(conversationId('b', 'a'), 'a_b');
    expect(conversationId('a', 'b'), 'a_b');
  });

  test('profiles survive missing and legacy "null" values', () {
    final profile = UserProfile.fromJson({
      'id': '1',
      'name': 'null',
      'email': 'asha@example.com',
      'image': 'null',
      'last_active': '',
    });
    expect(profile.name, 'asha');
    expect(profile.imageUrl, isEmpty);
    expect(profile.lastActive, isNull);
    expect(profile.isOnline, isFalse);
  });

  test('days are counted by calendar, not by 24 hours', () {
    final justAfterMidnight = DateTime(2026, 3, 2, 0, 5);
    expect(daysBetween(DateTime(2026, 3, 1, 23, 55), justAfterMidnight), 1);
    expect(daysBetween(DateTime(2026, 3, 2), justAfterMidnight), 0);
  });

  test('initials handle one word, many words and nothing', () {
    expect(initialsOf('Rohan Mehta'), 'RM');
    expect(initialsOf(' aai '), 'A');
    expect(initialsOf(''), '?');
  });

  test('email check accepts real addresses and rejects typos', () {
    expect(Validators.email(' a+b@mail.example.museum '), isNull);
    expect(Validators.email('a@b'), isNotNull);
  });
}
