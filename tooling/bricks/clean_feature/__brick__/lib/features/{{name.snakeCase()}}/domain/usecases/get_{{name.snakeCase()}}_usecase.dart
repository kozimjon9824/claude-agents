import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/{{entity.snakeCase()}}_entity.dart';
import '../repositories/{{name.snakeCase()}}_repository.dart';

class Get{{name.pascalCase()}}Usecase
    implements UseCase<List<{{entity.pascalCase()}}Entity>, NoParams> {
  const Get{{name.pascalCase()}}Usecase(this._repository);

  final {{name.pascalCase()}}Repository _repository;

  @override
  Future<Either<Failure, List<{{entity.pascalCase()}}Entity>>> call(NoParams params) =>
      _repository.get{{name.pascalCase()}}();
}
