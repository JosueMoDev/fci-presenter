import 'package:flutter/widgets.dart';
import 'package:presenter/bootstrap/run_presenter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runPresenter(createPresenterContainer());
}
