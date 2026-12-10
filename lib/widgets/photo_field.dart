import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../data/photo_picker.dart';
import 'common.dart';

/// Camera and gallery buttons with a preview.
class PhotoField extends ConsumerWidget {
  const PhotoField({super.key, required this.photo, required this.onChanged});

  final Uint8List? photo;
  final ValueChanged<Uint8List?> onChanged;

  Future<void> _pick(
    BuildContext context,
    WidgetRef ref,
    ImageSource source,
  ) async {
    try {
      final bytes = await ref.read(photoPickerProvider)(source);
      if (bytes != null && context.mounted) onChanged(bytes);
    } catch (_) {
      if (context.mounted) toast(context, context.l.photoFailed);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (photo != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.memory(photo!, width: 120, fit: BoxFit.cover),
          ),
        OutlinedButton.icon(
          onPressed: () => _pick(context, ref, ImageSource.camera),
          icon: const Icon(Icons.photo_camera_outlined),
          label: Text(l.photoCamera),
        ),
        OutlinedButton.icon(
          onPressed: () => _pick(context, ref, ImageSource.gallery),
          icon: const Icon(Icons.photo_library_outlined),
          label: Text(l.photoGallery),
        ),
        if (photo != null)
          TextButton(
            onPressed: () => onChanged(null),
            child: Text(l.photoRemove),
          ),
      ],
    );
  }
}
