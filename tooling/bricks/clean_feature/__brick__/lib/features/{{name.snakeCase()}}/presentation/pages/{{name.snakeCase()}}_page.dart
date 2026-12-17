import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../cubit/{{name.snakeCase()}}_cubit.dart';
import '../cubit/{{name.snakeCase()}}_state.dart';
import '../widgets/{{entity.snakeCase()}}_tile.dart';

class {{name.pascalCase()}}Page extends StatelessWidget {
  const {{name.pascalCase()}}Page({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<{{name.pascalCase()}}Cubit>()..load(),
      child: const _{{name.pascalCase()}}View(),
    );
  }
}

class _{{name.pascalCase()}}View extends StatelessWidget {
  const _{{name.pascalCase()}}View();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('{{name.snakeCase()}}.title'.tr())),
      body: BlocBuilder<{{name.pascalCase()}}Cubit, {{name.pascalCase()}}State>(
        builder: (context, state) => switch (state) {
          {{name.pascalCase()}}Initial() || {{name.pascalCase()}}Loading() =>
            const Center(child: CircularProgressIndicator()),
          {{name.pascalCase()}}Error() => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('common.error'.tr()),
                  const SizedBox(height: 12),
                  FilledButton(
                    key: const Key('{{name.snakeCase()}}_retry_button'),
                    onPressed: () => context.read<{{name.pascalCase()}}Cubit>().load(),
                    child: Text('common.retry'.tr()),
                  ),
                ],
              ),
            ),
          {{name.pascalCase()}}Loaded(:final items) when items.isEmpty =>
            Center(child: Text('{{name.snakeCase()}}.empty'.tr())),
          {{name.pascalCase()}}Loaded(:final items) => RefreshIndicator(
              onRefresh: () => context.read<{{name.pascalCase()}}Cubit>().load(),
              child: ListView.builder(
                key: const Key('{{name.snakeCase()}}_list'),
                itemCount: items.length,
                itemBuilder: (_, i) => {{entity.pascalCase()}}Tile(item: items[i]),
              ),
            ),
        },
      ),
    );
  }
}
