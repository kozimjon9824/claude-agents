import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/{{entity.snakeCase()}}_entity.dart';
import '../../domain/repositories/{{name.snakeCase()}}_repository.dart';
import '../datasources/{{name.snakeCase()}}_remote_data_source.dart';

class {{name.pascalCase()}}RepositoryImpl implements {{name.pascalCase()}}Repository {
  const {{name.pascalCase()}}RepositoryImpl(this._remote);

  final {{name.pascalCase()}}RemoteDataSource _remote;

  @override
  Future<Either<Failure, List<{{entity.pascalCase()}}Entity>>> get{{name.pascalCase()}}() async {
    try {
      final models = await _remote.get{{name.pascalCase()}}();
      return Right(models);
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? e.type.name));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
