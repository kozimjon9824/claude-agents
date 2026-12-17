import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:flutter_team_lints/src/rules/avoid_emit_after_await_without_is_closed.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'stubs.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidEmitAfterAwaitWithoutIsClosedTest);
  });
}

@reflectiveTest
class AvoidEmitAfterAwaitWithoutIsClosedTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = AvoidEmitAfterAwaitWithoutIsClosed();
    super.setUp();
  }

  Future<void> test_emitAfterAwait() async {
    final code = '''$stubs
class C extends Cubit<int> {
  C() : super(0);
  Future<void> load() async {
    emit(1);
    final v = await Future.value(2);
    emit(v);
  }
}
''';
    await assertDiagnostics(code, [lint(code.lastIndexOf('emit(v)'), 4)]);
  }

  Future<void> test_emitInsideFoldAfterAwait() async {
    final code = '''$stubs
class C extends Cubit<int> {
  C() : super(0);
  Future<void> load() async {
    final v = await Future.value([1]);
    v.forEach((x) => emit(x));
  }
}
''';
    await assertDiagnostics(code, [lint(code.indexOf('emit(x)'), 4)]);
  }

  Future<void> test_isClosedChecked_ok() async {
    await assertNoDiagnostics('''$stubs
class C extends Cubit<int> {
  C() : super(0);
  Future<void> load() async {
    emit(1);
    final v = await Future.value(2);
    if (isClosed) return;
    emit(v);
  }
}
''');
  }

  Future<void> test_emitBeforeAwait_ok() async {
    await assertNoDiagnostics('''$stubs
class C extends Cubit<int> {
  C() : super(0);
  Future<void> load() async {
    emit(1);
    await Future.value(2);
  }
}
''');
  }
}
