import 'package:equatable/equatable.dart';

class {{entity.pascalCase()}}Entity extends Equatable {
  const {{entity.pascalCase()}}Entity({required this.id});

  final String id;
  // TODO(api): add the fields the UI needs (api-integrator can fill them from OpenAPI).

  @override
  List<Object?> get props => [id];
}
