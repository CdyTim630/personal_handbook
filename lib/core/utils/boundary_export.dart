import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Captures a [RepaintBoundary] (referenced by a [GlobalKey]) as a PNG
/// and writes it to the platform's temporary directory. Returns the
/// file path on success, or null if the boundary could not be resolved.
Future<String?> captureBoundaryToFile(
  GlobalKey key, {
  String fileNamePrefix = 'city_fragment_share',
  double pixelRatio = 3.0,
}) async {
  final ctx = key.currentContext;
  if (ctx == null) return null;
  final boundary = ctx.findRenderObject();
  if (boundary is! RenderRepaintBoundary) return null;

  final image = await boundary.toImage(pixelRatio: pixelRatio);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  if (byteData == null) return null;
  final pngBytes = byteData.buffer.asUint8List();

  final dir = await getTemporaryDirectory();
  final stamp = DateTime.now().millisecondsSinceEpoch;
  final file = File('${dir.path}/${fileNamePrefix}_$stamp.png');
  await file.writeAsBytes(pngBytes, flush: true);
  return file.path;
}

/// Hands the captured PNG to the native share sheet.
Future<void> sharePng(String path, {String? text}) async {
  await Share.shareXFiles([XFile(path)], text: text);
}
