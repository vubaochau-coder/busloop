import 'package:busloop/update/update_snooze.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final until = DateTime.utc(2026, 12, 25);
  final snooze = UpdateSnooze(versionCode: 12, until: until);

  test('reads back what it writes', () {
    expect(UpdateSnooze.fromJson(snooze.toJson()), snooze);
  });

  test('unreadable is null', () {
    expect(
      UpdateSnooze.fromJson({'v': 2, 'versionCode': 12, 'until': 1}),
      isNull,
    );
    expect(UpdateSnooze.fromJson({'v': 1, 'versionCode': '12'}), isNull);
  });

  test('covers this version and older ones until the date', () {
    final before = until.subtract(const Duration(minutes: 1));
    expect(snooze.covers(12, before), isTrue);
    expect(snooze.covers(11, before), isTrue);
    expect(snooze.covers(13, before), isFalse);
    expect(snooze.covers(12, until), isFalse);
  });
}
