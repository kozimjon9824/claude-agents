import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:flutter_team_lints/src/rules/ui_file_too_long.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(UiFileTooLongTest);
    defineReflectiveTests(UiFileTooLongNonUiTest);
  });
}

String _lines(int n) => List.filled(n, '// line').join('\n');

@reflectiveTest
class UiFileTooLongTest extends AnalysisRuleTest {
  @override
  String get testFilePath =>
      '$testPackageLibPath/features/cards/presentation/pages/cards_page.dart';

  @override
  void setUp() {
    rule = UiFileTooLong();
    super.setUp();
  }

  Future<void> test_tooLong() async {
    final code = '${_lines(260)}\nclass A {}\n';
    await assertDiagnostics(code, [lint(code.indexOf('class'), 5)]);
  }

  Future<void> test_short_ok() async {
    await assertNoDiagnostics('${_lines(100)}\nclass A {}\n');
  }
}

@reflectiveTest
class UiFileTooLongNonUiTest extends AnalysisRuleTest {
  // Default test file: lib/test.dart — not a UI file.
  @override
  void setUp() {
    rule = UiFileTooLong();
    super.setUp();
  }

  Future<void> test_longNonUiFile_ok() async {
    await assertNoDiagnostics('${_lines(400)}\nclass A {}\n');
  }
}
