import '../model/bus.dart';
import '../model/bus_state.dart';
import 'world.dart';

/// Moves buses along their roads without ever overlapping (roadmap 4.3).
///
/// Each tick: buses on the exit road, then the loop (every bus keeps
/// `minGap` behind the bus ahead, using positions from the start of the
/// tick), then at most one waiting bus merges at the entry, then buses on
/// the entry road (in tap order, each behind the previous one).
final class Traffic {
  const Traffic();

  void apply(World world) {
    _moveExiting(world);
    _moveLoop(world);
    _merge(world);
    _moveToEntry(world);
  }

  void _moveExiting(World world) {
    for (final bus in world.active) {
      if (bus.state != BusState.exiting) continue;
      bus.s += world.config.leavingSpeed;
      if (bus.s >= world.layout.exitLength) bus.state = BusState.gone;
    }
  }

  void _moveLoop(World world) {
    final onLoop = [
      for (final bus in world.active)
        if (bus.state == BusState.looping || bus.state == BusState.leaving) bus,
    ]..sort((a, b) => a.s != b.s ? a.s - b.s : a.id - b.id);
    final starts = [for (final bus in onLoop) bus.s];
    for (var i = 0; i < onLoop.length; i++) {
      final bus = onLoop[i];
      var move = _speed(world, bus);
      if (onLoop.length > 1) {
        final ahead = starts[(i + 1) % onLoop.length];
        final gap = world.layout.distanceAhead(starts[i], ahead);
        move = (gap - world.config.minGap).clamp(0, move);
      }
      _advanceOnLoop(world, bus, move);
    }
  }

  void _advanceOnLoop(World world, Bus bus, int move) {
    final layout = world.layout;
    final toExit = layout.distanceAhead(bus.s, layout.exitS);
    if (bus.state == BusState.leaving && toExit <= move) {
      bus
        ..state = BusState.exiting
        ..s = move - toExit;
      return;
    }
    bus.s = (bus.s + move) % layout.perimeter;
  }

  void _merge(World world) {
    final waiting = world.active.where((b) => b.state == BusState.merging);
    if (waiting.isEmpty || !_entryClear(world)) return;
    waiting.first
      ..state = BusState.looping
      ..s = world.layout.entryS
      ..boardCooldown = 0;
  }

  /// No bus on the loop within `minGap` before or after the entry.
  bool _entryClear(World world) {
    final layout = world.layout;
    final minGap = world.config.minGap;
    for (final bus in world.active) {
      if (bus.state != BusState.looping && bus.state != BusState.leaving) {
        continue;
      }
      if (layout.distanceAhead(layout.entryS, bus.s) < minGap ||
          layout.distanceAhead(bus.s, layout.entryS) < minGap) {
        return false;
      }
    }
    return true;
  }

  void _moveToEntry(World world) {
    final entryLength = world.layout.entryLength;
    final minGap = world.config.minGap;
    int? limit;
    for (final bus in world.active) {
      if (bus.state == BusState.merging) limit = bus.s - minGap;
      if (bus.state != BusState.toEntry) continue;
      final target = limit == null || limit > entryLength ? entryLength : limit;
      final next = bus.s + world.config.busSpeed;
      bus.s = next < target ? next : (target > bus.s ? target : bus.s);
      if (bus.s >= entryLength) bus.state = BusState.merging;
      limit = bus.s - minGap;
    }
  }

  int _speed(World world, Bus bus) => bus.state == BusState.leaving
      ? world.config.leavingSpeed
      : world.config.busSpeed;
}
