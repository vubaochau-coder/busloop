import '../../model/bus_color.dart';

/// A rectangular cluster of passengers of one color (roadmap 8.2).
final class Cluster {
  const Cluster(this.color, this.size);

  /// The sizes a cluster may have.
  static const List<int> sizes = [4, 8, 12, 16];

  final BusColor color;

  /// Passengers in the cluster: 4, 8, 12 or 16.
  final int size;
}
