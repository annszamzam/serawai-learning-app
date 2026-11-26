import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../localization/language_controller.dart';
import '../data/budaya_content.dart';

class BudayaDetailView extends StatelessWidget {
  const BudayaDetailView({super.key, required this.article});

  final CultureArticle article;

  @override
  Widget build(BuildContext context) {
    final languageController = Get.find<LanguageController>();

    return Obx(() {
      final isSerawai = languageController.languageCode.value == 'srw';
      final theme = Theme.of(context);
      final colors = theme.colorScheme;

      return Scaffold(
        backgroundColor: colors.surface,
        appBar: AppBar(title: Text(article.title(isSerawai))),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: colors.surface.withValues(alpha: 0.75),
                            borderRadius: BorderRadius.circular(17),
                          ),
                          child: Icon(
                            article.icon,
                            size: 29,
                            color: colors.primary,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            article.title(isSerawai),
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: colors.onPrimaryContainer,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    article.summary(isSerawai),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  ...article.sections.map(
                    (section) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _CultureSectionCard(
                        heading: isSerawai ? section.headingSrw : section.headingId,
                        body: isSerawai ? section.bodySrw : section.bodyId,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isSerawai ? 'Sumber Rujukan' : 'Sumber Rujukan',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 9),
                  ...article.sources.map(
                    (source) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      color: colors.surfaceContainerLow,
                      child: ListTile(
                        leading: Icon(Icons.menu_book_rounded, color: colors.primary),
                        title: Text(
                          source.title,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: source.detail.isEmpty ? null : Text(source.detail),
                        trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                        onTap: () => _openExternal(source.url),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isSerawai
                        ? 'Catatan: istilah dan pelaksanaan adat pacak bedau menurut dusun, sanggar, atau tokoh adat setempat.'
                        : 'Catatan: istilah dan pelaksanaan adat dapat berbeda menurut kampung, sanggar, dan penjelasan tokoh adat setempat.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.45,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  Future<void> _openExternal(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;

    final opened = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!opened) {
      Get.snackbar(
        'Gagal'.tr,
        'Tautan sumber tidak dapat dibuka.'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}

class _CultureSectionCard extends StatelessWidget {
  const _CultureSectionCard({required this.heading, required this.body});

  final String heading;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            body,
            style: theme.textTheme.bodyMedium?.copyWith(
              height: 1.65,
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
