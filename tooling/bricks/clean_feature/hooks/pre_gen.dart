import 'dart:io';

import 'package:mason/mason.dart';

/// Reads the app's package name from pubspec.yaml so tests can use
/// `package:` imports (relative imports from test/ into lib/ create
/// duplicate types).
void run(HookContext context) {
  final pubspec = File('pubspec.yaml');
  if (!pubspec.existsSync()) {
    context.logger.err('Run mason make from the Flutter app root (no pubspec.yaml here).');
    exit(1);
  }
  final match = RegExp(r'^name:\s*([A-Za-z0-9_]+)', multiLine: true)
      .firstMatch(pubspec.readAsStringSync());
  if (match == null) {
    context.logger.err('Could not read the package name from pubspec.yaml.');
    exit(1);
  }
  context.vars = {...context.vars, 'package': match.group(1)};

  for (final core in ['lib/core/error/failures.dart', 'lib/core/usecase/usecase.dart', 'lib/core/di/injection_container.dart']) {
    if (!File(core).existsSync()) {
      context.logger.warn('$core not found — the generated code expects it (Failure/ServerFailure, UseCase/NoParams, sl).');
    }
  }
}
