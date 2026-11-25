import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../widgets/language_switcher.dart';

import '../../../routes/app_routes.dart';
import '../controllers/auth_controller.dart';

class RegisterView extends GetView<AuthController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: AutofillGroup(
                  child: Form(
                    key: controller.registerFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // =====================================
                        // TOP BAR
                        // =====================================
                        _buildTopBar(context),

                        const SizedBox(height: 22),

                        // =====================================
                        // HERO
                        // =====================================
                        _buildHeroSection(context),

                        const SizedBox(height: 24),

                        // =====================================
                        // REGISTER CARD
                        // =====================================
                        _buildRegisterCard(context),

                        const SizedBox(height: 20),

                        // =====================================
                        // SUDAH ADA AKUN
                        // =====================================
                        _buildLoginSection(context),

                        const SizedBox(height: 28),

                        // =====================================
                        // FOOTER
                        // =====================================
                        _buildFooter(context),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =====================================
  // TOP BAR
  // =====================================

  Widget _buildTopBar(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        IconButton(
          onPressed: () {
            Get.offNamed(Routes.login);
          },
          tooltip: 'Baliak'.tr,
          icon: const Icon(Icons.arrow_back_rounded),
        ),

        const SizedBox(width: 4),

        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            Icons.menu_book_rounded,
            size: 23,
            color: colors.onPrimaryContainer,
          ),
        ),

        const SizedBox(width: 11),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SERAWAI',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),

              const SizedBox(height: 1),

              Text(
                'Belajagh Baso Serawai'.tr,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 6),
        const LanguageSwitcher(compact: true),
      ],
    );
  }

  // =====================================
  // HERO
  // =====================================

  Widget _buildHeroSection(BuildContext context) {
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
            colors.secondaryContainer.withValues(alpha: 0.70),
          ],
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mulai Belajagh\nBaso Serawai'.tr,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    height: 1.15,
                    color: colors.onPrimaryContainer,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  ('Buat akun batan mulai ' 'melajaghi Pantun Serawai ' 'Bengkulu Selatan.').tr,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.5,
                    color: colors.onPrimaryContainer.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 14),

          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: 0.78),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Icon(
              Icons.person_add_alt_1_rounded,
              size: 38,
              color: colors.primary,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // REGISTER CARD
  // =====================================

  Widget _buildRegisterCard(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // =================================
          // TITLE
          // =================================
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.person_add_outlined,
                  size: 23,
                  color: colors.onPrimaryContainer,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daftar Akun'.tr,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      'Isi data di bawah ni.'.tr,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 26),

          // =================================
          // NAMA
          // =================================
          _buildFieldLabel(
            context: context,
            icon: Icons.person_outline_rounded,
            label: 'Namau'.tr,
          ),

          const SizedBox(height: 8),

          TextFormField(
            controller: controller.namaController,
            validator: controller.validateNama,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            autofillHints: const [AutofillHints.name],
            decoration: _inputDecoration(
              context: context,
              hint: 'Masukkan namau'.tr,
              icon: Icons.person_outline_rounded,
            ),
          ),

          const SizedBox(height: 20),

          // =================================
          // EMAIL
          // =================================
          _buildFieldLabel(
            context: context,
            icon: Icons.email_outlined,
            label: 'Email'.tr,
          ),

          const SizedBox(height: 8),

          TextFormField(
            controller: controller.registerEmailController,
            validator: controller.validateEmail,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            autocorrect: false,
            decoration: _inputDecoration(
              context: context,
              hint: 'contoh@email.com',
              icon: Icons.email_outlined,
            ),
          ),

          const SizedBox(height: 20),

          // =================================
          // PASSWORD
          // =================================
          _buildFieldLabel(
            context: context,
            icon: Icons.lock_outline_rounded,
            label: 'Password'.tr,
          ),

          const SizedBox(height: 8),

          TextFormField(
            controller: controller.registerPasswordController,
            validator: controller.validatePassword,
            obscureText: true,
            enableSuggestions: false,
            autocorrect: false,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            decoration: _inputDecoration(
              context: context,
              hint: 'Buat password'.tr,
              icon: Icons.lock_outline_rounded,
            ),
          ),

          const SizedBox(height: 20),

          // =================================
          // KONFIRMASI PASSWORD
          // =================================
          _buildFieldLabel(
            context: context,
            icon: Icons.verified_user_outlined,
            label: 'Ulangi Password'.tr,
          ),

          const SizedBox(height: 8),

          TextFormField(
            controller: controller.confirmPasswordController,
            validator: controller.validateConfirmPassword,
            obscureText: true,
            enableSuggestions: false,
            autocorrect: false,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.newPassword],
            onFieldSubmitted: (_) {
              FocusScope.of(context).unfocus();

              if (!controller.isLoading.value) {
                controller.register();
              }
            },
            decoration: _inputDecoration(
              context: context,
              hint: 'Ketik ulang password'.tr,
              icon: Icons.verified_user_outlined,
            ),
          ),

          const SizedBox(height: 15),

          // =================================
          // INFO KEAMANAN
          // =================================
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.shield_outlined, size: 18, color: colors.primary),

                const SizedBox(width: 9),

                Expanded(
                  child: Text(
                    ('Jaga password jangan ' 'dibagika ke jemau lain.').tr,
                    style: theme.textTheme.bodySmall?.copyWith(
                      height: 1.4,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 26),

          // =================================
          // REGISTER BUTTON
          // =================================
          Obx(() {
            final loading = controller.isLoading.value;

            return SizedBox(
              height: 56,
              child: FilledButton.icon(
                onPressed: loading
                    ? null
                    : () {
                        FocusScope.of(context).unfocus();

                        controller.register();
                      },
                icon: loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.person_add_alt_1_rounded),
                label: Text(
                  loading ? 'Nunggu sebentar...'.tr : 'Daftar'.tr,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // =====================================
  // FIELD LABEL
  // =====================================

  Widget _buildFieldLabel({
    required BuildContext context,
    required IconData icon,
    required String label,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        Icon(icon, size: 18, color: colors.primary),

        const SizedBox(width: 7),

        Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  // =====================================
  // INPUT DECORATION
  // =====================================

  InputDecoration _inputDecoration({
    required BuildContext context,
    required String hint,
    required IconData icon,
  }) {
    final colors = Theme.of(context).colorScheme;

    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: colors.surfaceContainerLow,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: colors.primary, width: 1.7),
      ),

      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: colors.error),
      ),

      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: colors.error, width: 1.7),
      ),
    );
  }

  // =====================================
  // LOGIN SECTION
  // =====================================

  Widget _buildLoginSection(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: colors.secondaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.login_rounded,
              size: 23,
              color: colors.onSecondaryContainer,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lah adau akun?'.tr,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  ('Masuak batan terus ' 'belajagh.').tr,
                  style: theme.textTheme.bodySmall?.copyWith(
                    height: 1.4,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          FilledButton.tonalIcon(
            onPressed: () {
              Get.offNamed(Routes.login);
            },
            icon: const Icon(Icons.login_rounded, size: 18),
            label: Text('Masuak'.tr),
          ),
        ],
      ),
    );
  }

  // =====================================
  // FOOTER
  // =====================================

  Widget _buildFooter(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.auto_stories_outlined,
              size: 17,
              color: colors.onSurfaceVariant,
            ),

            const SizedBox(width: 7),

            Flexible(
              child: Text(
                ('Belajagh Pantun Serawai ' 'Bengkulu Selatan').tr,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 7),

        Text(
          'Baso daerah, warisan kitau.'.tr,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
