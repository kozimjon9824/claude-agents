import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:flutter_team_lints/src/rules/avoid_hardcoded_ui_strings.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'stubs.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidHardcodedUiStringsTest);
  });
}

@reflectiveTest
class AvoidHardcodedUiStringsTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = AvoidHardcodedUiStrings();
    super.setUp();
  }

  Future<void> test_literalInText() async {
    final code = '''$stubs
f() => Text('Kartalar');
''';
    await assertDiagnostics(code, [lint(code.indexOf("'Kartalar'"), 10)]);
  }

  Future<void> test_interpolationWithWords() async {
    final code = '''$stubs
f(String n) => Text('Salom, \$n');
''';
    final start = code.indexOf("'Salom");
    await assertDiagnostics(code, [lint(start, code.indexOf(')', start) - start)]);
  }

  Future<void> test_inputDecorationHint() async {
    final code = '''$stubs
f() => InputDecoration(hintText: 'Telefon raqami');
''';
    await assertDiagnostics(code, [lint(code.indexOf("'Telefon raqami'"), 16)]);
  }

  Future<void> test_translationKey_ok() async {
    await assertNoDiagnostics('''$stubs
f() => Text('cards.title'.tr());
''');
  }

  Future<void> test_variableOrSymbols_ok() async {
    await assertNoDiagnostics('''$stubs
f(String name, int n) => [Text(name), Text('\$n %'), Text(' • ')];
''');
  }
}
