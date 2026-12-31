import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  final group = ServiceFile.images(
    id: 'g',
    images: [
      (name: 'a.jpg', file: 'servicio-a.jpg'),
      (name: 'b.jpg', file: 'servicio-b.jpg'),
    ],
  ).copyWith(interval: SlideInterval.five);

  test('036 CA-01 los tiempos son 3, 5 y 10 segundos', () {
    expect(SlideInterval.values.map((it) => it.duration.inSeconds), [3, 5, 10]);
    expect(SlideInterval.tryFromSeconds(5), SlideInterval.five);
    expect(SlideInterval.tryFromSeconds(4), isNull);
    expect(SlideInterval.tryFromSeconds(null), isNull);
  });

  test('036 CA-10 el tiempo viaja con lo que está en vivo', () {
    final state = ProjectionState(
      liveContent: group,
      liveFragment: group.fragments.last,
    );
    expect(ProjectionState.fromJson(state.toJson()), state);
    final json = state.toJson();
    expect((json['liveContent'] as Map?)?['interval'], 5);
  });

  test('036 CA-02 mover o quitar una imagen conserva el tiempo', () {
    expect(ServiceFile.moveImage(group, 0, 1).interval, SlideInterval.five);
    expect(ServiceFile.withoutImage(group, 0).interval, SlideInterval.five);
  });

  test('036 solo un grupo de imágenes puede pasar solo', () {
    final pdf = ServiceFile.pdf(
      id: 'p',
      name: 'a.pdf',
      file: 'servicio-p.pdf',
      pageCount: 3,
    );
    expect(ServiceFile.isGroup(group), isTrue);
    expect(ServiceFile.isGroup(ServiceFile.withoutImage(group, 0)), isFalse);
    expect(ServiceFile.isGroup(pdf), isFalse);
  });
}
