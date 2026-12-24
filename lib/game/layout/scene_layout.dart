import 'dart:math' as math;
import 'dart:ui';

import '../../engine/model/station.dart';
import '../motion/pose.dart';
import '../sprites/bus_pixels.dart';

/// Where everything is drawn, in logical pixels (roadmap 4.8, 5, 6.1):
/// the passenger zone at the top, the station, the road Đ under it, then
/// the lot inside a one-way ring road (sides T, R, B, L). The ring's L and
/// R lanes line up with the first and last bay places. The zone and the
/// lot are zoomed apart, each to whole multiples of its 16-pixel sprites.
/// Lot tiles may be up to [maxCellPixels] sprite pixels wide around buses
/// drawn 16 to a tile, to leave room for barriers (roadmap 4.12, 6.1).
final class SceneLayout {
  SceneLayout._({
    required this.size,
    required this.tile,
    required this.busTile,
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
    var tile = usable / (6 * pitchTiles(lotWidth) + bayFramePixels / 16);
    var zone = math.min(usable / columnCount, tile);
    final tall = _height(tile, zone, lotHeight);
    if (tall > size.height) {
      final shrink = size.height / tall;
      tile *= shrink;
      zone *= shrink;
    }
    final busTile = _snap(tile, pixelRatio);
    zone = _snap(zone, pixelRatio);
    final room = math.min(
      (usable - bayFramePixels * busTile / 16) / (6 * pitchTiles(lotWidth)),
      (size.height - _height(0, zone, lotHeight)) / _height(1, 0, lotHeight),
    );
    final cell = (room / busTile * 16).floor().clamp(16, maxCellPixels);
    tile = busTile * cell / 16;
    final spare = size.height - _height(tile, zone, lotHeight);
    return SceneLayout._(
      size: size,
      tile: tile,
      busTile: busTile,
      zoneTile: zone,
      columnCount: columnCount,
      lotWidth: lotWidth,
      lotHeight: lotHeight,
      top: _topOf(math.max(0, spare), zone),
    );
  }

  /// Space kept at both sides of the screen.
  static const double margin = 8;

  /// Width of the ring road, in lot tiles.
  static const double ringTiles = 1.2;

  /// Height of the ring's T side, between the road and the lot, in lot
  /// tiles: deeper than [ringTiles], with buses driving near the fence, so
  /// that a long bus turning from T up through the opening swings its back
  /// less into the lot. Buses facing up or right queue on it, following
  /// one another; a back swinging over another bus is drawn as it is
  /// (roadmap 4.8).
  static const double tLaneTiles = 1.5;

  /// Width of the road under the station, in lot tiles: buses drive in
  /// on the lower half and drive off on the upper half.
  static const double roadTiles = 2;

  /// Height of the terminal front always kept above the passengers, in
  /// zone tiles: its doors are behind the faded row (roadmap 5).
  static const double terminalTiles = 0.5;

  /// Spare height given to the terminal at most, in zone tiles, before the
  /// rest is shared above and under the scene.
  static const double terminalSpareTiles = 2;

  /// Rows of passengers shown in full; one more is drawn faded.
  static const int visibleRows = 6;

  /// Depth of the station, in lot tiles (a bay frame and some room).
  static const double stationTiles = 3.5;

  /// Bay frames, in sprite pixels (16 to a tile): a bus and 3 pixels on
  /// each side, the longest bus and 3 pixels at both ends; [bayGap]
  /// between two frames (roadmap 4.10).
  static const int bayFramePixels = 15 + 2 * 3;
  static const int bayDepthPixels = 46 + 2 * 3;
  static const int bayGapPixels = 7;

  /// Distance between two bay places, in lot tiles: frames and gaps, or
  /// more for a wide lot, so that the ring's L and R lanes, which line up
  /// with the first and last places, clear the lot.
  static double pitchTiles(int lotWidth) => math.max(
    (bayFramePixels + bayGapPixels) / 16,
    (lotWidth + ringTiles) / (Station.maxBays - 1),
  );

  final Size size;

  /// Size of a lot tile and of a zone tile.
  final double tile;
  final double zoneTile;

  /// Size of 16 sprite pixels in the lot: buses, locks, bays and the
  /// pixel art around the lot are drawn at `busTile / 16` a pixel. Lot
  /// tiles are as wide or wider (roadmap 6.1).
  final double busTile;

  /// One sprite pixel of the lot.
  double get pixel => busTile / 16;
  final int columnCount;
  final int lotWidth;
  final int lotHeight;

  /// Room above the terminal: the spare height goes there first, so the
  /// terminal shows more of itself and nothing is left empty under the
  /// lot (roadmap 5).
  final double top;

  double get ring => tile * ringTiles;

  /// Left edge of the zone (and of the bays spread under it).
  double get zoneLeft => (size.width - zoneWidth) / 2;
  double get zoneWidth => columnCount * zoneTile;

  /// Width of the railing on each side of the passenger zone, in zone
  /// tiles (roadmap 6.2).
  static const double railTiles = 0.35;

  /// The tiled floor passengers stand on, railing included: the zone and
  /// a railing on each side, as far as the screen has room.
  Rect get zoneFloor {
    final rail = math.min(railTiles * zoneTile, zoneLeft);
    return Rect.fromLTRB(
      zoneLeft - rail,
      doorstepY,
      zoneLeft + zoneWidth + rail,
      curbY,
    );
  }

  /// Top of the zone, with room for the faded row and the terminal.
  double get zoneTop => top + zoneTile * (terminalTiles + 0.2);

  /// The doorstep of the terminal: the feet of the faded row.
  double get doorstepY => curbY - visibleRows * zoneTile;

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
  double get roadBottom => roadTop + roadHeight;

  /// Middle of the ring's T lane, between the road and the lot.
  double get ringTopY => roadBottom + ring / 2;

  /// Middle of the ring's B lane, under the lot.
  double get ringBottomY => lotBottom + ring / 2;

  /// Middle of the ring's L and R lanes: under the first and last bays.
  double get ringLeftX => bayX(0);
  double get ringRightX => bayX(Station.maxBays - 1);

  double get lotLeft => (size.width - lotWidth * tile) / 2;
  double get lotTop => roadBottom + tLaneTiles * tile;
  double get lotBottom => lotTop + lotHeight * tile;

  /// Center of column [column] across.
  double columnX(int column) => zoneLeft + (column + 0.5) * zoneTile;

  /// Center of bay place [bay]: the station always shows all
  /// [Station.maxBays] places, open or locked, centered on the screen, so
  /// a bay never moves when another one opens (roadmap 4.10, 7).
  double bayX(int bay) =>
      size.width / 2 +
      (bay - (Station.maxBays - 1) / 2) * pitchTiles(lotWidth) * tile;

  /// The dashed frame of bay place [bay].
  Rect bayFrame(int bay) => Rect.fromCenter(
    center: Offset(bayX(bay), _frameTop + bayDepthPixels * pixel / 2),
    width: bayFramePixels * pixel,
    height: bayDepthPixels * pixel,
  );

  double get _frameTop => stationTop + pixel * 2;

  /// The bay place under [point], or null.
  int? bayAt(Offset point) {
    for (var bay = 0; bay < Station.maxBays; bay++) {
      if (bayFrame(bay).contains(point)) return bay;
    }
    return null;
  }

  /// Center of a bus of [length] parked in [bay]: its nose 3 pixels below
  /// the top of the frame, whatever its length (roadmap 4.10).
  Offset parkCenter(int bay, int length) =>
      Offset(bayX(bay), _frameTop + (3 + busPixelLength(length) / 2) * pixel);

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

  /// Whether a bus of [length] standing at [pose] is all in the lot.
  bool lotHolds(Pose pose, int length) {
    final reach = busPixelLength(length) / 2 * pixel;
    final nose = Offset(math.sin(pose.angle), -math.cos(pose.angle)) * reach;
    return tileAt(pose.center + nose) != null &&
        tileAt(pose.center - nose) != null;
  }

  static double _height(double tile, double zone, int lotHeight) =>
      (SceneLayout.visibleRows + 1.1 + terminalTiles) * zone +
      tile * (stationTiles + roadTiles + ringTiles + tLaneTiles + lotHeight);

  /// Spare height above the scene: up to [terminalSpareTiles] zone tiles,
  /// then half of the rest.
  static double _topOf(double spare, double zone) {
    final cap = terminalSpareTiles * zone;
    return spare <= cap ? spare : cap + (spare - cap) / 2;
  }

  /// Rounds [logical] down to whole steps of 16 physical pixels, so one
  /// sprite pixel is a whole number of screen pixels, unless that would
  /// cost more than [maxSnapLoss] of the size: then the exact size is kept
  /// (sprites stay sharp enough on dense screens; size matters more).
  static double _snap(double logical, double pixelRatio) {
    final steps = (logical * pixelRatio / 16).floor();
    final snapped = steps * 16 / pixelRatio;
    return snapped >= logical * (1 - maxSnapLoss) ? snapped : logical;
  }

  /// Widest lot tile, in sprite pixels: buses are 16 to a tile, so two
  /// buses nose to tail leave a gap a barrier fits in (roadmap 4.12).
  static const int maxCellPixels = 18;

  /// Largest share of a tile given up to keep sprite pixels whole.
  static const double maxSnapLoss = 0.1;
}
