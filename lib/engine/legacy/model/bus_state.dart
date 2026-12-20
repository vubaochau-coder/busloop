/// Where a bus is in its life (roadmap 4.2).
enum BusState {
  /// In a depot lane.
  waiting,

  /// Driving from the depot to the entry of the loop.
  toEntry,

  /// Stopped at the entry, waiting for a gap on the loop.
  merging,

  /// Driving around the loop and picking up passengers.
  looping,

  /// Full, or no passenger of its color is left: driving to the exit.
  leaving,

  /// On the exit road; no longer takes a place on the loop.
  exiting,

  /// Off the screen.
  gone;

  /// Whether a bus in this state takes one of the loop's places.
  bool get occupiesLoop =>
      this == toEntry || this == merging || this == looping || this == leaving;
}
