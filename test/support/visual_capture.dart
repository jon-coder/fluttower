import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> loadCaptureFonts() async {
  final sdk = File(Platform.resolvedExecutable).parent.parent.parent.parent;
  final path = '${sdk.path}/artifacts/material_fonts';
  final loader = FontLoader('Roboto')
    ..addFont(
      Future.value(
        ByteData.sublistView(
          File('$path/Roboto-Regular.ttf').readAsBytesSync(),
        ),
      ),
    );
  await loader.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(
      Future.value(
        ByteData.sublistView(
          File('$path/MaterialIcons-Regular.otf').readAsBytesSync(),
        ),
      ),
    );
  await icons.load();
}

Future<void> captureFrame(
  WidgetTester tester,
  GlobalKey boundary,
  String filename,
) async {
  final render =
      boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await render.toImage(pixelRatio: 1);
    final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
    File(filename).writeAsBytesSync(bytes.buffer.asUint8List());
    image.dispose();
  });
}
