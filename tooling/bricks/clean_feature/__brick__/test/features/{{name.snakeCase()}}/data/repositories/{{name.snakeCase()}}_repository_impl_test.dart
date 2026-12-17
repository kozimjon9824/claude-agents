import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:{{package}}/core/error/failures.dart';
import 'package:{{package}}/features/{{name.snakeCase()}}/data/datasources/{{name.snakeCase()}}_remote_data_source.dart';
import 'package:{{package}}/features/{{name.snakeCase()}}/data/models/{{entity.snakeCase()}}_model.dart';
import 'package:{{package}}/features/{{name.snakeCase()}}/data/repositories/{{name.snakeCase()}}_repository_impl.dart';

class _MockRemote extends Mock implements {{name.pascalCase()}}RemoteDataSource {}

void main() {
  late _MockRemote remote;
  late {{name.pascalCase()}}RepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    repository = {{name.pascalCase()}}RepositoryImpl(remote);
  });

  test('returns the items from the API', () async {
    const models = [{{entity.pascalCase()}}Model(id: '1')];
    when(() => remote.get{{name.pascalCase()}}()).thenAnswer((_) async => models);

    final result = await repository.get{{name.pascalCase()}}();

    expect(result.getRight().toNullable(), models);
  });

  test('maps a DioException to ServerFailure', () async {
    when(() => remote.get{{name.pascalCase()}}()).thenThrow(
      DioException(requestOptions: RequestOptions(path: '{{{path}}}')),
    );

    final result = await repository.get{{name.pascalCase()}}();

    expect(result.getLeft().toNullable(), isA<ServerFailure>());
  });
}
