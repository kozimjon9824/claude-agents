import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/usecases/get_{{name.snakeCase()}}_usecase.dart';
import '{{name.snakeCase()}}_state.dart';

class {{name.pascalCase()}}Cubit extends Cubit<{{name.pascalCase()}}State> {
  {{name.pascalCase()}}Cubit(this._get{{name.pascalCase()}})
      : super(const {{name.pascalCase()}}State.initial());

  final Get{{name.pascalCase()}}Usecase _get{{name.pascalCase()}};

  Future<void> load() async {
    emit(const {{name.pascalCase()}}State.loading());
    final result = await _get{{name.pascalCase()}}(const NoParams());
    if (isClosed) return;
    emit(
      result.fold(
        (failure) => {{name.pascalCase()}}State.error(failure.message),
        {{name.pascalCase()}}State.loaded,
      ),
    );
  }
}
