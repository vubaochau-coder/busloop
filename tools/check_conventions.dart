// Checks the repo conventions from docs/roadmap.md (sections 2 and 3.4)
// that a machine can verify:
//   * UI files in lib/ (*_screen.dart, *_widget.dart, anything under a
//     widgets/ folder, and the Flame code under lib/game/) have at most 300
//     lines; logic files have no line limit (god classes are caught in
//     review, not by line count);
//   * lib/ and tools/ files declare one class each, except a widget's
//     private State class (sealed subclasses go in `part` files);
//   * lib/engine/ is pure Dart: no Flutter, no Flame, no dart:ui, nothing
//     from lib/ outside lib/engine/;
//   * lib/engine/ is deterministic: no dart:math (own RNG and integer
//     math instead), no `double`, no `/` division (it yields a double;
//     use `~/`);
//   * tools/ only uses lib/engine/ from the app;
//   * in lib/, only the wallet (lib/economy/wallet.dart) saves the
//     inventory: coins and boosters change one at a time through it
//     (roadmap 10).
//
// Run from the repo root: dart run tools/check_conventions.dart
import 'dart:io';

const maxUiFileLines = 300;
const scannedRoots = ['lib', 'test', 'tools'];

/// A broken convention in one file.
class Violation {
  const Violation(this.path, this.message);

  final String path;
  final String message;

  @override
  String toString() => '$path: $message';
}

/// Generated code is exempt from the length limit.
bool isGenerated(String path) =>
    path.endsWith('.g.dart') ||
    path.endsWith('.freezed.dart') ||
    RegExp(r'^lib/l10n/app_localizations(_\w+)?\.dart$').hasMatch(path);

/// Screens and widgets: the only files with a line limit.
bool isUiFile(String path) =>
    path.startsWith('lib/') &&
    !isGenerated(path) &&
    (path.endsWith('_screen.dart') ||
        path.endsWith('_widget.dart') ||
        path.contains('/widgets/') ||
        path.startsWith('lib/game/'));

/// Files that must declare at most one class (tests may keep fakes inline).
bool isOneClassFile(String path) =>
    (path.startsWith('lib/') || path.startsWith('tools/')) &&
    !isGenerated(path);

final _classDeclaration = RegExp(
  r'^(?:(?:abstract|base|final|interface|sealed|mixin)\s+)*class\s+(\w+)(.*)$',
  multiLine: true,
);

/// Names of the top-level classes in [source] that count toward the
/// one-class-per-file rule: a private `State` subclass rides along with its
/// widget and is left out.
List<String> countedClassesOf(String source) => [
  for (final m in _classDeclaration.allMatches(source))
    if (!(m.group(1)!.startsWith('_') &&
        m.group(2)!.contains('extends State<')))
      m.group(1)!,
];

final _directive = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

/// URIs of all `import` / `export` directives in [source].
List<String> directivesOf(String source) =>
    _directive.allMatches(source).map((m) => m.group(1)!).toList();

/// Resolves [uri] imported from the file at [path] to a repo-relative path,
/// or returns `null` for `dart:` and third-party packages.
String? resolveToRepoPath(String path, String uri) {
  if (uri.startsWith('package:busloop/')) {
    return 'lib/${uri.substring('package:busloop/'.length)}';
  }
  if (uri.contains(':')) return null;
  final resolved = Uri.parse(path).resolve(uri).path;
  return resolved.startsWith('/') ? resolved.substring(1) : resolved;
}

