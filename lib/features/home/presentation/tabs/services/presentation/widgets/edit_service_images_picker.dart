import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:fixgo/core/helper/dashed_border_painter.dart';
import 'package:fixgo/core/utils/app_sizes.dart';
import 'package:fixgo/core/utils/colors_manager.dart';

/// Gallery editor for an existing service: shows the already uploaded
/// images ([existingUrls]) followed by newly picked ones ([newImages]),
/// each removable, plus a tile to pick more.
class EditServiceImagesPicker extends StatelessWidget {
  const EditServiceImagesPicker({
    super.key,
    required this.title,
    required this.uploadHint,
    required this.existingUrls,
    required this.newImages,
    required this.onPickImages,
    required this.onRemoveExisting,
    required this.onRemoveNew,
    this.enabled = true,
  });

  final String title;
  final String uploadHint;
  final List<String> existingUrls;
  final List<XFile> newImages;
  final VoidCallback onPickImages;
  final ValueChanged<int> onRemoveExisting;
  final ValueChanged<int> onRemoveNew;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final total = existingUrls.length + newImages.length;
    final tileWidth = AppSizes.w(110);
    final tileHeight = AppSizes.h(150);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: AppSizes.sp(15),
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: AppSizes.h(12)),
        SizedBox(
          height: tileHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: total + 1,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              if (index == total) {
                return _AddTile(
                  width: tileWidth,
                  height: tileHeight,
                  hint: uploadHint,
                  onTap: enabled ? onPickImages : null,
                );
              }

              final isExisting = index < existingUrls.length;
              final Widget image;
              if (isExisting) {
                image = CachedNetworkImage(
                  imageUrl: existingUrls[index],
                  fit: BoxFit.cover,
                  memCacheWidth: 330,
                  errorWidget: (_, _, _) => const Icon(Icons.broken_image),
                );
              } else {
                final file = newImages[index - existingUrls.length];
                image = kIsWeb
                    ? Image.network(file.path, fit: BoxFit.cover)
                    : Image.file(
                        File(file.path),
                        fit: BoxFit.cover,
                        cacheWidth: 330,
                      );
              }

              return Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      width: tileWidth,
                      height: tileHeight,
                      child: image,
                    ),
                  ),
                  Positioned(
                    top: 6,
                    left: 6,
                    child: GestureDetector(
                      onTap: !enabled
                          ? null
                          : () => isExisting
                                ? onRemoveExisting(index)
                                : onRemoveNew(index - existingUrls.length),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({
    required this.width,
    required this.height,
    required this.hint,
    required this.onTap,
  });

  final double width;
  final double height;
  final String hint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: DashedBorderPainter(),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundColor: Color(0xffF2F4F7),
                child: Icon(Icons.file_upload_outlined, color: Color(0xff29466F)),
              ),
              const SizedBox(height: 10),
              Text(
                hint,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: ColorsManager.primaryColor,
                  fontSize: 12,
                  fontFamily: 'Alyamama',
                  fontWeight: FontWeight.w600,
                  height: 1.60,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
