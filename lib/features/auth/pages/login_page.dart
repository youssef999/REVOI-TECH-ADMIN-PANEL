import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/breakpoints.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_brand.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/cards/app_card.dart';
import '../../../shared/widgets/inputs/app_text_field.dart';
import '../../../shared/widgets/media/app_brand_logo.dart';
import '../../dashboard/controllers/dashboard_controller.dart';
import '../controllers/auth_controller.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController(
    text: AuthController.defaultAdminEmail,
  );
  final _passwordCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _redirectIfAuthed());
  }

  void _redirectIfAuthed() {
    if (!Get.isRegistered<AuthController>()) return;
    final auth = Get.find<AuthController>();
    if (auth.isAuthenticated) {
      Get.offAllNamed<void>(AppRoutes.dashboard);
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _submit(AuthController auth) {
    if (!_formKey.currentState!.validate()) return;
    auth.signIn(
      email: _emailCtrl.text,
      password: _passwordCtrl.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return Scaffold(
      backgroundColor: c.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = AppBreakpoints.isDesktop(constraints.maxWidth);
          return Stack(
            children: [
              Row(
                children: [
                  if (isDesktop)
                    Expanded(
                      flex: 5,
                      child: _BrandSidePanel(),
                    ),
                  Expanded(
                    flex: 6,
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440),
                          child: _buildLoginCard(context, showBrand: !isDesktop),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              PositionedDirectional(
                top: AppSpacing.lg,
                end: AppSpacing.lg,
                child: GetBuilder<DashboardController>(
                  id: DashboardController.updateShell,
                  builder: (dash) => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppButton(
                        label: dash.isArabic ? 'EN' : 'عربي',
                        icon: AppIcons.language,
                        variant: AppButtonVariant.outline,
                        compact: true,
                        onPressed: dash.toggleLanguage,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      AppIconButton(
                        icon: dash.isDarkMode ? AppIcons.sun : AppIcons.moon,
                        onPressed: dash.toggleTheme,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLoginCard(BuildContext context, {required bool showBrand}) {
    final c = context.colors;

    return GetBuilder<AuthController>(
      id: AuthController.updateForm,
      builder: (auth) {
        return AppCard(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showBrand) ...[
                  AppBrandLogo(
                    size: 52,
                    nameColor: c.textPrimary,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                Text(
                  'login_title'.tr,
                  style: AppTextStyles.h2(color: c.textPrimary),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'login_subtitle'.tr,
                  style: AppTextStyles.body2(color: c.textSecondary),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (auth.errorMessage != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.md - 4),
                    decoration: BoxDecoration(
                      color: c.error.withValues(alpha: 0.12),
                      borderRadius: AppRadius.mdBorder,
                      border: Border.all(color: c.error.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      children: [
                        Icon(AppIcons.error, size: AppIconSize.md, color: c.error),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            auth.errorMessage!,
                            style: AppTextStyles.body2(color: c.error),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                AppTextField(
                  controller: _emailCtrl,
                  label: 'email'.tr,
                  hint: 'admin@revoi.com',
                  prefixIcon: AppIcons.email,
                  keyboardType: TextInputType.emailAddress,
                  validator: (val) {
                    final v = val?.trim() ?? '';
                    if (v.isEmpty) return 'field_required'.tr;
                    if (!v.contains('@')) return 'invalid_email'.tr;
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _passwordCtrl,
                  label: 'password'.tr,
                  hint: '••••••••',
                  prefixIcon: AppIcons.lock,
                  obscureText: auth.obscurePassword,
                  onSubmitted: (_) => _submit(auth),
                  suffixIcon: IconButton(
                    onPressed: auth.togglePasswordVisibility,
                    icon: Icon(
                      auth.obscurePassword ? AppIcons.view : AppIcons.eyeOff,
                      size: AppIconSize.md,
                      color: c.textSecondary,
                    ),
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? 'field_required'.tr
                      : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'sign_in'.tr,
                  icon: AppIcons.login,
                  fullWidth: true,
                  isLoading: auth.isLoading,
                  onPressed: () => _submit(auth),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BrandSidePanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.lightSidebar,
            AppColors.primaryDark,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const AppBrandLogo(
            size: 56,
            nameColor: AppColors.white,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'admin_panel'.tr,
                style: AppTextStyles.h1(color: AppColors.white),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'overview_subtitle'.tr,
                style: AppTextStyles.body1(
                  color: AppColors.white.withValues(alpha: 0.78),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  _FeaturePill(icon: AppIcons.orders, label: 'nav_orders'.tr),
                  _FeaturePill(icon: AppIcons.tasks, label: 'nav_tasks'.tr),
                  _FeaturePill(icon: AppIcons.offers, label: 'nav_offers'.tr),
                  _FeaturePill(
                    icon: AppIcons.providers,
                    label: 'nav_providers'.tr,
                  ),
                  _FeaturePill(
                    icon: AppIcons.products,
                    label: 'nav_products'.tr,
                  ),
                  _FeaturePill(
                    icon: AppIcons.settings,
                    label: 'nav_settings'.tr,
                  ),
                ],
              ),
            ],
          ),
          Text(
            '© ${DateTime.now().year} ${AppBrand.name}',
            style: AppTextStyles.caption(
              color: AppColors.white.withValues(alpha: 0.55),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FeaturePill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.1),
        borderRadius: AppRadius.fullBorder,
        border: Border.all(color: AppColors.white.withValues(alpha: 0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppIconSize.sm, color: AppColors.white),
          const SizedBox(width: AppSpacing.sm),
          Text(label, style: AppTextStyles.caption(color: AppColors.white)),
        ],
      ),
    );
  }
}
