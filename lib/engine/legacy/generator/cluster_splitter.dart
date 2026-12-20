import '../../math/rng.dart';
import '../../model/bus_color.dart';
import 'cluster.dart';

/// Cuts the passengers of each color into clusters of 4, 8, 12 or 16
/// (roadmap 8.1), mostly 8 and 12.
final class ClusterSplitter {
  const ClusterSplitter();

  /// Relative chances of 4, 8, 12 and 16.
  static const List<int> _weights = [1, 3, 3, 2];

  /// Clusters for [passengers] of each color, in a random order.
  List<Cluster> split(Map<BusColor, int> passengers, Rng rng) {
    final clusters = <Cluster>[];
    for (final color in BusColor.values) {
      var rest = passengers[color] ?? 0;
      while (rest > 0) {
        final size = _pickSize(rest, rng);
        clusters.add(Cluster(color, size));
        rest -= size;
      }
    }
    rng.shuffle(clusters);
    return clusters;
  }

  static int _pickSize(int rest, Rng rng) {
    var total = 0;
    for (var i = 0; i < Cluster.sizes.length; i++) {
      if (Cluster.sizes[i] <= rest) total += _weights[i];
    }
    var pick = rng.nextInt(total);
    for (var i = 0; i < Cluster.sizes.length; i++) {
      if (Cluster.sizes[i] > rest) continue;
      if (pick < _weights[i]) return Cluster.sizes[i];
      pick -= _weights[i];
    }
    return Cluster.sizes.first;
  }
}
