import 'package:flutter/widgets.dart';
import 'package:presenter/bootstrap/run_presenter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await runPresenter(createPresenterContainer());
}
