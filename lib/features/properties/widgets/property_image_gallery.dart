// Widget galerie d'images pour les propriétés
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:video_player/video_player.dart';
import '../../../core/theme/swa_theme.dart';
import '../../../core/config/swa_environment.dart';
import '../../../core/widgets/swa_image_viewer.dart';

class PropertyImageGallery extends StatefulWidget {
  final List<String> images;
  final List<String> videos;
  final String propertyTitle;
  
  const PropertyImageGallery({
    super.key,
    required this.images,
    required this.videos,
    required this.propertyTitle,
  });

  @override
  State<PropertyImageGallery> createState() => _PropertyImageGalleryState();
}

class _PropertyImageGalleryState extends State<PropertyImageGallery> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentImageIndex = 0;
  int _currentVideoIndex = 0;
  late PageController _imagePageController;
  late PageController _videoPageController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: (widget.images.isNotEmpty ? 1 : 0) + (widget.videos.isNotEmpty ? 1 : 0), vsync: this);
    _imagePageController = PageController();
    _videoPageController = PageController();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _imagePageController.dispose();
    _videoPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasImages = widget.images.isNotEmpty;
    final hasVideos = widget.videos.isNotEmpty;

    if (!hasImages && !hasVideos) {
      return _buildPlaceholder();
    }

    return Column(
      children: [
        // TabBar pour basculer entre images et vidéos
        if (hasImages && hasVideos)
          Container(
            color: SwaTheme.surface,
            child: TabBar(
              controller: _tabController,
              labelColor: SwaTheme.primary,
              unselectedLabelColor: SwaTheme.textSecondary,
              indicatorColor: SwaTheme.primary,
              tabs: [
                Tab(text: 'Images (${widget.images.length})'),
                Tab(text: 'Vidéos (${widget.videos.length})'),
              ],
            ),
          ),
        
        // Contenu des onglets
        SizedBox(
          height: 300,
          child: hasImages && hasVideos
              ? TabBarView(
                  controller: _tabController,
                  children: [
                    _buildImageGallery(),
                    _buildVideoGallery(),
                  ],
                )
              : hasImages
                  ? _buildImageGallery()
                  : _buildVideoGallery(),
        ),
      ],
    );
  }

  Widget _buildImageGallery() {
    if (widget.images.isEmpty) {
      return _buildPlaceholder();
    }

    return Stack(
      children: [
        PageView.builder(
          controller: _imagePageController,
          onPageChanged: (index) {
            setState(() {
              _currentImageIndex = index;
            });
          },
          itemCount: widget.images.length,
          itemBuilder: (context, index) {
            return CachedNetworkImage(
              imageUrl: SwaAppConfig.mediaUrl(widget.images[index]),
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                color: SwaTheme.surfaceVariant,
                child: Center(
                  child: CircularProgressIndicator(
                    color: SwaTheme.primary,
                  ),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                color: SwaTheme.surfaceVariant,
                child: Icon(
                  Icons.image_not_supported,
                  size: 48,
                  color: SwaTheme.textTertiary,
                ),
              ),
            );
          },
        ),
        
        if (widget.images.length > 1)
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                widget.images.length,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentImageIndex == index
                        ? Colors.white
                        : Colors.white.withOpacity(0.5),
                  ),
                ),
              ),
            ),
          ),
        
        Positioned(
          bottom: 12,
          right: 12,
          child: GestureDetector(
            onTap: () => SwaImageViewer.show(context, widget.images, initialIndex: _currentImageIndex),
            child: const Icon(
              Icons.visibility_outlined,
              color: Colors.black,
              size: 22,
            ),
          ),
        ),

        if (widget.images.length > 1)
          Positioned(
            top: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_currentImageIndex + 1}/${widget.images.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildVideoGallery() {
    if (widget.videos.isEmpty) {
      return _buildPlaceholder();
    }

    return Stack(
      children: [
        PageView.builder(
          controller: _videoPageController,
          onPageChanged: (index) {
            setState(() {
              _currentVideoIndex = index;
            });
          },
          itemCount: widget.videos.length,
          itemBuilder: (context, index) {
            return _VideoPlayerItem(
              videoUrl: SwaAppConfig.mediaUrl(widget.videos[index]),
            );
          },
        ),
        
        if (widget.videos.length > 1)
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                widget.videos.length,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentVideoIndex == index
                        ? Colors.white
                        : Colors.white.withOpacity(0.5),
                  ),
                ),
              ),
            ),
          ),

        if (widget.videos.length > 1)
          Positioned(
            top: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_currentVideoIndex + 1}/${widget.videos.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      height: 300,
      color: SwaTheme.surfaceVariant,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.home_outlined,
              size: 64,
              color: SwaTheme.textTertiary,
            ),
            const SizedBox(height: 16),
            Text(
              'Aucun média disponible',
              style: TextStyle(
                fontSize: 16,
                color: SwaTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.propertyTitle,
              style: TextStyle(
                fontSize: 14,
                color: SwaTheme.textTertiary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _VideoPlayerItem extends StatefulWidget {
  final String videoUrl;

  const _VideoPlayerItem({required this.videoUrl});

  @override
  State<_VideoPlayerItem> createState() => _VideoPlayerItemState();
}

class _VideoPlayerItemState extends State<_VideoPlayerItem> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
    _controller.initialize().then((_) {
      setState(() {
        _isInitialized = true;
      });
    });
    _controller.addListener(() {
      if (_controller.value.isPlaying != _isPlaying) {
        setState(() {
          _isPlaying = _controller.value.isPlaying;
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Container(
        color: SwaTheme.surfaceVariant,
        child: Center(
          child: CircularProgressIndicator(
            color: SwaTheme.primary,
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          if (_controller.value.isPlaying) {
            _controller.pause();
          } else {
            _controller.play();
          }
        });
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: _controller.value.size.width,
              height: _controller.value.size.height,
              child: VideoPlayer(_controller),
            ),
          ),
          if (!_isPlaying)
            Center(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow,
                  color: Colors.white,
                  size: 48,
                ),
              ),
            ),
        ],
      ),
    );
  }
}