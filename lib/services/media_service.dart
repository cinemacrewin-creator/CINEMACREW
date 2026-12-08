import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text.dart';
import '../widgets/buttons.dart';
import '../widgets/media_picker_sheet.dart';

/// Thin wrapper over `image_picker`: photos and videos come from the phone's
/// camera or gallery. Files stay on the device (no cloud upload in the demo).
abstract final class MediaService {
  static final _picker = ImagePicker();

  static Future<String?> pickImage(ImageSource source) async =>
      (await _picker.pickImage(source: source, maxWidth: 1600, imageQuality: 85))?.path;

  static Future<List<String>> pickImages(int max) async {
    if (max <= 0) return [];
    final files = max == 1
        ? [await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 85)].whereType<XFile>().toList()
        : await _picker.pickMultiImage(limit: max, maxWidth: 1600, imageQuality: 85);
    return files.take(max).map((f) => f.path).toList();
  }

  static Future<String?> pickVideo(ImageSource source) async =>
      (await _picker.pickVideo(source: source, maxDuration: const Duration(seconds: 90)))?.path;
}

enum _Source { camera, gallery, samples }

/// Bottom sheet: Take photo · Choose from gallery · Demo samples.
/// Returns the chosen file/asset paths (null if cancelled).
Future<List<String>?> pickPhotos(
  BuildContext context, {
  required String title,
  int max = 1,
  List<String> sampleLibrary = const [],
  List<String> exclude = const [],
}) async {
  final source = await _chooseSource(context, title: title, video: false, hasSamples: sampleLibrary.isNotEmpty, multiple: max > 1);
  if (source == null || !context.mounted) return null;
  try {
    switch (source) {
      case _Source.camera:
        final p = await MediaService.pickImage(ImageSource.camera);
        return p == null ? null : [p];
      case _Source.gallery:
        final list = await MediaService.pickImages(max);
        return list.isEmpty ? null : list;
      case _Source.samples:
        return showMockMediaPicker(context, library: sampleLibrary, maxSelection: max, title: title, exclude: exclude);
    }
  } on PlatformException catch (e) {
    if (context.mounted) _denied(context, e);
    return null;
  }
}

/// Bottom sheet: Record video · Choose from gallery. Returns a file path.
Future<String?> pickVideo(BuildContext context) async {
  final source = await _chooseSource(context, title: 'Add a reel', video: true, hasSamples: false, multiple: false);
  if (source == null || !context.mounted) return null;
  try {
    return await MediaService.pickVideo(source == _Source.camera ? ImageSource.camera : ImageSource.gallery);
  } on PlatformException catch (e) {
    if (context.mounted) _denied(context, e);
    return null;
  }
}

void _denied(BuildContext context, PlatformException e) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(e.code.contains('denied')
          ? 'Permission denied — allow camera / photos access in your phone settings.'
          : 'Couldn’t open the picker (${e.code}).'),
    ));

Future<_Source?> _chooseSource(
  BuildContext context, {
  required String title,
  required bool video,
  required bool hasSamples,
  required bool multiple,
}) =>
    showModalBottomSheet<_Source>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: AppText.heading(20)),
            const SizedBox(height: 16),
            _SourceTile(
              icon: video ? Icons.videocam_outlined : Icons.photo_camera_outlined,
              tint: AppColors.tintBlue,
              ink: AppColors.inkBlue,
              label: video ? 'Record video' : 'Take photo',
              onTap: () => Navigator.pop(ctx, _Source.camera),
            ),
            const SizedBox(height: 8),
            _SourceTile(
              icon: video ? Icons.video_library_outlined : Icons.photo_library_outlined,
              tint: AppColors.tintGreen,
              ink: AppColors.inkGreen,
              label: video ? 'Choose from gallery' : (multiple ? 'Choose from gallery (multiple)' : 'Choose from gallery'),
              onTap: () => Navigator.pop(ctx, _Source.gallery),
            ),
            if (hasSamples) ...[
              const SizedBox(height: 8),
              _SourceTile(
                icon: Icons.collections_outlined,
                tint: AppColors.brandTint,
                ink: AppColors.brandText,
                label: 'Use demo sample images',
                onTap: () => Navigator.pop(ctx, _Source.samples),
              ),
            ],
          ]),
        ),
      ),
    );

class _SourceTile extends StatelessWidget {
  const _SourceTile({required this.icon, required this.tint, required this.ink, required this.label, required this.onTap});
  final IconData icon;
  final Color tint;
  final Color ink;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: ink),
            ),
            const SizedBox(width: 14),
            Expanded(child: Text(label, style: AppText.ui(15, weight: FontWeight.w600))),
            const Icon(Icons.chevron_right, color: AppColors.inkFaint),
          ]),
        ),
      );
}
