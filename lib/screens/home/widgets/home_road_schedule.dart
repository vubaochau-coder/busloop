import '../../../engine/model/bus_color.dart';
import 'bus_side_pixels.dart';
import 'home_road_bus.dart';

/// Which buses drive by on one side of the home screen's road and when
/// (roadmap 5), on a screen [width] pixels wide. The side has three
/// tracks across the road and buses come in three speeds. Every so often
/// a bus sets off, before the screen, on a track, at a speed, in a color
/// and length all picked at random; never so late that the bus before it
/// has gone, so the side is never empty. A bus never runs into one ahead
/// on its track: if it would, it takes another track or the slow speed.
///
/// The picks are a fixed function of the side and the bus's number, so the
/// same moment always looks the same; buses are worked out once, in order,
/// and kept.
final class HomeRoadSchedule {
  HomeRoadSchedule(this.east, this.width)
    : interval = _interval(width),
      _first = -_warmUp(width);

  /// Drives east if true, else west.
  final bool east;

  /// Width of the screen, in pixels.
  final double width;

  /// Mean seconds between two buses setting off.
  final double interval;

  /// Number of the first bus: buses before 0 set off before the clock
  /// starts, so the road is busy from the first moment.
  final int _first;

  final _buses = <HomeRoadBus>[];

  /// Most buses on the road at once, and one more.
  int get _alive => -_first + 2;

  /// Tracks of the far side (westbound) and the near side (eastbound):
  /// bottom of the wheels, in pixels below the road's top edge.
  static const westTracks = [19.0, 25.0, 31.0];
  static const eastTracks = [50.0, 56.0, 62.0];

  /// Slow, middling and fast, in pixels per second.
  static const speeds = [9.0, 13.0, 17.0];

  /// Room before the screen where a bus sets off: half the longest bus and
  /// the reach of its headlight beam, which shows first.
  static const double entry = 60;

  /// Room after the screen a bus drives through before it is gone: half
  /// the longest bus and the glow of its tail lamp.
  static const double exit = 32;

  /// Closest two buses on one track come, bumper to bumper.
  static const double minGap = 6;

  /// The tracks of this side.
  List<double> get tracks => east ? eastTracks : westTracks;

  /// Pixels from where a bus sets off to where it is gone.
  double get road => entry + width + exit;

  /// The buses on the road at [time] (set off and not yet gone).
  List<HomeRoadBus> at(double time) {
    final last = (time / interval).floor() + 1;
    _fill(last);
    final upTo = last - _first + 1;
    final from = upTo - _alive;
    return [
      for (final bus in _buses.sublist(from < 0 ? 0 : from, upTo))
        if (bus.born <= time && bus.run(time) < road) bus,
    ];
  }

  /// Whether some of [bus] shows on the screen at [time].
  bool shows(HomeRoadBus bus, double time) {
    final half = busSideLength(bus.length) / 2;
    final middle = bus.run(time) - entry;
    return middle > -half && middle < width + half;
  }

  /// Seconds between buses setting off, about: the next sets off between
  /// 0.7 and 1.3 of it after one, and must show before a fast short bus
  /// set off just before it, at the latest, is gone; on the narrowest
  /// screen that still leaves room on some track at the slow speed.
  static double _interval(double width) {
    final short = busSideLength(2) / 2;
    final fastShows = (entry + width + short) / speeds.last;
    final slowComes = (entry - short) / speeds.first;
    return (fastShows - slowComes) / 1.3 * 0.95;
  }

  /// How many buses set off before the clock starts: enough that the
  /// slowest bus set off first has crossed the whole road by then.
  static int _warmUp(double width) =>
      ((entry + width + exit) / speeds.first / (0.7 * _interval(width)))
          .ceil() +
      1;

  void _fill(int last) {
    while (_first + _buses.length <= last) {
      _buses.add(_next(_first + _buses.length));
    }
  }

  /// Bus number [n], picked at random but clear of the ones before it.
  HomeRoadBus _next(int n) {
    final born = (n + 0.3 * _random(n, 1)) * interval;
    final length = _random(n, 2) < 0.6 ? 2 : 3;
    final color = _color(n);
    final picks = [
      for (var i = 0; i < tracks.length; i++)
        (
          tracks[(i + (_random(n, 3) * tracks.length).floor()) % tracks.length],
          _speed(_random(n, 4)),
        ),
      for (final track in tracks) (track, speeds.first),
    ];
    for (final (track, speed) in picks) {
      final bus = HomeRoadBus(
        color: color,
        length: length,
        east: east,
        wheels: track,
        speed: speed,
        born: born,
      );
      if (_clear(bus)) return bus;
    }
    // Not reached (the tests try every screen width): the slow speed on a
    // track the last two buses did not take is always clear.
    return HomeRoadBus(
      color: color,
      length: length,
      east: east,
      wheels: picks.last.$1,
      speed: speeds.first,
      born: born,
    );
  }

  /// A speed for [pick] in [0, 1): slow a quarter of the time, so that
  /// the road does not fill up with slow buses.
  static double _speed(double pick) => pick < 0.25
      ? speeds.first
      : pick < 0.65
      ? speeds[1]
      : speeds.last;

  /// A color other than the last bus's.
  BusColor _color(int n) {
    const colors = BusColor.values;
    final previous = _buses.isEmpty ? null : _buses.last.color;
    final pick = colors[(_random(n, 5) * colors.length).floor()];
    if (pick != previous) return pick;
    return colors[(colors.indexOf(pick) + 1) % colors.length];
  }

  /// Whether [bus] keeps clear of every bus ahead of it on its track, from
  /// when it sets off until the one ahead is gone.
  bool _clear(HomeRoadBus bus) {
    final start = _buses.length - _alive;
    for (final ahead in _buses.sublist(start < 0 ? 0 : start)) {
      if (ahead.run(bus.born) >= road) continue;
      if (ahead.wheels != bus.wheels) continue;
      final room =
          minGap +
          (busSideLength(ahead.length) + busSideLength(bus.length)) / 2;
      if (ahead.run(bus.born) < room) return false;
      if (bus.speed <= ahead.speed) continue;
      final gone = ahead.born + road / ahead.speed;
      if (road - bus.run(gone) < room) return false;
    }
    return true;
  }

  /// A number in [0, 1) fixed by the side, bus [n] and [salt].
  double _random(int n, int salt) {
    var x = (n * 0x9E3779B1 + salt * 0x85EBCA77 + (east ? 0x27D4EB2F : 0));
    x &= 0xFFFFFFFF;
    x = ((x ^ (x >> 16)) * 0x45D9F3B) & 0xFFFFFFFF;
    x = ((x ^ (x >> 16)) * 0x45D9F3B) & 0xFFFFFFFF;
    x ^= x >> 16;
    return x / 0x100000000;
  }
}
