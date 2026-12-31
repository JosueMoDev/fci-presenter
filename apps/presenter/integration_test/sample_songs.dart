import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:presenter/bootstrap/run_presenter.dart';
import 'package:presenter/features/songs/song_providers.dart';

const _witt = ['Marcos Witt'];
const _hillsong = ['Hillsong'];
const _miel = ['Miel San Marcos'];
const _worship = ['Adoración'];
const _praise = ['Alabanza'];

const _songs = [
  Song(
    id: 'sample-1',
    title: 'Renuévame',
    artists: _witt,
    genres: _worship,
    topics: ['Entrega'],
    lyrics:
        'Letra de prueba uno\nHoy vengo a tu presencia\n\n'
        'Cambia mi corazón\nEnséñame a caminar\n\n'
        'Toda mi vida es para ti',
  ),
  Song(
    id: 'sample-2',
    title: 'Tu fidelidad',
    artists: _witt,
    genres: _worship,
    topics: ['Fidelidad'],
    lyrics:
        'Letra de prueba dos\nCada mañana me sostienes\n\n'
        'Nunca me has dejado solo\nMi confianza está en ti',
  ),
  Song(
    id: 'sample-3',
    title: 'Gracias',
    artists: _witt,
    genres: _praise,
    topics: ['Gratitud'],
    lyrics:
        'Letra de prueba tres\nCon gozo levanto mi voz\n\n'
        'Por tu bondad te canto hoy\nJunto a mi familia',
  ),
  Song(
    id: 'sample-4',
    title: 'Océanos',
    artists: _hillsong,
    genres: _worship,
    topics: ['Fe'],
    lyrics:
        'Letra de prueba cuatro\nAunque el viento sea fuerte\n\n'
        'Yo sé que mi confianza está en ti\nNo voy a temer',
  ),
  Song(
    id: 'sample-5',
    title: 'Hosanna',
    artists: _hillsong,
    genres: _praise,
    topics: ['Entrega'],
    lyrics:
        'Letra de prueba cinco\nUna generación se levanta\n\n'
        'Unidos con gozo levanto mi voz\nPor toda la ciudad',
  ),
  Song(
    id: 'sample-6',
    title: 'Hermoso nombre',
    artists: _hillsong,
    genres: _worship,
    lyrics:
        'Letra de prueba seis\nNadie se compara contigo\n\n'
        'El cielo anuncia tu gloria',
  ),
  Song(
    id: 'sample-7',
    title: 'No hay lugar más alto',
    artists: _miel,
    genres: _worship,
    topics: ['Entrega'],
    lyrics:
        'Letra de prueba siete\nA tus pies quiero quedarme\n\n'
        'Porque toda mi vida es para ti\nMi descanso eres tú',
  ),
  Song(
    id: 'sample-8',
    title: 'Grande y fuerte',
    artists: _miel,
    genres: _praise,
    topics: ['Victoria'],
    lyrics:
        'Letra de prueba ocho\nMi Dios pelea por mí\n\n'
        'No hay gigante que resista\nCantamos con alegría',
  ),
  Song(
    id: 'sample-9',
    title: 'Proezas',
    artists: _miel,
    genres: _praise,
    topics: ['Victoria'],
    lyrics:
        'Letra de prueba nueve\nContigo salto los muros\n\n'
        'La batalla ya está ganada',
  ),
];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final container = createPresenterContainer();
  final library = container.read(songRepositoryProvider);
  for (final song in _songs) {
    if (await library.find(song.id) == null) await library.save(song);
  }
  await runPresenter(container);
}
