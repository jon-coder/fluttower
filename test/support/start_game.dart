import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> startGame(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('main-menu-play')));
  await tester.pump();
}
