import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void useTestLocale(
  WidgetTester tester, [
  Locale locale = const Locale('pt', 'BR'),
]) {
  final dispatcher = tester.binding.platformDispatcher;
  dispatcher.localesTestValue = [locale];
  dispatcher.localeTestValue = locale;
  addTearDown(dispatcher.clearLocalesTestValue);
  addTearDown(dispatcher.clearLocaleTestValue);
}
