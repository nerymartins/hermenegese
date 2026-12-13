import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

@JS('studyStorage')
external _Storage get _storage;

extension type _Storage(JSObject _) implements JSObject {
  external JSPromise<JSUint8Array?> read(JSString key);
  external JSPromise<JSAny?> write(JSString key, JSUint8Array bytes);
  external void download(JSString name, JSUint8Array bytes);
  external JSPromise<JSString> version();
  external JSPromise<JSString> bible(JSString query);
  external JSPromise<JSUint8Array> fetchBytes(JSString path);
  external void trackBible(JSString token, JSString legacyId);
}

const browserStudy = true;

void downloadStudyFile(String filename, Uint8List bytes) =>
    _storage.download(filename.toJS, bytes.toJS);

Future<String> loadWebVersion() async =>
    (await _storage.version().toDart).toDart;

Future<String> requestOnlineBible(String query) =>
    _storage.bible(query.toJS).toDart.then((value) => value.toDart);

Future<Uint8List> fetchStudyBytes(String path) async =>
    (await _storage.fetchBytes(path.toJS).toDart).toDart;

void trackOnlineBible(String token, String legacyId) =>
    _storage.trackBible(token.toJS, legacyId.toJS);

class Isolate {
  static Future<T> run<T>(FutureOr<T> Function() callback) =>
      Future<T>(callback);
}

class Platform {
  static const pathSeparator = '/';
  static const isAndroid = false;
  static const isIOS = false;
}

Future<Directory> getApplicationSupportDirectory() async =>
    const Directory('study');

class Directory {
  const Directory(this.path);
  final String path;
  Future<void> create({bool recursive = false}) async {}
}

class FileSystemException implements Exception {
  FileSystemException(this.message);
  final String message;
}

class File {
  File(this.path);

  final String path;
  Uint8List? _pending;

  Future<Uint8List?> _read() async {
    try {
      return (await _storage.read(path.toJS).toDart)?.toDart;
    } catch (_) {
      throw FileSystemException(
        'O navegador não conseguiu ler os dados do estudo.',
      );
    }
  }

  Future<bool> exists() async => await _read() != null;

  Future<Uint8List> readAsBytes() async =>
      await _read() ?? (throw FileSystemException('Dados do estudo ausentes.'));

  Future<String> readAsString({Encoding encoding = utf8}) async =>
      encoding.decode(await readAsBytes());

  Future<void> writeAsBytes(List<int> bytes, {bool flush = false}) async {
    _pending = Uint8List.fromList(bytes);
  }

  Future<void> writeAsString(
    String text, {
    Encoding encoding = utf8,
    bool flush = false,
  }) => writeAsBytes(encoding.encode(text), flush: flush);

  Future<void> rename(String destination) async {
    final bytes = _pending;
    if (bytes == null) throw FileSystemException('Dados do estudo ausentes.');
    try {
      await _storage.write(destination.toJS, bytes.toJS).toDart;
      _pending = null;
    } catch (_) {
      throw FileSystemException(
        'O navegador não conseguiu salvar os dados do estudo.',
      );
    }
  }
}
