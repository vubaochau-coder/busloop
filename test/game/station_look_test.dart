import 'package:busloop/game/station/bay_lock.dart';
import 'package:busloop/game/station/station_look.dart';
import 'package:flutter_test/flutter_test.dart';

List<BayLock> locks(StationLook look) => [
  for (var bay = 0; bay < 7; bay++) look.lockOf(bay),
];

void main() {
  const open = BayLock.open;
  const paid = BayLock.paid;

  test('without Premium: 4 open, 2 paid, the crown last', () {
    expect(locks(const StationLook(openBays: 4, limit: 6, vipBay: null)), [
      open,
      open,
      open,
      open,
      paid,
      paid,
      BayLock.premium,
    ]);
    expect(locks(const StationLook(openBays: 6, limit: 6, vipBay: null)), [
      open,
      open,
      open,
      open,
      open,
      open,
      BayLock.premium,
    ]);
  });

  test('with Premium: the VIP bay is open, the last two paid', () {
    expect(locks(const StationLook(openBays: 5, limit: 7, vipBay: 4)), [
      open,
      open,
      open,
      open,
      open,
      paid,
      paid,
    ]);
  });

  test('places past the limit stay closed with Premium', () {
    expect(
      const StationLook(openBays: 3, limit: 5, vipBay: 3).lockOf(6),
      BayLock.closed,
    );
  });
}
