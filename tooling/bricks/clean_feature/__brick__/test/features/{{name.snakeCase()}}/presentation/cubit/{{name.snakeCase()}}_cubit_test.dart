import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'package:{{package}}/core/error/failures.dart';
import 'package:{{package}}/core/usecase/usecase.dart';
import 'package:{{package}}/features/{{name.snakeCase()}}/domain/entities/{{entity.snakeCase()}}_entity.dart';
import 'package:{{package}}/features/{{name.snakeCase()}}/domain/usecases/get_{{name.snakeCase()}}_usecase.dart';
import 'package:{{package}}/features/{{name.snakeCase()}}/presentation/cubit/{{name.snakeCase()}}_cubit.dart';
import 'package:{{package}}/features/{{name.snakeCase()}}/presentation/cubit/{{name.snakeCase()}}_state.dart';

class _MockGet{{name.pascalCase()}} extends Mock implements Get{{name.pascalCase()}}Usecase {}

void main() {
  late _MockGet{{name.pascalCase()}} get{{name.pascalCase()}};

  setUp(() => get{{name.pascalCase()}} = _MockGet{{name.pascalCase()}}());

  const items = [{{entity.pascalCase()}}Entity(id: '1')];

  blocTest<{{name.pascalCase()}}Cubit, {{name.pascalCase()}}State>(
    'emits [loading, loaded] when the use case succeeds',
    setUp: () => when(() => get{{name.pascalCase()}}(const NoParams()))
        .thenAnswer((_) async => const Right(items)),
    build: () => {{name.pascalCase()}}Cubit(get{{name.pascalCase()}}),
    act: (cubit) => cubit.load(),
    expect: () => const [
      {{name.pascalCase()}}State.loading(),
      {{name.pascalCase()}}State.loaded(items),
    ],
  );

  blocTest<{{name.pascalCase()}}Cubit, {{name.pascalCase()}}State>(
    'emits [loading, error] when the use case fails',
    setUp: () => when(() => get{{name.pascalCase()}}(const NoParams()))
        .thenAnswer((_) async => const Left(ServerFailure('boom'))),
    build: () => {{name.pascalCase()}}Cubit(get{{name.pascalCase()}}),
    act: (cubit) => cubit.load(),
    expect: () => const [
      {{name.pascalCase()}}State.loading(),
      {{name.pascalCase()}}State.error('boom'),
    ],
  );
}
