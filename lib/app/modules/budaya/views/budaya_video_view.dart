import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../../localization/language_controller.dart';
import '../data/budaya_content.dart';

/// Memutar video YouTube langsung di aplikasi Serawai menggunakan IFrame API.
///
/// Video yang diketahui bermasalah sudah dikeluarkan dari daftar materi.
/// Jika status video berubah di YouTube (dihapus/private/embed diblokir),
/// halaman ini menangkap error player dan menawarkan video budaya berikutnya
/// tanpa membuka aplikasi YouTube atau browser eksternal untuk playback.
class BudayaVideoView extends StatefulWidget {
  const BudayaVideoView({super.key, required this.video});

  final CultureVideo video;

  @override
  State<BudayaVideoView> createState() => _BudayaVideoViewState();
}

class _BudayaVideoViewState extends State<BudayaVideoView> {
  late final YoutubePlayerController _playerController;

  @override
  void initState() {
    super.initState();

    _playerController = YoutubePlayerController.fromVideoId(
      videoId: widget.video.videoId,
      autoPlay: false,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        enableCaption: true,
        captionLanguage: 'id',
        interfaceLanguage: 'id',
        privacyEnhancedMode: true,
      ),
    );
  }

  @override
  void dispose() {
    unawaited(_playerController.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final languageController = Get.find<LanguageController>();
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Video Budaya Serawai'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                YoutubeValueBuilder(
                  controller: _playerController,
                  builder: (context, value) {
                    if (value.error != YoutubeError.none) {
                      return _VideoUnavailableCard(
                        error: value.error,
                        onNextVideo: _openNextVideo,
                      );
                    }

                    return LayoutBuilder(
                      builder: (context, constraints) {
                        final playerWidth = constraints.maxWidth;
                        final playerHeight = math.max(
                          playerWidth * 9 / 16,
                          200.0,
                        ).toDouble();

                        return ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: SizedBox(
                            width: playerWidth,
                            height: playerHeight,
                            child: ColoredBox(
                              color: Colors.black,
                              child: YoutubePlayer(
                                controller: _playerController,
                                aspectRatio: playerWidth / playerHeight,
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.smartphone_rounded,
                        color: colors.onPrimaryContainer,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Obx(() {
                          final isSerawai =
                              languageController.languageCode.value == 'srw';

                          return Text(
                            isSerawai
                                ? 'Video diputar langsung di aplikasi Serawai. Video yang tidak tersedia akan dilewati.'
                                : 'Video diputar langsung di aplikasi Serawai. Video yang tidak tersedia akan dilewati.',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: colors.onPrimaryContainer,
                                  height: 1.4,
                                ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Obx(() {
                  final isSerawai =
                      languageController.languageCode.value == 'srw';
                  final theme = Theme.of(context);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.video.title(isSerawai),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        widget.video.description(isSerawai),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.verified_outlined,
                            size: 17,
                            color: colors.primary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              widget.video.sourceLabel,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (widget.video.contextNote(isSerawai).isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colors.tertiaryContainer,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                color: colors.onTertiaryContainer,
                              ),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Text(
                                  widget.video.contextNote(isSerawai),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onTertiaryContainer,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (widget.video.sourceUrl != null) ...[
                        const SizedBox(height: 12),
                        TextButton.icon(
                          onPressed: () => _openSource(widget.video.sourceUrl!),
                          icon: const Icon(Icons.menu_book_rounded, size: 18),
                          label: Text(
                            isSerawai
                                ? 'Bacau rujukan materi'
                                : 'Baca rujukan materi',
                          ),
                        ),
                      ],
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openNextVideo() async {
    final videos = CultureContent.videos;
    final currentIndex = videos.indexWhere(
      (item) => item.id == widget.video.id,
    );

    if (videos.length <= 1) {
      return;
    }

    final nextIndex = currentIndex < 0
        ? 0
        : (currentIndex + 1) % videos.length;

    final nextVideo = videos[nextIndex];

    await Get.off(
      () => BudayaVideoView(video: nextVideo),
      transition: Transition.rightToLeft,
    );
  }

  Future<void> _openSource(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;

    final opened = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!opened && mounted) {
      Get.snackbar(
        'Gagal'.tr,
        'Tautan sumber tidak dapat dibuka.'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}

class _VideoUnavailableCard extends StatelessWidget {
  const _VideoUnavailableCard({
    required this.error,
    required this.onNextVideo,
  });

  final YoutubeError error;
  final Future<void> Function() onNextVideo;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    final message = switch (error) {
      YoutubeError.videoNotFound =>
        'Video sudah dihapus, dibuat privat, atau tidak lagi tersedia.',
      YoutubeError.notEmbeddable =>
        'Pemilik video tidak mengizinkan pemutaran tertanam di aplikasi.',
      YoutubeError.html5Error =>
        'Video tidak dapat diputar oleh pemutar pada perangkat ini.',
      _ => 'Video ini tidak dapat diputar di dalam aplikasi.',
    };

    return Container(
      constraints: const BoxConstraints(minHeight: 230),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.video_library_outlined,
            size: 46,
            color: colors.onErrorContainer,
          ),
          const SizedBox(height: 12),
          Text(
            'Video tidak tersedia',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: colors.onErrorContainer,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onErrorContainer,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => onNextVideo(),
            icon: const Icon(Icons.skip_next_rounded),
            label: const Text('Putar video berikutnya'),
          ),
        ],
      ),
    );
  }
}
