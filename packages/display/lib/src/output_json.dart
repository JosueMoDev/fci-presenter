import 'package:core/core.dart';

List<Output> externalOutputsFromJson(Object? json) => [
  if (json is List<Object?>)
    for (final item in json)
      if (item case {
        'id': final String id,
        'name': final String name,
        'width': final int width,
        'height': final int height,
        'hasOperator': final bool hasOperator,
        'isBuiltIn': false,
      })
        Output(
          id: id,
          name: name,
          width: width,
          height: height,
          hasOperator: hasOperator,
        ),
];
