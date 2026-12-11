import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../widgets/language_switcher.dart';

import '../../../routes/app_routes.dart';
import '../controllers/auth_controller.dart';

class LoginView extends GetView<AuthController> {
  const LoginView({super.key});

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
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: AutofillGroup(
                  child: Form(
                    key: controller.loginFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // =====================================
                        // BRAND
                        // =====================================
                        _buildBrandHeader(context),

                        const SizedBox(height: 28),

                        // =====================================
                        // HERO
                        // =====================================
                        _buildHeroSection(context),

                        const SizedBox(height: 26),

                        // =====================================
                        // LOGIN CARD
                        // =====================================
                        _buildLoginCard(context),

                        const SizedBox(height: 20),

                        // =====================================
                        // REGISTER
                        // =====================================
                        _buildRegisterSection(context),

                        const SizedBox(height: 30),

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
  // BRAND HEADER
  // =====================================

  Widget _buildBrandHeader(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            Icons.menu_book_rounded,
            size: 26,
            color: colors.onPrimaryContainer,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SERAWAI',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.3,
                ),
              ),

              const SizedBox(height: 2),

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

        const SizedBox(width: 8),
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
                  'Belajagh Baso\nSerawai'.tr,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    height: 1.15,
                    color: colors.onPrimaryContainer,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  ('Melajaghi Baso Serawai ' 'Bengkulu Selatan liwat ' 'pantun carau mudah ngan ' 'bertahap.').tr,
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
              Icons.auto_stories_rounded,
              size: 39,
              color: colors.primary,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // LOGIN CARD
  // =====================================

  Widget _buildLoginCard(BuildContext context) {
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
          // LOGIN TITLE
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
                  Icons.login_rounded,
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
                      'Masuak'.tr,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      ('Masuak ke akun batan ' 'terus belajagh.').tr,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 26),

          // =================================
          // EMAIL LABEL
          // =================================
          _buildFieldLabel(
            context: context,
            icon: Icons.email_outlined,
            label: 'Email'.tr,
          ),

          const SizedBox(height: 8),

          // =================================
          // EMAIL
          // =================================
          TextFormField(
            controller: controller.loginEmailController,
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
          // PASSWORD LABEL
          // =================================
          _buildFieldLabel(
            context: context,
            icon: Icons.lock_outline_rounded,
            label: 'Password'.tr,
          ),

          const SizedBox(height: 8),

          // =================================
          // PASSWORD
          // =================================
          TextFormField(
            controller: controller.loginPasswordController,
            validator: controller.validatePassword,
            obscureText: true,
            enableSuggestions: false,
            autocorrect: false,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            onFieldSubmitted: (_) {
              FocusScope.of(context).unfocus();

              controller.login();
            },
            decoration: _inputDecoration(
              context: context,
              hint: 'Masukkan password'.tr,
              icon: Icons.lock_outline_rounded,
            ),
          ),

          const SizedBox(height: 28),

          // =================================
          // LOGIN BUTTON
          // =================================
          Obx(() {
            final loading = controller.isLoading.value;

            return SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton.icon(
                onPressed: loading
                    ? null
                    : () {
                        FocusScope.of(context).unfocus();

                        controller.login();
                      },
                icon: loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.login_rounded),
                label: Text(
                  loading ? 'Nunggu sebentar...'.tr : 'Masuak'.tr,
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
  // REGISTER
  // =====================================

  Widget _buildRegisterSection(BuildContext context) {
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
              color: colors.tertiaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.person_add_alt_1_outlined,
              size: 23,
              color: colors.onTertiaryContainer,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lum adau akun?'.tr,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  ('Daftar kudai batan ' 'mulai belajagh.').tr,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          FilledButton.tonal(
            onPressed: () {
              FocusScope.of(context).unfocus();
              Get.offNamed(Routes.register);
            },
            child: Text('Daftar'.tr),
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
