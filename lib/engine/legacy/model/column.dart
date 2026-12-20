import '../math/fixed_point.dart';
import '../../model/passenger.dart';

/// A column of passengers standing on one curb tile of a pickup segment.
///
/// Passengers are listed from the curb outwards: `passengers.first` is the
/// only one who can board. When they leave, the rest of the column falls one
/// tile towards the curb (roadmap 4.5).
final class Column {
  Column({required this.curbS, required List<Passenger> passengers})
    : passengers = List.of(passengers);

  /// Position of the curb tile's center along the loop, in units.
  final int curbS;

  final List<Passenger> passengers;

  /// How far the column still has to fall to reach the curb, in units.
  int fallOffset = 0;

  /// Current falling speed, in units per tick.
  int fallSpeed = 0;

  /// An independent copy, for the solver to try moves.
  Column copy() => Column(curbS: curbS, passengers: passengers)
    ..fallOffset = fallOffset
    ..fallSpeed = fallSpeed;

  bool get isEmpty => passengers.isEmpty;

  bool get isFalling => fallOffset > 0;

  /// The passenger who can board now: at the curb and not falling.
  Passenger? get curbPassenger =>
      isEmpty || isFalling ? null : passengers.first;

  /// Removes the passenger at the curb; the rest of the column starts
  /// falling one tile.
  Passenger takeCurbPassenger() {
    final passenger = passengers.removeAt(0);
    if (passengers.isNotEmpty) fallOffset += unitsPerTile;
    return passenger;
  }

  /// Advances the fall by one tick with [gravity] units per tick squared.
  void applyGravity(int gravity) {
    if (fallOffset == 0) return;
    fallSpeed += gravity;
    fallOffset -= fallSpeed;
    if (fallOffset <= 0) {
      fallOffset = 0;
      fallSpeed = 0;
    }
  }
}
