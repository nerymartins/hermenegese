import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart'
    show GZipDecoder, GZipEncoder, ZLibDecoder;
import 'package:flutter/foundation.dart' show kIsWeb;

/// Decompresses gzip [bytes].
///
/// dart:io's zlib filter is unsupported on the web (it throws
/// `Unsupported operation: _newZLibInflateFilter`), so there the pure
/// Dart decoder from package:archive is used instead.
Uint8List gunzipBytes(List<int> bytes) => kIsWeb
    ? Uint8List.fromList(GZipDecoder().decodeBytes(bytes))
    : Uint8List.fromList(gzip.decode(bytes));

/// Alias kept short for call sites that used `gzip.decode`.
Uint8List gunzip(List<int> bytes) => gunzipBytes(bytes);

/// Decompresses zlib [bytes]; see [gunzipBytes] for the web fallback.
Uint8List zlibDecodeBytes(List<int> bytes) => kIsWeb
    ? Uint8List.fromList(ZLibDecoder().decodeBytes(bytes))
    : Uint8List.fromList(zlib.decode(bytes));

/// Compresses [bytes] as gzip; see [gunzipBytes] for the web fallback.
Uint8List gzipEncodeBytes(List<int> bytes) => kIsWeb
    ? Uint8List.fromList(GZipEncoder().encode(bytes)!)
    : Uint8List.fromList(gzip.encode(bytes));
