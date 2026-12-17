import 'package:mason/mason.dart';

String _snake(String s) => s
    .replaceAllMapped(RegExp('([a-z0-9])([A-Z])'), (m) => '${m[1]}_${m[2]}')
    .replaceAll(RegExp(r'[\s-]+'), '_')
    .toLowerCase();

String _pascal(String s) => _snake(s)
    .split('_')
    .where((p) => p.isNotEmpty)
    .map((p) => p[0].toUpperCase() + p.substring(1))
    .join();

void run(HookContext context) {
  final name = _snake(context.vars['name'] as String);
  final pascal = _pascal(context.vars['name'] as String);
  context.logger
    ..info('')
    ..success('Feature "$name" generated. Next:')
    ..info('  1. Register it in lib/core/di/injection_container.dart:')
    ..info("       import '../../features/$name/${name}_di.dart';")
    ..info('       register${pascal}Feature(sl);')
    ..info('  2. Add translation keys to every locale file (l10n-sync can do it):')
    ..info('       $name.title, $name.empty, common.error, common.retry')
    ..info('  3. Fill the entity/model fields (TODO(api)) and the tile UI (TODO(ui)).')
    ..info('  4. dart run build_runner build --delete-conflicting-outputs')
    ..info('  5. flutter test test/features/$name');
}