/// Checks one file. [path] is repo-relative and uses `/`.
List<Violation> checkFile(String path, String source) {
  final violations = <Violation>[];
  final lines = source.isEmpty ? 0 : source.trimRight().split('\n').length;
  if (isUiFile(path) && lines > maxUiFileLines) {
    violations.add(
      Violation(
        path,
        '$lines lines, max is $maxUiFileLines for UI files: '
        'extract child widgets',
      ),
    );
  }
  final classes = isOneClassFile(path) ? countedClassesOf(source) : const [];
  if (classes.length > 1) {
    violations.add(
      Violation(
        path,
        '${classes.length} classes (${classes.join(', ')}): '
        'one class per file',
      ),
    );
  }
  for (final uri in directivesOf(source)) {
    final problem = _importProblem(path, uri);
    if (problem != null) violations.add(Violation(path, problem));
  }
  if (path.startsWith('lib/engine/')) {
    for (final problem in determinismProblemsOf(source)) {
      violations.add(Violation(path, problem));
    }
  }
  final wallet = walletProblemOf(path, source);
  if (wallet != null) violations.add(Violation(path, wallet));
  return violations;
}

/// The files of lib/ that may save the inventory: the wallet, and the
/// stores it saves through.
bool savesInventory(String path) =>
    path == 'lib/economy/wallet.dart' || path.startsWith('lib/data/');

final _saveInventory = RegExp(r'\bsaveInventory\s*\(');

/// A file of lib/ saving the inventory past the wallet (two changes at
/// once could overwrite each other). Comments and strings are ignored.
String? walletProblemOf(String path, String source) {
  if (!path.startsWith('lib/') || savesInventory(path)) return null;
  final code = source.replaceAll(_comment, ' ').replaceAll(_string, "''");
  if (!_saveInventory.hasMatch(code)) return null;
  return 'calls saveInventory: change coins and boosters through the Wallet';
}

final _comment = RegExp(r'//[^\n]*|/\*[\s\S]*?\*/');
final _string = RegExp(
  r'"(?:[^"\\\n]|\\.)*"'
  '|'
  r"'(?:[^'\\\n]|\\.)*'",
);
final _double = RegExp(r'\bdouble\b|\.toDouble\(\)');
final _division = RegExp(r'(?<![~/*])/(?![/*])');

/// Code that would make the engine differ between devices (roadmap 3.4).
/// Comments and string literals are ignored.
List<String> determinismProblemsOf(String source) {
  final code = source.replaceAll(_comment, ' ').replaceAll(_string, "''");
  return [
    if (directivesOf(source).contains('dart:math'))
      "imports 'dart:math': use lib/engine/math/ (own RNG, integer math)",
    if (_double.hasMatch(code))
      'uses double: lib/engine/ works in fixed-point integers',
    if (_division.hasMatch(code))
      "uses '/' (double division): use '~/' on integers",
  ];
}

String? _importProblem(String path, String uri) {
  final inEngine = path.startsWith('lib/engine/');
  final inTools = path.startsWith('tools/');
  if (!inEngine && !inTools) return null;

  if (inEngine &&
      (uri.startsWith('package:flutter') ||
          uri.startsWith('package:flame') ||
          uri == 'dart:ui')) {
    return "imports '$uri': lib/engine/ must be pure Dart";
  }
  final target = resolveToRepoPath(path, uri);
  if (target == null) return null;
  if (target.startsWith('lib/') && !target.startsWith('lib/engine/')) {
    final who = inEngine ? 'lib/engine/' : 'tools/';
    return "imports '$uri': $who may only use lib/engine/ from the app";
  }
  return null;
}

/// Checks every Dart file under [scannedRoots] in [repoRoot].
List<Violation> checkRepo(Directory repoRoot) {
  final violations = <Violation>[];
  for (final root in scannedRoots) {
    final dir = Directory('${repoRoot.path}/$root');
    if (!dir.existsSync()) continue;
    final files = dir
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    for (final file in files) {
      final path = file.path
          .substring(repoRoot.path.length + 1)
          .replaceAll(r'\', '/');
      violations.addAll(checkFile(path, file.readAsStringSync()));
    }
  }
  return violations;
}

void main() {
  final violations = checkRepo(Directory.current);
  if (violations.isEmpty) {
    stdout.writeln('Conventions OK.');
    return;
  }
  violations.forEach(stderr.writeln);
  stderr.writeln('${violations.length} convention violation(s).');
  exitCode = 1;
}
