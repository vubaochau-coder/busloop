import 'remote_keys.dart';
import 'remote_values.dart';

/// The packaged defaults, possibly with some values replaced (tests).
final class DefaultRemoteValues implements RemoteValues {
  const DefaultRemoteValues([this.overrides = const {}]);

  final Map<String, int> overrides;

  @override
  int intOf(String key) => overrides[key] ?? RemoteKeys.defaults[key]!;
}
