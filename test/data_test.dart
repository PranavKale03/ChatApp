import 'package:flutter_test/flutter_test.dart';
import 'package:kinline/core/avatar/avatar_design.dart';
import 'package:kinline/core/utils/date_labels.dart';
import 'package:kinline/core/utils/validators.dart';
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

  test('avatars survive storage, and anything else is not an avatar', () {
    const design = AvatarDesign(15, 4);
    expect(AvatarDesign.tryParse(design.stored), design);
    for (final other in ['', 'avatar:16:0', 'https://a.example/avatar:1:1']) {
      expect(AvatarDesign.tryParse(other), isNull);
    }
    expect(AvatarDesign.forId('someone'), AvatarDesign.forId('someone'));
  });

  test('email check accepts real addresses and rejects typos', () {
    expect(Validators.email(' a+b@mail.example.museum '), isNull);
    expect(Validators.email('a@b'), isNotNull);
  });
}
