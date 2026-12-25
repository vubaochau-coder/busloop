/// The looks a bus can be drawn with (roadmap 10): the city bus everyone
/// has, and skins bought with coins in the shop. A skin changes only the
/// drawing: never the bus color, its size or the rules.
enum BusSkin {
  city,
  rocket,
  raceCar;

  /// The `Inventory.received` source noting that this skin was bought,
  /// saved in the same write as the coins paid for it.
  String get source => 'bus_skin_$name';

  /// The skin called [name], or [city] when [name] is missing or unknown
  /// (a skin of a later version).
  static BusSkin byName(String? name) =>
      values.firstWhere((skin) => skin.name == name, orElse: () => city);
}
