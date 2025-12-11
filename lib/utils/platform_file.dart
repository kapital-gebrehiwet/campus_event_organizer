// Platform-agnostic file wrapper
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;

// Conditional import for File type
import 'dart:io' if (dart.library.html) 'dart:html' as html;

/// Platform-agnostic file wrapper
/// On web: stores bytes only
/// On mobile/desktop: stores both File and bytes
class PlatformFile {
  final dynamic _file; // File on mobile, null on web
  final Uint8List? bytes;

  PlatformFile({dynamic file, this.bytes}) : _file = file;

  dynamic get file => _file;
  
  bool get isWeb => kIsWeb;
  
  bool get hasFile => _file != null && !kIsWeb;
  bool get hasBytes => bytes != null;
}

