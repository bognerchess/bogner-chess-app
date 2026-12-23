// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Where a profile photo comes from.
enum PhotoOrigin { library, camera }

/// Picks or takes the profile photo: at most 1024 px on its long side and a
/// JPEG, so a large HEIC original never leaves the phone. The server crops
/// and re-encodes it anyway. Tests override [photoSourceProvider].
class PhotoSource {
  const PhotoSource();

  static const double _maxSide = 1024;

  /// The picture as JPEG bytes; null when the user cancelled.
  Future<Uint8List?> pick(PhotoOrigin origin) async {
    final file = await ImagePicker().pickImage(
      source: switch (origin) {
        PhotoOrigin.library => ImageSource.gallery,
        PhotoOrigin.camera => ImageSource.camera,
      },
      maxWidth: _maxSide,
      maxHeight: _maxSide,
      imageQuality: 85,
      preferredCameraDevice: CameraDevice.front,
      requestFullMetadata: false,
    );
    return file?.readAsBytes();
  }
}

final photoSourceProvider = Provider<PhotoSource>((ref) => const PhotoSource());
