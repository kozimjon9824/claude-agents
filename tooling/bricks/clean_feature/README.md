# clean_feature brick

Generates a complete feature in the team's stack in a second, so agents and people only write the logic:

```
lib/features/<name>/
  data/datasources/<name>_remote_data_source.dart   Retrofit, GET <path>
  data/models/<entity>_model.dart                   json_serializable, extends the entity
  data/repositories/<name>_repository_impl.dart      DioException → ServerFailure, Either
  domain/entities/<entity>_entity.dart               Equatable
  domain/repositories/<name>_repository.dart
  domain/usecases/get_<name>_usecase.dart            UseCase<List<Entity>, NoParams>
  presentation/cubit/<name>_state.dart               Freezed sealed: initial/loading/loaded/error
  presentation/cubit/<name>_cubit.dart               load() with the isClosed check
  presentation/pages/<name>_page.dart                BlocProvider + switch on state, keys for tests, l10n keys
  presentation/widgets/<entity>_tile.dart
  <name>_di.dart                                     register<Name>Feature(GetIt sl)
test/features/<name>/
  presentation/cubit/<name>_cubit_test.dart          bloc_test + mocktail: success and failure
  data/repositories/<name>_repository_impl_test.dart
```

## Use
```bash
dart pub global activate mason_cli        # once
cd <your Flutter app>
mason init                                 # once, creates mason.yaml
mason add clean_feature --git-url https://github.com/kozimjon9824/claude-agents --git-path tooling/bricks/clean_feature
# or, while editing the brick locally:
# mason add clean_feature --path ~/claude-agents/tooling/bricks/clean_feature

mason make clean_feature --name cards --entity card --path /v1/cards
```

The post-generation message lists the remaining steps (DI line, translation keys, build_runner, tests).

## Assumptions (from the team's stack)
- `lib/core/error/failures.dart` with `Failure` (has `message`) and `ServerFailure(String)`.
- `lib/core/usecase/usecase.dart` with `UseCase<Type, Params>` and `const NoParams()`.
- `lib/core/di/injection_container.dart` exporting the `GetIt sl`, with a registered `Dio`.
- Packages: flutter_bloc, freezed_annotation (+ freezed), json_annotation (+ json_serializable), retrofit (+ retrofit_generator), dio, fpdart, equatable, get_it, easy_localization; dev: bloc_test, mocktail, build_runner.

The pre-generation hook warns if a core file is missing. If your core differs, change the templates once here instead of fixing every generated feature.

## With the agents
Generate the skeleton with the brick, then: `api-integrator` fills the entity and model fields from the real API, `figma-to-flutter`/`figma-matcher` build the tile and page, `l10n-sync` adds the keys, `flutter-test-writer` extends the tests.
