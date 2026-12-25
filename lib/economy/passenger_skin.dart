import 'shop_skin.dart';

/// The outfits a passenger can be drawn in (roadmap 10): the classic look
/// everyone has, and skins bought with coins in the shop. The shirt or
/// suit keeps the passenger's color, so the color still tells which bus
/// they wait for.
enum PassengerSkin implements ShopSkin {
  classic,
  astronaut,
  racer;

  @override
  String get source => 'passenger_skin_$name';

  @override
  bool get free => this == classic;

  /// Whether the skin covers the head with a helmet: no winter hat is
  /// drawn over it (roadmap 6.2).
  bool get helmet => this != classic;

  /// The skin called [name], or [classic] when [name] is missing or
  /// unknown (a skin of a later version).
  static PassengerSkin byName(String? name) =>
      values.firstWhere((skin) => skin.name == name, orElse: () => classic);
}
