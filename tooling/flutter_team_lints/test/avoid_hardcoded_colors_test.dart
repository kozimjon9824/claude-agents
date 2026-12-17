import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:flutter_team_lints/src/rules/avoid_hardcoded_colors.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'stubs.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidHardcodedColorsTest);
  });
}

@reflectiveTest
class AvoidHardcodedColorsTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = AvoidHardcodedColors();
    super.setUp();
  }

  Future<void> test_colorConstructor() async {
    final code = '''$stubs
const c = Color(0xFF00AA00);
''';
    await assertDiagnostics(code, [lint(code.indexOf('Color(0xFF00AA00)'), 17)]);
  }

  Future<void> test_materialColors() async {
    final code = '''$stubs
final c = Colors.red;
''';
    await assertDiagnostics(code, [lint(code.indexOf('Colors.red'), 10)]);
  }

  Future<void> test_transparent_ok() async {
    await assertNoDiagnostics('''$stubs
final c = Colors.transparent;
''');
  }
}
