/// Where analytics events go: Firebase Analytics in the app, nowhere or a
/// list in tests.
abstract interface class AnalyticsSink {
  void log(String name, Map<String, Object> parameters);
}
