import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../../localization/language_controller.dart';
import '../data/budaya_content.dart';

/// Plays a YouTube video inside the Serawai Learning app using YouTube's
/// official IFrame Player API. This page intentionally has no button that
/// launches the YouTube app or an external browser for video playback.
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
        title: Obx(() {
          final isSerawai = languageController.languageCode.value == 'srw';
          return Text(isSerawai ? 'Video Budaya Serawai' : 'Video Budaya Serawai');
        }),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final playerWidth = constraints.maxWidth;
                    // YouTube requires an embedded player viewport of at least
                    // 200 x 200 logical pixels. Keep 16:9 on normal screens,
                    // but make the player slightly taller on narrow phones.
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
                      Icon(Icons.smartphone_rounded,
                          color: colors.onPrimaryContainer),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Obx(() {
                          final isSerawai =
                              languageController.languageCode.value == 'srw';
                          return Text(
                            isSerawai
                                ? 'Video diputar langsung di aplikasi Serawai. Tekan tombol putar pada video untuk mulai.'
                                : 'Video diputar langsung di aplikasi Serawai. Tekan tombol putar pada video untuk mulai.',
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
                  final isSerawai = languageController.languageCode.value == 'srw';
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
                            isSerawai ? 'Bacau rujukan video' : 'Baca rujukan video',
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Text(
                        isSerawai
                            ? 'Jika video tidak dapat diputar, pemilik kanal mungkin membatasi pemutaran tertanam, atau video tidak tersedia. Coba video budaya lainnya.'
                            : 'Jika video tidak dapat diputar, pemilik kanal mungkin membatasi pemutaran tertanam, atau video tidak tersedia. Coba video budaya lainnya.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.45,
                        ),
                      ),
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
