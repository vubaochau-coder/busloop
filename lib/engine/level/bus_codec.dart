import '../model/bus.dart';
import '../model/bus_color.dart';
import '../model/heading.dart';
import '../model/lock_kind.dart';

/// A bus as JSON, without its id: in a level it is the bus's place in the
/// list (roadmap 8.5), a board being played saves it beside.
abstract final class BusCodec {
  static Map<String, Object?> toJson(Bus bus) => {
    'x': bus.x,
    'y': bus.y,
    'length': bus.length,
    'heading': bus.heading.name,
    'color': bus.color.name,
    if (bus.hidden) 'hidden': true,
    if (bus.lock != null) 'lock': bus.lock!.name,
  };

  static Bus fromJson(int id, Map<String, dynamic> json) => Bus(
    id: id,
    x: json['x'] as int,
    y: json['y'] as int,
    length: json['length'] as int,
    heading: Heading.values.byName(json['heading'] as String),
    color: BusColor.values.byName(json['color'] as String),
    hidden: (json['hidden'] as bool?) ?? false,
    lock: switch (json['lock']) {
      final String name => LockKind.values.byName(name),
      _ => null,
    },
  );
}
