import 'dart:math' as math;
import 'dart:ui';

/// Where everything is drawn, in logical pixels (roadmap 5, 6.1): the
/// passenger zone at the top, the station in the middle, the road, then
/// the lot with a ring road around its sides and bottom. The zone and the
/// lot are zoomed apart, each to whole multiples of its 16-pixel sprites.
final class SceneLayout {
  SceneLayout._({
    required this.size,
    required this.tile,
    required this.zoneTile,
    required this.columnCount,
    required this.lotWidth,
    required this.lotHeight,
    required this.top,
  });

  /// Lays out a lot of [lotWidth] × [lotHeight] tiles under [columnCount]
  /// columns inside [size], sharp on a screen of [pixelRatio].
  factory SceneLayout.fit({
    required Size size,
    required double pixelRatio,
    required int lotWidth,
    required int lotHeight,
    required int columnCount,
  }) {
    final usable = size.width - 2 * margin;
    var tile = usable / (lotWidth + 2 * ringTiles);
    var zone = math.min(usable / columnCount, tile);
    final tall = _height(tile, zone, lotHeight);
    if (tall > size.height) {
      final shrink = size.height / tall;
      tile *= shrink;
      zone *= shrink;
    }
    tile = _snap(tile, pixelRatio);
    zone = _snap(zone, pixelRatio);
    final spare = size.height - _height(tile, zone, lotHeight);
    return SceneLayout._(
      size: size,
      tile: tile,
      zoneTile: zone,
      columnCount: columnCount,
      lotWidth: lotWidth,
      lotHeight: lotHeight,
      top: math.max(0, spare / 2),
    );
  }

  /// Space kept at both sides of the screen.
  static const double margin = 8;

  /// Width of the ring road, in lot tiles.
  static const double ringTiles = 1.2;

  /// Width of the road under the station, in lot tiles: buses drive in
  /// on the lower half and drive off on the upper half.
  static const double roadTiles = 2;

  /// Rows of passengers shown in full; one more is drawn faded.
  static const int visibleRows = 6;

  /// Depth of the station, in lot tiles (a bus of 3 and some room).
  static const double stationTiles = 3.4;

  final Size size;

  /// Size of a lot tile and of a zone tile.
  final double tile;
  final double zoneTile;
  final int columnCount;
  final int lotWidth;
  final int lotHeight;

  /// Room left above the scene, which is centered top to bottom.
  final double top;

  double get ring => tile * ringTiles;

  /// Left edge of the zone (and of the bays spread under it).
  double get zoneLeft => (size.width - zoneWidth) / 2;
  double get zoneWidth => columnCount * zoneTile;

  /// Top of the zone, with room for the faded row.
  double get zoneTop => top + zoneTile * 0.2;

  /// The curb line: bottom of the zone.
  double get curbY => zoneTop + (visibleRows + 0.7) * zoneTile;
  double get stationTop => curbY + zoneTile * 0.2;
  double get stationBottom => stationTop + stationTiles * tile;
  double get roadTop => stationBottom;
  double get roadHeight => roadTiles * tile;
  double get roadCenterY => roadTop + roadHeight / 2;

  /// Middle of the half of the road buses drive in on (near the lot).
  double get roadInY => roadTop + roadHeight * 0.75;

  /// Middle of the half of the road full buses drive off on.
  double get roadOutY => roadTop + roadHeight * 0.25;
  double get lotLeft => (size.width - lotWidth * tile) / 2;
  double get lotTop => roadTop + roadHeight;
  double get lotBottom => lotTop + lotHeight * tile;

  /// Center of column [column] across.
  double columnX(int column) => zoneLeft + (column + 0.5) * zoneTile;

  /// Center of bay [bay] of [bayCount]: bays spread evenly under the zone,
  /// so each sits under its anchor column (roadmap 7).
  double bayX(int bay, int bayCount) =>
      zoneLeft + zoneWidth * (2 * bay + 1) / (2 * bayCount);

  double bayWidth(int bayCount) =>
      math.min(tile * 1.6, zoneWidth / bayCount - 4);

  /// Center of a parked bus of [length], nose up against the zone.
  Offset parkCenter(int bay, int bayCount, int length) =>
      Offset(bayX(bay, bayCount), stationTop + tile * 0.25 + length * tile / 2);

  /// Center of the lot tile ([x], [y]).
  Offset tileCenter(double x, double y) =>
      Offset(lotLeft + (x + 0.5) * tile, lotTop + (y + 0.5) * tile);

  /// The lot tile under [point], or null outside the lot.
  (int, int)? tileAt(Offset point) {
    final x = ((point.dx - lotLeft) / tile).floor();
    final y = ((point.dy - lotTop) / tile).floor();
    if (x < 0 || y < 0 || x >= lotWidth || y >= lotHeight) return null;
    return (x, y);
  }

  static double _height(double tile, double zone, int lotHeight) =>
      (SceneLayout.visibleRows + 1.1) * zone +
      tile * (stationTiles + roadTiles + ringTiles + lotHeight);

  /// Rounds [logical] down to whole steps of 16 physical pixels, so one
  /// sprite pixel is a whole number of screen pixels, unless that would
  /// cost more than [maxSnapLoss] of the size: then the exact size is kept
  /// (sprites stay sharp enough on dense screens; size matters more).
  static double _snap(double logical, double pixelRatio) {
    final steps = (logical * pixelRatio / 16).floor();
    final snapped = steps * 16 / pixelRatio;
    return snapped >= logical * (1 - maxSnapLoss) ? snapped : logical;
  }

  /// Largest share of a tile given up to keep sprite pixels whole.
  static const double maxSnapLoss = 0.1;
}
