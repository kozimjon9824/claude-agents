import 'package:flutter/material.dart';

import '../../domain/entities/{{entity.snakeCase()}}_entity.dart';

class {{entity.pascalCase()}}Tile extends StatelessWidget {
  const {{entity.pascalCase()}}Tile({required this.item, super.key});

  final {{entity.pascalCase()}}Entity item;

  @override
  Widget build(BuildContext context) {
    // TODO(ui): build the row from Figma (figma-to-flutter / figma-matcher).
    return ListTile(title: Text(item.id));
  }
}
