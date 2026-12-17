import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import '../utils.dart';

/// User-visible text must come from translation keys (`'feature.key'.tr()`),
/// not string literals, so uz/ru/en stay in sync.
class AvoidHardcodedUiStrings extends AnalysisRule {
  static const LintCode code = LintCode(
    'avoid_hardcoded_ui_strings',
    "User-visible text '{0}' is hard-coded.",
    correctionMessage:
        "Add a translation key to every locale file and use it, e.g. 'feature.title'.tr().",
  );

  AvoidHardcodedUiStrings()
      : super(
          name: 'avoid_hardcoded_ui_strings',
          description: 'User-visible strings must use translation keys.',
        );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    if (!isHandWrittenLib(context)) return;
    registry.addInstanceCreationExpression(this, _Visitor(this));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final AnalysisRule rule;

  /// Class name → named arguments that hold user-visible text.
  /// `''` means the first positional argument.
  static const _textArguments = <String, Set<String>>{
    'Text': {''},
    'SelectableText': {''},
    'TextSpan': {'text'},
    'Tooltip': {'message'},
    'Semantics': {'label', 'hint'},
    'InputDecoration': {
      'hintText',
      'labelText',
      'helperText',
      'errorText',
      'counterText',
      'prefixText',
      'suffixText',
    },
  };

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final names = _textArguments[typeName(node.staticType)];
    if (names == null) return;
    final args = node.argumentList.arguments;
    for (final arg in args) {
      Expression? value;
      if (arg is NamedExpression) {
        if (names.contains(arg.name.label.name)) value = arg.expression;
      } else if (names.contains('') && identical(arg, args.first)) {
        value = arg;
      }
      if (value == null) continue;
      final text = literalText(value);
      if (text != null && hasLetters(text)) {
        final preview = text.length > 30 ? '${text.substring(0, 30)}…' : text;
        rule.reportAtNode(value, arguments: [preview]);
      }
    }
  }
}
