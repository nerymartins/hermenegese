export 'dart:io';
export 'dart:isolate';

export 'package:path_provider/path_provider.dart';

import 'dart:typed_data';

const browserStudy = false;

Future<String> loadWebVersion() =>
    throw UnsupportedError('Flutter Web somente.');

void downloadStudyFile(String filename, Uint8List bytes) =>
    throw UnsupportedError('Downloads do navegador indisponíveis.');

Future<String> requestOnlineBible(String query) async => '{}';

void trackOnlineBible(String token, String legacyId) {}
