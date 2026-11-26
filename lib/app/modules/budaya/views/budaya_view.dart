import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../localization/language_controller.dart';
import '../../../routes/app_routes.dart';
import '../data/budaya_content.dart';

class BudayaView extends StatelessWidget {
  const BudayaView({super.key});

  @override
  Widget build(BuildContext context) {
    final languageController = Get.find<LanguageController>();

    return Obx(() {
      final isSerawai = languageController.languageCode.value == 'srw';
      final theme = Theme.of(context);
      final colors = theme.colorScheme;

      return Scaffold(
        backgroundColor: colors.surface,
        appBar: AppBar(
          title: Text(isSerawai ? 'Budaya Serawai' : 'Budaya Serawai'),
          centerTitle: false,
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _CultureHero(isSerawai: isSerawai),
                    const SizedBox(height: 26),
                    _SectionHeading(
                      title: isSerawai ? 'Pelajaghi Budaya' : 'Jelajahi Topik',
                      subtitle: isSerawai
                          ? 'Pilih topik yang ingin kamu kenali.'
                          : 'Pilih topik budaya yang ingin Anda kenali.',
                    ),
                    const SizedBox(height: 14),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 560 ? 3 : 2;
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: CultureContent.articles.length,
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: columns,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: columns == 3 ? 1.08 : 0.88,
                          ),
                          itemBuilder: (context, index) {
                            final article = CultureContent.articles[index];
                            return _CultureArticleCard(
                              article: article,
                              isSerawai: isSerawai,
                            );
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 30),
                    _SectionHeading(
                      title: isSerawai ? 'Video Budaya Serawai' : 'Video Budaya Serawai',
                      subtitle: isSerawai
                          ? 'Nonton pertunjukan langsung di aplikasi.'
                          : 'Tonton dokumentasi budaya langsung di aplikasi.',
                    ),
                    const SizedBox(height: 14),
                    ...CultureContent.videos.map(
                      (video) => Padding(
                        padding: const EdgeInsets.only(bottom: 13),
                        child: _CultureVideoCard(
                          video: video,
                          isSerawai: isSerawai,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _SourceNotice(isSerawai: isSerawai),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}

class _CultureHero extends StatelessWidget {
  const _CultureHero({required this.isSerawai});

  final bool isSerawai;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.primaryContainer,
            colors.tertiaryContainer.withValues(alpha: 0.82),
          ],
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: colors.surface.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Icon(
                  Icons.diversity_3_rounded,
                  color: colors.primary,
                  size: 29,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.auto_awesome_rounded,
                color: colors.onPrimaryContainer.withValues(alpha: 0.55),
                size: 27,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            isSerawai ? 'Warisan Budaya Serawai' : 'Warisan Budaya Serawai',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: colors.onPrimaryContainer,
              fontWeight: FontWeight.w900,
              height: 1.12,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            isSerawai
                ? 'Kenali pantun, bedendang, tari, alat musik, ngan nilai budaya Bengkulu Selatan.'
                : 'Kenali pantun, seni bedendang, tarian, alat musik, dan nilai budaya Bengkulu Selatan.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onPrimaryContainer.withValues(alpha: 0.88),
              height: 1.55,
            ),
          ),
          const SizedBox(height: 17),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _HeroTag(label: 'Pantun', color: colors.surface),
              _HeroTag(label: 'Bedindang', color: colors.surface),
              _HeroTag(label: isSerawai ? 'Tari ngan Musik' : 'Tari dan Musik', color: colors.surface),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroTag extends StatelessWidget {
  const _HeroTag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _CultureArticleCard extends StatelessWidget {
  const _CultureArticleCard({
    required this.article,
    required this.isSerawai,
  });

  final CultureArticle article;
  final bool isSerawai;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Get.toNamed(
          Routes.budayaDetail,
          arguments: article,
        ),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.secondaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  article.icon,
                  color: colors.onSecondaryContainer,
                ),
              ),
              const Spacer(),
              Text(
                article.title(isSerawai),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                article.summary(isSerawai),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    isSerawai ? 'Bacau' : 'Baca',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Icon(Icons.arrow_forward_rounded, size: 15, color: colors.primary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CultureVideoCard extends StatelessWidget {
  const _CultureVideoCard({
    required this.video,
    required this.isSerawai,
  });

  final CultureVideo video;
  final bool isSerawai;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Get.toNamed(
          Routes.budayaVideo,
          arguments: video,
        ),
        child: Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 132,
                  height: 88,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        video.thumbnailUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: colors.surfaceContainerHighest,
                          child: Icon(
                            Icons.video_library_rounded,
                            color: colors.onSurfaceVariant,
                            size: 32,
                          ),
                        ),
                      ),
                      Container(color: Colors.black.withValues(alpha: 0.20)),
                      const Center(
                        child: CircleAvatar(
                          radius: 21,
                          backgroundColor: Colors.white,
                          child: Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.black87,
                            size: 30,
                          ),
                        ),
                      ),
                      if (video.isRecordedLive)
                        Positioned(
                          left: 7,
                          top: 7,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: colors.error,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              'ARSIP',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onError,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.title(isSerawai),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      video.sourceLabel,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Icon(Icons.play_circle_outline_rounded, size: 16, color: colors.primary),
                        const SizedBox(width: 5),
                        Text(
                          isSerawai ? 'Putar video' : 'Putar video',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _SourceNotice extends StatelessWidget {
  const _SourceNotice({required this.isSerawai});

  final bool isSerawai;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: colors.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isSerawai
                  ? 'Materi disusun dari catatan adat dan penelitian. Video diputar melalui YouTube; ketersediaan video mengikuti pemilik kanal.'
                  : 'Materi dirangkum dari dokumen adat dan penelitian. Video diputar melalui YouTube; ketersediaannya mengikuti pengaturan pemilik kanal.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.45,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
