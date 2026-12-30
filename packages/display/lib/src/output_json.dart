import 'package:core/core.dart';
import 'package:display/src/display_brands.dart';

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
          brand: brandOf(item['vendor']),
          connection: OutputConnection.values.asNameMap()[item['connection']],
          device: item['isTablet'] == true
              ? OutputDevice.tablet
              : OutputDevice.monitor,
        ),
];
