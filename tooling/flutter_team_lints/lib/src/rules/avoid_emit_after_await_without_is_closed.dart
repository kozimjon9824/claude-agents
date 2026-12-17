import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import '../utils.dart';

/// A Cubit that emits after an `await` crashes with
/// "Cannot emit new states after calling close" when the user leaves
/// the screen before the request finishes.
class AvoidEmitAfterAwaitWithoutIsClosed extends AnalysisRule {
  static const LintCode code = LintCode(
    'avoid_emit_after_await_without_is_closed',
    'emit() after an await without checking isClosed.',
    correctionMessage: "Add 'if (isClosed) return;' after the await.",
  );

  AvoidEmitAfterAwaitWithoutIsClosed()
      : super(
          name: 'avoid_emit_after_await_without_is_closed',
          description: 'Cubits check isClosed between an await and emit().',
        );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addMethodInvocation(this, _Visitor(this, context));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AnalysisRule rule;
  final RuleContext context;

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.methodName.name != 'emit' || node.target != null) return;
    if (!classExtends(enclosingClass(node), const {'Cubit'})) return;
    if (!isHandWrittenLib(context)) return;

    // The async function this emit belongs to. Closures in between
    // (e.g. `result.fold((f) => emit(...), ...)`) run after its awaits.
    FunctionBody? body;
    for (AstNode? p = node.parent; p != null; p = p.parent) {
      if (p is FunctionBody && p.isAsynchronous) {
        body = p;
        break;
      }
      if (p is ClassMember) break;
    }
    if (body == null) return;

    final collector = _AwaitCollector();
    body.accept(collector);

    int? lastAwaitEnd;
    for (final a in collector.awaits) {
      // `emit(await load())`: nothing can check isClosed in between.
      if (a.offset >= node.argumentList.offset && a.end <= node.end) {
        rule.reportAtNode(node.methodName);
        return;
      }
      if (a.end <= node.offset &&
          (lastAwaitEnd == null || a.end > lastAwaitEnd)) {
        lastAwaitEnd = a.end;
      }
    }
    if (lastAwaitEnd == null) return;

    final end = lastAwaitEnd;
    final checked =
        collector.isClosedOffsets.any((o) => o > end && o < node.offset);
    if (!checked) rule.reportAtNode(node.methodName);
  }
}

class _AwaitCollector extends RecursiveAstVisitor<void> {
  final awaits = <AwaitExpression>[];
  final isClosedOffsets = <int>[];

  @override
  void visitAwaitExpression(AwaitExpression node) {
    awaits.add(node);
    super.visitAwaitExpression(node);
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (node.name == 'isClosed') isClosedOffsets.add(node.offset);
    super.visitSimpleIdentifier(node);
  }
}
