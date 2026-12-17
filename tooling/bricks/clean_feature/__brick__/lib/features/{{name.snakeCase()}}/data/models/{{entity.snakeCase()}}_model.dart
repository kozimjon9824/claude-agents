import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/{{entity.snakeCase()}}_entity.dart';

part '{{entity.snakeCase()}}_model.g.dart';

@JsonSerializable()
class {{entity.pascalCase()}}Model extends {{entity.pascalCase()}}Entity {
  const {{entity.pascalCase()}}Model({required super.id});

  factory {{entity.pascalCase()}}Model.fromJson(Map<String, dynamic> json) =>
      _${{entity.pascalCase()}}ModelFromJson(json);

  Map<String, dynamic> toJson() => _${{entity.pascalCase()}}ModelToJson(this);
}
