import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/{{entity.snakeCase()}}_entity.dart';

abstract class {{name.pascalCase()}}Repository {
  Future<Either<Failure, List<{{entity.pascalCase()}}Entity>>> get{{name.pascalCase()}}();
}
