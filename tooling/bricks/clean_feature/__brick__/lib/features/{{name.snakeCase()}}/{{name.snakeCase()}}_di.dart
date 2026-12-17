import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import 'data/datasources/{{name.snakeCase()}}_remote_data_source.dart';
import 'data/repositories/{{name.snakeCase()}}_repository_impl.dart';
import 'domain/repositories/{{name.snakeCase()}}_repository.dart';
import 'domain/usecases/get_{{name.snakeCase()}}_usecase.dart';
import 'presentation/cubit/{{name.snakeCase()}}_cubit.dart';

/// Call once from the app's injection container:
/// `register{{name.pascalCase()}}Feature(sl);`
void register{{name.pascalCase()}}Feature(GetIt sl) {
  sl
    ..registerLazySingleton<{{name.pascalCase()}}RemoteDataSource>(
      () => {{name.pascalCase()}}RemoteDataSource(sl<Dio>()),
    )
    ..registerLazySingleton<{{name.pascalCase()}}Repository>(
      () => {{name.pascalCase()}}RepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => Get{{name.pascalCase()}}Usecase(sl()))
    ..registerFactory(() => {{name.pascalCase()}}Cubit(sl()));
}
