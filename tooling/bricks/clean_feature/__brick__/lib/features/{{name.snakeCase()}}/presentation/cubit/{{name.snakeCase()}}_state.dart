import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/{{entity.snakeCase()}}_entity.dart';

part '{{name.snakeCase()}}_state.freezed.dart';

@freezed
sealed class {{name.pascalCase()}}State with _${{name.pascalCase()}}State {
  const factory {{name.pascalCase()}}State.initial() = {{name.pascalCase()}}Initial;
  const factory {{name.pascalCase()}}State.loading() = {{name.pascalCase()}}Loading;
  const factory {{name.pascalCase()}}State.loaded(List<{{entity.pascalCase()}}Entity> items) =
      {{name.pascalCase()}}Loaded;
  const factory {{name.pascalCase()}}State.error(String message) = {{name.pascalCase()}}Error;
}
