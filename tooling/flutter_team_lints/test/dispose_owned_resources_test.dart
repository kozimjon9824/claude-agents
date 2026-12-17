import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:flutter_team_lints/src/rules/dispose_owned_resources.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'stubs.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(DisposeOwnedResourcesTest);
  });
}

@reflectiveTest
class DisposeOwnedResourcesTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = DisposeOwnedResources();
    super.setUp();
  }

  Future<void> test_controllerNotDisposed() async {
    final code = '''$stubs
class W extends StatefulWidget {}
class _S extends State<W> {
  final _search = TextEditingController();
  final _focus = FocusNode();
  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }
}
''';
    await assertDiagnostics(code, [lint(code.indexOf('_search ='), 7)]);
  }

  Future<void> test_subscriptionInCubitNotCancelled() async {
    final code = '''$stubs
class C extends Cubit<int> {
  C() : super(0);
  StreamSubscription<int>? _sub;
}
''';
    await assertDiagnostics(code, [lint(code.indexOf('_sub;'), 4)]);
  }

  Future<void> test_released_ok() async {
    await assertNoDiagnostics('''$stubs
class W extends StatefulWidget {}
class _S extends State<W> {
  late final TextEditingController _c;
  StreamSubscription<int>? _sub;
  @override
  void dispose() {
    _c.dispose();
    _sub?.cancel();
    super.dispose();
  }
}
''');
  }

  Future<void> test_notAStateOrCubit_ok() async {
    await assertNoDiagnostics('''$stubs
class Holder {
  final c = TextEditingController();
}
''');
  }
}
