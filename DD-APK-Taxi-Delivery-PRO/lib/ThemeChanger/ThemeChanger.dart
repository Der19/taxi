import 'package:get/get.dart';

class ThemeChanger extends GetxController {
  final RxBool _theme = false.obs;

  RxBool get theme => _theme;

  void updateTheme(bool newTheme) {
    _theme.value = newTheme;
  }
}
