import 'package:core/core.dart';

extension CardDesignText on CardDesign {
  String get label => switch (this) {
    CardDesign.classic => 'Clásica',
    CardDesign.side => 'Lateral',
    CardDesign.corner => 'Esquina',
    CardDesign.right => 'Derecha',
    CardDesign.twoLines => 'Dos líneas',
    CardDesign.top => 'Arriba',
  };
}

ProjectableContent cardSampleOf(Sermon sermon) => sermon
    .copyWith(
      topic: sermon.topic.trim().isEmpty ? 'Tema' : sermon.topic,
      preacher: sermon.fullPreacher.isEmpty
          ? 'Quién predica'
          : sermon.fullPreacher,
      title: null,
    )
    .toProjectable();
