import 'dart:io';

import 'package:test/test.dart';

import '../../tools/check_conventions.dart';

String linesOf(int count) => List.filled(count, '// line').join('\n');

void main() {
  group('file length', () {
    test('UI files: 300 lines is fine, 301 is not', () {
      for (final path in [
        'lib/screens/home/home_screen.dart',
        'lib/screens/play/depot_widget.dart',
        'lib/widgets/pixel_button.dart',
        'lib/screens/play/widgets/booster_bar.dart',
        'lib/game/arena_game.dart',
        'lib/game/components/bus_component.dart',
      ]) {
        expect(checkFile(path, linesOf(300)), isEmpty, reason: path);
        expect(checkFile(path, linesOf(301)), hasLength(1), reason: path);
      }
    });

    test('logic files have no line limit', () {
      for (final path in [
        'lib/engine/solver/solver.dart',
        'lib/screens/play/play_cubit.dart',
        'lib/data/progress_repository.dart',
        'tools/build_seeds.dart',
        'test/engine/solver_test.dart',
        'test/widgets/pixel_button_test.dart',
      ]) {
        expect(checkFile(path, linesOf(1000)), isEmpty, reason: path);
      }
    });

    test('generated files are exempt', () {
      for (final path in [
        'lib/l10n/app_localizations.dart',
        'lib/l10n/app_localizations_vi.dart',
        'lib/widgets/depot_widget.g.dart',
      ]) {
        expect(checkFile(path, linesOf(500)), isEmpty, reason: path);
      }
    });
  });

  group('one class per file', () {
    const two = 'class A {}\n\nfinal class B extends A {}\n';

    test('lib/ and tools/ allow one class, not two', () {
      for (final path in ['lib/data/a.dart', 'tools/a.dart']) {
        expect(checkFile(path, 'class A {}\n'), isEmpty, reason: path);
        expect(checkFile(path, two), hasLength(1), reason: path);
      }
    });

    test('counts every class modifier', () {
      const source =
          'abstract interface class A {}\n'
          'sealed class B {}\n'
          'base class C {}\n'
          'mixin class D {}\n'
          'abstract final class E {}\n';
      expect(countedClassesOf(source), ['A', 'B', 'C', 'D', 'E']);
    });

    test('a private State class rides along with its widget', () {
      const source =
          'class DepotWidget extends StatefulWidget {}\n\n'
          'class _DepotWidgetState extends State<DepotWidget>\n'
          '    with TickerProviderStateMixin {}\n';
      expect(checkFile('lib/screens/depot_widget.dart', source), isEmpty);
    });

    test('other private classes still count', () {
      const source =
          'class DashboardTab extends StatelessWidget {}\n\n'
          'class _Header extends StatelessWidget {}\n';
      expect(checkFile('lib/screens/dashboard_tab.dart', source), hasLength(1));
    });

    test('enums, extensions, nested text and tests do not count', () {
      const source =
          'class A {\n  // class B {}\n}\n\n'
          'enum C { x }\n\nextension D on A {}\n';
      expect(checkFile('lib/a.dart', source), isEmpty);
      expect(checkFile('test/a_test.dart', two), isEmpty);
      expect(checkFile('lib/l10n/app_localizations.dart', two), isEmpty);
    });
  });

  group('lib/engine/ is pure Dart', () {
    List<Violation> check(String import) =>
        checkFile('lib/engine/solver/solver.dart', "import '$import';\n");

    test('rejects Flutter, Flame and dart:ui', () {
      expect(check('package:flutter/material.dart'), hasLength(1));
      expect(check('package:flutter_bloc/flutter_bloc.dart'), hasLength(1));
      expect(check('package:flame/components.dart'), hasLength(1));
      expect(check('dart:ui'), hasLength(1));
    });

    test('rejects app code outside lib/engine/', () {
      expect(check('package:busloop/core/app_theme.dart'), hasLength(1));
      expect(check('../../core/app_theme.dart'), hasLength(1));
    });

    test('allows Dart SDK, pure packages and engine code', () {
      expect(check('dart:collection'), isEmpty);
      expect(check('package:collection/collection.dart'), isEmpty);
      expect(check('package:busloop/engine/model/bus.dart'), isEmpty);
      expect(check('../model/bus.dart'), isEmpty);
    });
  });

  group('lib/engine/ is deterministic', () {
    List<Violation> check(String source) =>
        checkFile('lib/engine/simulation/world.dart', source);

    test('rejects dart:math', () {
      expect(check("import 'dart:math';\n"), hasLength(1));
      expect(check("import 'dart:math' as math;\n"), hasLength(1));
    });

    test('rejects double', () {
      expect(check('double speed = 0;\n'), hasLength(1));
      expect(check('final s = ticks.toDouble();\n'), hasLength(1));
    });

    test("rejects '/' division but allows '~/'", () {
      expect(check('final a = b / c;\n'), hasLength(1));
      expect(check('a /= 2;\n'), hasLength(1));
      expect(check('final a = b ~/ c;\n'), isEmpty);
      expect(check('a ~/= 2;\n'), isEmpty);
    });

    test('ignores comments and strings', () {
      const source =
          '// a double / b\n'
          '/* double */\n'
          "/// Speed in tiles / second, never a double.\n"
          "const unit = 'tiles/s';\n"
          'const path = "a/b double";\n'
          "import 'package:busloop/engine/math/rng.dart';\n";
      expect(check(source), isEmpty);
    });

    test('only applies to lib/engine/', () {
      const source = "import 'dart:math';\nfinal double a = 1 / 2;\n";
      expect(checkFile('lib/game/arena_game.dart', source), isEmpty);
      expect(checkFile('tools/build_seeds.dart', source), isEmpty);
      expect(checkFile('test/engine/world_test.dart', source), isEmpty);
    });
  });

  test('tools/ may only use lib/engine/ from the app', () {
    List<Violation> check(String import) =>
        checkFile('tools/build_seeds.dart', "import '$import';\n");
    expect(check('package:busloop/engine/generator/generator.dart'), isEmpty);
    expect(check('../lib/engine/model/bus.dart'), isEmpty);
    expect(
      check('package:busloop/screens/home/home_screen.dart'),
      hasLength(1),
    );
    expect(check('../lib/core/app_theme.dart'), hasLength(1));
  });

  test('UI code may import anything', () {
    expect(
      checkFile(
        'lib/screens/home/home_screen.dart',
        "import 'package:flutter/material.dart';\n",
      ),
      isEmpty,
    );
  });

  group('inventory saved only by the wallet', () {
    const call = 'await store.saveInventory(inventory);\n';

    test('the wallet and the stores may save it', () {
      expect(checkFile('lib/economy/wallet.dart', call), isEmpty);
      expect(checkFile('lib/data/hive_game_store.dart', call), isEmpty);
    });

    test('anything else in lib/ may not', () {
      expect(checkFile('lib/economy/coin_shop.dart', call), hasLength(1));
      expect(checkFile('lib/screens/play/play_cubit.dart', call), hasLength(1));
    });

    test('tests, comments and strings are not counted', () {
      expect(checkFile('test/data/store_test.dart', call), isEmpty);
      expect(
        checkFile('lib/economy/coin_shop.dart', '// saveInventory(x)\n'),
        isEmpty,
      );
    });
  });

  test('the repository itself follows the conventions', () {
    expect(checkRepo(Directory.current), isEmpty);
  });
}
