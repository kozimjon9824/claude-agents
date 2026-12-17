import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:flutter_team_lints/src/rules/avoid_secrets_in_shared_preferences.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'stubs.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidSecretsInSharedPreferencesTest);
  });

  test('looksSecret', () {
    expect(looksSecret('accessToken'), isTrue);
    expect(looksSecret('user_pin'), isTrue);
    expect(looksSecret('KEY_PASSWORD'), isTrue);
    expect(looksSecret('isPinned'), isFalse);
    expect(looksSecret('theme_mode'), isFalse);
  });
}

@reflectiveTest
class AvoidSecretsInSharedPreferencesTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = AvoidSecretsInSharedPreferences();
    super.setUp();
  }

  Future<void> test_tokenKey() async {
    final code = '''$stubs
f(SharedPreferences p, String t) => p.setString('access_token', t);
''';
    await assertDiagnostics(code, [lint(code.indexOf("'access_token'"), 14)]);
  }

  Future<void> test_constantKey() async {
    final code = '''$stubs
const kRefreshToken = 'rt';
f(SharedPreferences p, String t) => p.setString(kRefreshToken, t);
''';
    await assertDiagnostics(code, [lint(code.lastIndexOf('kRefreshToken'), 13)]);
  }

  Future<void> test_harmlessKey_ok() async {
    await assertNoDiagnostics('''$stubs
f(SharedPreferences p) => p.setBool('onboarding_seen', true);
''');
  }
}
