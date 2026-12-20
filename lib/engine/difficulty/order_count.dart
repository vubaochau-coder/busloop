/// Result of [EveryOrderCheck]: how many tap orders were played to the end
/// and how many of them jammed.
final class OrderCount {
  const OrderCount({required this.orders, required this.losses});

  final int orders;
  final int losses;
}
