import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';

import '../utils.dart';

/// Controllers, focus nodes, subscriptions, timers and stream controllers
/// created by a State or a Cubit must be released in dispose()/close(),
/// or they leak memory and keep firing after the screen is gone.
class DisposeOwnedResources extends AnalysisRule {
  static const LintCode code = LintCode(
    'dispose_owned_resources',
    "'{0}' is never released; call {0}.{1}() in {2}().",
    correctionMessage:
        'Release it in dispose() (State) or close() (Cubit/Bloc). If it is owned elsewhere, pass it in through the constructor.',
  );

  DisposeOwnedResources()
      : super(
          name: 'dispose_owned_resources',
          description:
              'Owned controllers, subscriptions and timers are released.',
        );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addFieldDeclaration(this, _Visitor(this, context));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AnalysisRule rule;
  final RuleContext context;

  static const _needsCancel = {'StreamSubscription', 'Timer'};
  static const _needsClose = {'StreamController'};
  static const _needsDispose = {
    // TextEditingController, ScrollController, FocusNode, PageController,
    // TabController, ValueNotifier… all extend ChangeNotifier.
    'ChangeNotifier',
    'AnimationController',
    'VideoPlayerController',
  };

  @override
  void visitFieldDeclaration(FieldDeclaration node) {
    if (node.isStatic || !isHandWrittenLib(context)) return;
    final cls = enclosingClass(node);
    if (cls == null) return;
    final String releaseIn;
    if (classExtends(cls, const {'State'})) {
      releaseIn = 'dispose';
    } else if (classExtends(cls, const {'BlocBase'})) {
      releaseIn = 'close';
    } else {
      return;
    }
    final classSource = cls.toSource();

    for (final variable in node.fields.variables) {
      final DartType? type =
          node.fields.type?.type ?? variable.initializer?.staticType;
      final String method;
      if (isTypeNamed(type, _needsCancel)) {
        method = 'cancel';
      } else if (isTypeNamed(type, _needsClose)) {
        method = 'close';
      } else if (isTypeNamed(type, _needsDispose)) {
        method = 'dispose';
      } else {
        continue;
      }

      final name = RegExp.escape(variable.name.lexeme);
      // Owned elsewhere: set from a constructor parameter.
      if (RegExp('this\\.$name\\s*[,)}=]').hasMatch(classSource)) continue;
      final released = RegExp(
        '\\b$name\\s*[?!]?\\s*\\.\\.?\\s*(dispose|cancel|close)\\s*\\(',
      ).hasMatch(classSource);
      if (!released) {
        rule.reportAtToken(
          variable.name,
          arguments: [variable.name.lexeme, method, releaseIn],
        );
      }
    }
  }
}
