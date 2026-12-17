import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import '../utils.dart';

/// SharedPreferences is a plain file. Tokens, PINs, passwords, OTPs and card
/// data belong in secure storage (Keychain / Android Keystore).
class AvoidSecretsInSharedPreferences extends AnalysisRule {
  static const LintCode code = LintCode(
    'avoid_secrets_in_shared_preferences',
    "'{0}' looks like a secret and is written to SharedPreferences.",
    correctionMessage:
        'Store it in secure storage (e.g. flutter_secure_storage) and clear it on logout.',
  );

  AvoidSecretsInSharedPreferences()
      : super(
          name: 'avoid_secrets_in_shared_preferences',
          description: 'Secrets are not stored in SharedPreferences.',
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

  static const _setters = {
    'setString',
    'setStringList',
    'setInt',
    'setBool',
    'setDouble',
  };
  static const _prefsTypes = {
    'SharedPreferences',
    'SharedPreferencesAsync',
    'SharedPreferencesWithCache',
  };

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (!_setters.contains(node.methodName.name)) return;
    if (!isHandWrittenLib(context)) return;
    if (!isTypeNamed(node.realTarget?.staticType, _prefsTypes)) return;
    final args = node.argumentList.arguments;
    if (args.isEmpty) return;
    final key = args.first.argumentExpression;
    final raw = literalText(key) ?? key.toSource();
    if (looksSecret(raw)) rule.reportAtNode(key, arguments: [raw]);
  }
}

final _secret = RegExp(
  r'(^|_)(token|tokens|pin|pincode|pin_code|password|passwd|passcode|secret|session|otp|cvv|cvc|pan|card_number)(_|$)',
);

/// `accessToken`, `user_pin`, `KEY_PASSWORD` → true; `isPinned`, `spinner` → false.
bool looksSecret(String key) {
  final snake = key
      .replaceAllMapped(RegExp('([a-z0-9])([A-Z])'), (m) => '${m[1]}_${m[2]}')
      .toLowerCase()
      .replaceAll(RegExp('[^a-z0-9]+'), '_');
  return _secret.hasMatch(snake);
}
