import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocean_sys/constans/my_color.dart';

/// بخش افزودن، پیش‌نمایش و حذف عکس‌های ضمیمهٔ پرسش‌نامه.
class QuestionnairePhotoSection extends StatelessWidget {
  static const maxPhotos = 6;
  static const maxPhotoMiB = 8;

  final List<PlatformFile> photos;
  final bool picking;
  final bool locked;
  final String? notice;
  final VoidCallback onAdd;
  final VoidCallback? onCamera;
  final ValueChanged<int> onRemove;
  final ValueChanged<PlatformFile> onPreview;

  const QuestionnairePhotoSection({
    super.key,
    required this.photos,
    required this.picking,
    required this.locked,
    required this.notice,
    required this.onAdd,
    this.onCamera,
    required this.onRemove,
    required this.onPreview,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canAdd = !locked && photos.length < maxPhotos;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE2E8F0)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'عکس‌های بازدید',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF5FF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_persian(photos.length)} از ${_persian(maxPhotos)}',
                  style: const TextStyle(color: SolidColors.primaryColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'اختیاری · JPEG، PNG و WebP · هر عکس تا ${_persian(maxPhotoMiB)} مگابایت',
            style: const TextStyle(color: Color(0xFF475569), fontSize: 12),
          ),
          const SizedBox(height: 12),
          if (photos.isNotEmpty) ...[
            LayoutBuilder(
              builder: (context, constraints) {
                const gap = 8.0;
                final columns = constraints.maxWidth >= 480 ? 4 : constraints.maxWidth >= 260 ? 3 : 2;
                final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (var index = 0; index < photos.length; index++)
                      SizedBox(
                        key: ValueKey(photos[index].path),
                        width: width,
                        child: _Thumbnail(
                          photo: photos[index],
                          number: _persian(index + 1),
                          onPreview: locked ? null : () => onPreview(photos[index]),
                          onRemove: locked ? null : () => onRemove(index),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
          ],
          if (canAdd && onCamera != null) ...[
            OutlinedButton.icon(
              onPressed: onCamera,
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('گرفتن عکس با دوربین'),
            ),
            const SizedBox(height: 8),
          ],
          if (photos.length < maxPhotos)
            OutlinedButton.icon(
              onPressed: canAdd ? onAdd : null,
              style: OutlinedButton.styleFrom(
                foregroundColor: SolidColors.primaryColor,
                backgroundColor: const Color(0xFFF5F8FF),
                side: const BorderSide(color: Color(0xFFCBDCFD)),
                minimumSize: Size.fromHeight(photos.isEmpty ? 60 : 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: picking
                  ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.add_photo_alternate_outlined),
              label: Text(picking ? 'در حال انتخاب…' : 'انتخاب عکس از گالری'),
            ),
          if (notice case final message?) ...[
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: Text(message, style: TextStyle(color: theme.colorScheme.error)),
            ),
          ],
        ],
      ),
    );
  }

  static String _persian(int value) => value.toString().split('').map((digit) => '۰۱۲۳۴۵۶۷۸۹'[int.parse(digit)]).join();
}

/// تصویر کوچک یک عکس انتخاب‌شده را از روی فایل محلی نمایش می‌دهد.
class _Thumbnail extends StatelessWidget {
  final PlatformFile photo;
  final String number;
  final VoidCallback? onPreview;
  final VoidCallback? onRemove;

  const _Thumbnail({required this.photo, required this.number, this.onPreview, this.onRemove});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Material(
        color: const Color(0xFFEFF2F6),
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.file(
              File(photo.path!),
              cacheWidth: 360,
              cacheHeight: 360,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined, color: Color(0xFF475569)),
            ),
            Semantics(
              label: 'پیش‌نمایش عکس $number',
              button: true,
              child: Material(color: Colors.transparent, child: InkWell(onTap: onPreview)),
            ),
            PositionedDirectional(
              bottom: 6,
              start: 6,
              child: ExcludeSemantics(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(color: const Color(0xB3101828), borderRadius: BorderRadius.circular(6)),
                  child: Text(number, style: const TextStyle(color: Colors.white, fontSize: 12)),
                ),
              ),
            ),
            if (onRemove != null)
              PositionedDirectional(
                top: 0,
                end: 0,
                child: IconButton(
                  tooltip: 'حذف عکس $number',
                  onPressed: onRemove,
                  icon: const CircleAvatar(
                    radius: 14,
                    backgroundColor: Color(0xCC101828),
                    child: Icon(Icons.close_rounded, size: 18, color: Colors.white),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
