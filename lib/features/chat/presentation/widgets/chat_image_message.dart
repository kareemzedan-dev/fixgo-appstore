import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:fixgo/core/utils/app_sizes.dart';

class ChatImageMessage extends StatelessWidget {
  final String image;
  final bool isMe;

  const ChatImageMessage({super.key, required this.image, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final maxWidth = AppSizes.w(240);
    final maxHeight = AppSizes.h(320);
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onTap: () => _openFullScreen(context),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.r(18)),
            border: Border.all(
              color: const Color(0xFF1E3A6D),
              width: AppSizes.w(2),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.r(16)),
            // No fixed size and no cover-fit: the bubble takes the image's
            // own aspect ratio within the max box, so nothing is cropped.
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: maxWidth,
                maxHeight: maxHeight,
              ),
              child: CachedNetworkImage(
                imageUrl: image,
                fit: BoxFit.contain,
                // Thumbnail decode only; the full-screen view loads the
                // original resolution.
                memCacheWidth: (maxWidth * dpr).round(),
                placeholder: (_, _) => SizedBox(
                  width: maxWidth,
                  height: AppSizes.h(200),
                  child: const ColoredBox(
                    color: Color(0xFFEFEFEF),
                    child: Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  ),
                ),
                errorWidget: (_, _, _) => SizedBox(
                  width: maxWidth,
                  height: AppSizes.h(160),
                  child: const Center(child: Icon(Icons.broken_image_outlined)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openFullScreen(BuildContext context) {
    Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierColor: Colors.black,
        pageBuilder: (_, _, _) => _FullScreenImage(image: image),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }
}

/// Full-resolution image, pinch to zoom, tap or back to close.
class _FullScreenImage extends StatelessWidget {
  final String image;

  const _FullScreenImage({required this.image});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 5,
                child: Center(
                  child: CachedNetworkImage(
                    imageUrl: image,
                    fit: BoxFit.contain,
                    placeholder: (_, _) => const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                    errorWidget: (_, _, _) => const Icon(
                      Icons.broken_image_outlined,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
