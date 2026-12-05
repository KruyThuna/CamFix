import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../services/image_url_helper.dart';

class PostImageGallery extends StatelessWidget {
  final List<String> imageUrls;
  final double borderRadius;

  const PostImageGallery({
    super.key,
    required this.imageUrls,
    this.borderRadius = 12.0,
  });

  void _openViewer(BuildContext context, int initialIndex) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _FullScreenImageViewer(
          imageUrls: imageUrls,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (imageUrls.isEmpty) return const SizedBox.shrink();

    if (imageUrls.length == 1) {
      return GestureDetector(
        onTap: () => _openViewer(context, 0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: _ImageTile(url: imageUrls[0], height: 220),
        ),
      );
    }

    if (imageUrls.length == 2) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: SizedBox(
          height: 180,
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _openViewer(context, 0),
                  child: _ImageTile(url: imageUrls[0], height: 180),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: GestureDetector(
                  onTap: () => _openViewer(context, 1),
                  child: _ImageTile(url: imageUrls[1], height: 180),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // 3 or more images: 1 large left, 2 stacked right
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        height: 220,
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: GestureDetector(
                onTap: () => _openViewer(context, 0),
                child: _ImageTile(url: imageUrls[0], height: 220),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              flex: 2,
              child: Column(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _openViewer(context, 1),
                      child: _ImageTile(url: imageUrls[1]),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        GestureDetector(
                          onTap: () => _openViewer(context, 2),
                          child: _ImageTile(url: imageUrls[2]),
                        ),
                        if (imageUrls.length > 3)
                          GestureDetector(
                            onTap: () => _openViewer(context, 2),
                            child: Container(
                              color: Colors.black.withValues(alpha: 0.55),
                              alignment: Alignment.center,
                              child: Text(
                                '+${imageUrls.length - 3}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImageTile extends StatelessWidget {
  final String url;
  final double? height;

  const _ImageTile({required this.url, this.height});

  @override
  Widget build(BuildContext context) {
    final fullUrl = ImageUrlHelper.buildUrl(url);

    return CachedNetworkImage(
      imageUrl: fullUrl,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      placeholder: (context, _) => Container(
        height: height,
        color: const Color(0xFFF3F4F6),
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
      errorWidget: (context, _, __) => Container(
        height: height,
        color: const Color(0xFFE5E7EB),
        child: const Center(
          child: Icon(
            Icons.broken_image_outlined,
            color: Color(0xFF9CA3AF),
            size: 32,
          ),
        ),
      ),
    );
  }
}

class _FullScreenImageViewer extends StatefulWidget {
  final List<String> imageUrls;
  final int initialIndex;

  const _FullScreenImageViewer({
    required this.imageUrls,
    required this.initialIndex,
  });

  @override
  State<_FullScreenImageViewer> createState() => _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends State<_FullScreenImageViewer> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.imageUrls.length,
            onPageChanged: (idx) => setState(() => _currentIndex = idx),
            itemBuilder: (context, index) {
              final fullUrl = ImageUrlHelper.buildUrl(widget.imageUrls[index]);
              return InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.0,
                child: Center(
                  child: CachedNetworkImage(
                    imageUrl: fullUrl,
                    fit: BoxFit.contain,
                    placeholder: (_, __) => const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                    errorWidget: (_, __, ___) => const Icon(
                      Icons.broken_image_outlined,
                      color: Colors.white54,
                      size: 64,
                    ),
                  ),
                ),
              );
            },
          ),
          // Top Bar with Close button and Page Counter
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 28,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Text(
                      '${_currentIndex + 1} / ${widget.imageUrls.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 48), // balance space
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
