import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/type.dart';

const _generatedSuffixes = [
  '.g.dart',
  '.freezed.dart',
  '.gr.dart',
  '.config.dart',
  '.mocks.dart',
];

/// Path of the file being analyzed, with `/` separators.
String currentPath(RuleContext context) =>
    (context.currentUnit?.file.path ?? context.definingUnit.file.path)
        .replaceAll(r'\', '/');

/// App source the team writes by hand: under lib/, not generated.
bool isHandWrittenLib(RuleContext context) {
  if (!context.isInLibDir) return false;
  final path = currentPath(context);
  return !_generatedSuffixes.any(path.endsWith);
}

String? typeName(DartType? type) =>
    type is InterfaceType ? type.element.name : null;

/// True if [type] is, or extends/implements, a class with one of [names].
bool isTypeNamed(DartType? type, Set<String> names) {
  if (type is! InterfaceType) return false;
  if (names.contains(type.element.name)) return true;
  return type.element.allSupertypes.any((s) => names.contains(s.element.name));
}

/// The class whose body contains [node], if any.
ClassDeclaration? enclosingClass(AstNode node) =>
    node.thisOrAncestorOfType<ClassDeclaration>();

/// True if [cls] extends a class with one of [names] (directly or indirectly).
bool classExtends(ClassDeclaration? cls, Set<String> names) =>
    isTypeNamed(cls?.extendsClause?.superclass.type, names);

final _letter = RegExp(r'\p{L}', unicode: true);

/// Literal text of a string expression, ignoring interpolated values.
/// Null when [e] is not a string literal (e.g. `'key'.tr()`, a variable).
String? literalText(Expression e) {
  final expr = e.unParenthesized;
  if (expr is SimpleStringLiteral) return expr.value;
  if (expr is StringInterpolation) {
    return expr.elements
        .whereType<InterpolationString>()
        .map((s) => s.value)
        .join();
  }
  if (expr is AdjacentStrings) {
    final parts = expr.strings.map(literalText).toList();
    return parts.contains(null) ? null : parts.join();
  }
  return null;
}

bool hasLetters(String text) => _letter.hasMatch(text);
