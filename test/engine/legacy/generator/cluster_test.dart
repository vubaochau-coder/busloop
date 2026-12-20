import 'package:busloop/engine/legacy/generator/cluster.dart';
import 'package:busloop/engine/legacy/generator/cluster_packer.dart';
import 'package:busloop/engine/legacy/generator/cluster_splitter.dart';
import 'package:busloop/engine/math/rng.dart';
import 'package:busloop/engine/model/bus_color.dart';
import 'package:test/test.dart';

void main() {
  final counts = {
    for (final color in BusColor.values) color: 20 * (color.index % 3 + 1),
  };

  test('clusters are 4, 8, 12 or 16 and add up to each color', () {
    final clusters = const ClusterSplitter().split(counts, Rng(7));
    for (final cluster in clusters) {
      expect(Cluster.sizes, contains(cluster.size));
    }
    for (final color in BusColor.values) {
      final total = clusters
          .where((cluster) => cluster.color == color)
          .fold(0, (sum, cluster) => sum + cluster.size);
      expect(total, counts[color]);
    }
  });

  test('packing keeps every passenger, in blocks 2 or 4 columns wide', () {
    final rng = Rng(11);
    final clusters = const ClusterSplitter().split(counts, rng);
    final columns = const ClusterPacker().pack(clusters, 10, rng);
    expect(columns, hasLength(10));
    final total = columns.fold(0, (sum, column) => sum + column.length);
    expect(total, counts.values.fold(0, (a, b) => a + b));
    // Clusters never start on an odd column, so columns come in equal pairs.
    for (var c = 0; c < 10; c += 2) {
      expect(columns[c], columns[c + 1]);
    }
  });
}
