import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';

import 'src/rules/avoid_emit_after_await_without_is_closed.dart';
import 'src/rules/avoid_hardcoded_colors.dart';
import 'src/rules/avoid_hardcoded_ui_strings.dart';
import 'src/rules/avoid_secrets_in_shared_preferences.dart';
import 'src/rules/dispose_owned_resources.dart';
import 'src/rules/ui_file_too_long.dart';

/// Entry point the analysis server looks for.
final plugin = FlutterTeamLintsPlugin();

class FlutterTeamLintsPlugin extends Plugin {
  @override
  String get name => 'flutter_team_lints';

  @override
  void register(PluginRegistry registry) {
    // Lint rules are off until enabled under `plugins: flutter_team_lints: diagnostics:`.
    registry.registerLintRule(AvoidHardcodedUiStrings());
    registry.registerLintRule(AvoidHardcodedColors());
    registry.registerLintRule(UiFileTooLong());
    // Warnings are on by default: these are crashes, leaks and security issues.
    registry.registerWarningRule(AvoidEmitAfterAwaitWithoutIsClosed());
    registry.registerWarningRule(DisposeOwnedResources());
    registry.registerWarningRule(AvoidSecretsInSharedPreferences());
  }
}
