import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart' show kIsWeb;

/// Runs [computation] in a background isolate where supported.
///
/// dart:isolate workers are unavailable on the web (creating a
/// RawReceivePort throws UnsupportedError there), so on the web the
/// computation runs synchronously in the current isolate instead.
Future<R> runIsolated<R>(FutureOr<R> Function() computation) =>
    kIsWeb ? Future<R>.sync(computation) : Isolate.run(computation);
