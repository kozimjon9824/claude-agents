import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import '../utils.dart';

/// Pages, sheets and widgets stay small; big ones are split into
/// widgets in `presentation/widgets/`.
class UiFileTooLong extends AnalysisRule {
  static const int maxLines = 250;

  static const LintCode code = LintCode(
    'ui_file_too_long',
    'This UI file has {0} lines (limit $maxLines).',
    correctionMessage:
        'Move sections into widgets under presentation/widgets/ (flutter-refactorer can do it).',
  );

  UiFileTooLong()
      : super(
          name: 'ui_file_too_long',
          description: 'UI files must not exceed $maxLines lines.',
        );

  static final uiFile = RegExp(
    r'(/presentation/|_(page|screen|view|widget|sheet|dialog)\.dart$)',
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addCompilationUnit(this, _Visitor(this, context));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AnalysisRule rule;
  final RuleContext context;

  @override
  void visitCompilationUnit(CompilationUnit node) {
    if (!isHandWrittenLib(context)) return;
    if (!UiFileTooLong.uiFile.hasMatch(currentPath(context))) return;
    final lines = node.lineInfo.lineCount;
    if (lines > UiFileTooLong.maxLines) {
      rule.reportAtToken(node.beginToken, arguments: [lines]);
    }
  }
}
