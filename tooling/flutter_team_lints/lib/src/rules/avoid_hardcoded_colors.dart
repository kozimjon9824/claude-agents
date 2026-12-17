import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import '../utils.dart';

/// Colors come from the theme (ColorScheme / the project's color tokens),
/// so light/dark and rebranding work from one place.
class AvoidHardcodedColors extends AnalysisRule {
  static const LintCode code = LintCode(
    'avoid_hardcoded_colors',
    'Hard-coded color.',
    correctionMessage:
        "Use Theme.of(context).colorScheme or the project's color tokens.",
  );

  AvoidHardcodedColors()
      : super(
          name: 'avoid_hardcoded_colors',
          description: 'Colors must come from the theme or color tokens.',
        );

  /// Files that are allowed to define colors (path inside lib/).
  static final themeFile = RegExp(
    r'(theme|color|colour|palette|design_system|tokens)',
    caseSensitive: false,
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);
    registry.addInstanceCreationExpression(this, visitor);
    registry.addPrefixedIdentifier(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AnalysisRule rule;
  final RuleContext context;

  static const _colorTypes = {'Color', 'MaterialColor', 'MaterialAccentColor'};
  static const _allowed = {'transparent'};

  bool get _applies =>
      isHandWrittenLib(context) &&
      !AvoidHardcodedColors.themeFile
          .hasMatch(currentPath(context).split('/lib/').last);

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    if (typeName(node.staticType) == 'Color' && _applies) {
      rule.reportAtNode(node);
    }
  }

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    if (node.prefix.name != 'Colors' || !_applies) return;
    if (_allowed.contains(node.identifier.name)) return;
    if (_colorTypes.contains(typeName(node.staticType))) {
      rule.reportAtNode(node);
    }
  }
}
