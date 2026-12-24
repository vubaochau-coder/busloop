/// Which way a bus faces in the lot (roadmap 4.1). A bus only drives
/// forwards, so its heading also says which lot edge it leaves through.
enum Heading {
  up(0, -1),
  right(1, 0),
  down(0, 1),
  left(-1, 0);

  const Heading(this.dx, this.dy);

  /// Tile step towards the front of the bus.
  final int dx;
  final int dy;

  /// Whether a bus with this heading lies along a row.
  bool get isHorizontal => dy == 0;

  /// The heading facing the other way.
  Heading get opposite => values[(index + 2) % 4];
}
