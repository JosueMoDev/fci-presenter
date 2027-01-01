import 'dart:math';

typedef ImageDraw = ({String? image, List<String> pending});

ImageDraw drawImage({
  required List<String> images,
  required List<String> pending,
  required String? shown,
  required Random random,
}) {
  bool isNew(String name) => name != shown;

  final round = pending.any(isNew) ? pending : ([...images]..shuffle(random));
  final image = round.where(isNew).firstOrNull;
  return (
    image: image,
    pending: [
      for (final name in round)
        if (name != image) name,
    ],
  );
}
