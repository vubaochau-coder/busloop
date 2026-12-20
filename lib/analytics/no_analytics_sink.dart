import 'analytics_sink.dart';

/// No analytics (web, tests, a build without Firebase).
final class NoAnalyticsSink implements AnalyticsSink {
  const NoAnalyticsSink();

  @override
  void log(String name, Map<String, Object> parameters) {}
}
