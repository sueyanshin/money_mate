import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:money_mate/core/extensions/snackbar_extension.dart';
import 'package:money_mate/core/extensions/theme_extension.dart';
import 'package:money_mate/core/localization/app_localizations.dart';
import 'package:money_mate/core/localization/cubit/locale_cubit.dart';
import 'package:money_mate/core/theme/app_colors.dart';
import 'package:money_mate/core/theme/cubit/theme_cubit.dart';
import 'package:money_mate/features/profile/cubit/profile_cubit.dart';
import 'package:money_mate/features/profile/cubit/profile_state.dart';
import 'package:money_mate/main.dart';
import 'package:money_mate/services/auth_service.dart';
import 'package:money_mate/widgets/primary_button.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  String _getInitial(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'M';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Future<void> _showEditNameDialog(
    BuildContext context,
    String currentName,
  ) async {
    final controller = TextEditingController(text: currentName);
    final profileCubit = context.read<ProfileCubit>();
    final langCode = context.read<LocaleCubit>().state.languageCode;
    bool isSaving = false;

    final updated = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            title: Text(AppStrings.translate(langCode, 'personal_info')),
            content: TextField(
              controller: controller,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              enabled: !isSaving,
              decoration: InputDecoration(
                labelText: AppStrings.translate(langCode, 'full_name'),
                border: const OutlineInputBorder(),
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSaving ? null : () => dialogContext.pop(false),
                style: TextButton.styleFrom(
                  foregroundColor: context.textSecondary,
                ),
                child: Text(AppStrings.translate(langCode, 'cancel')),
              ),
              TextButton(
                onPressed: isSaving
                    ? null
                    : () async {
                        if (controller.text.trim().isEmpty) return;

                        setDialogState(() => isSaving = true);
                        try {
                          await profileCubit.updateFullName(controller.text);
                          if (dialogContext.mounted) {
                            Navigator.of(dialogContext).pop(true);
                          }
                        } catch (e) {
                          if (dialogContext.mounted) {
                            setDialogState(() => isSaving = false);
                            context.showSnackBar(
                              e.toString().replaceFirst("Exception: ", ""),
                            );
                          }
                        }
                      },
                child: Text(
                  isSaving
                      ? AppStrings.translate(langCode, 'saving')
                      : AppStrings.translate(langCode, 'save'),
                ),
              ),
            ],
          );
        },
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) => controller.dispose());

    if (updated == true && context.mounted) {
      context.showSnackBar(
        AppStrings.translate(langCode, 'profile_name_updated'),
      );
    }
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final langCode = context.read<LocaleCubit>().state.languageCode;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppStrings.translate(langCode, 'logout')),
        content: Text(AppStrings.translate(langCode, 'logout_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(AppStrings.translate(langCode, 'cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: context.expenseAccent),
            child: Text(AppStrings.translate(langCode, 'logout')),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await sl<AuthService>().signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final firebaseUser = sl<AuthService>().currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.tr('nav_profile'),
          style: TextStyle(
            fontSize: 20,
            fontWeight: .bold,
            color: context.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) {
            final profile = state.user;
            final fullName =
                profile?.fullName ??
                firebaseUser?.displayName ??
                firebaseUser?.email?.split('@').first ??
                "MoneyMate User";
            final email = profile?.email ?? firebaseUser?.email ?? '';
            final memberSince =
                profile?.createdAt ??
                firebaseUser?.metadata.creationTime ??
                DateTime.now();

            return CustomScrollView(
              slivers: [
                // Profile Summary Card
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                    child: Container(
                      padding: .all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: context.isDark
                              ? [
                                  context.cardBg,
                                  const Color(0xFF064E3B)
                                      .withValues(alpha: 0.45),
                                ]
                              : [
                                  Colors.white,
                                  const Color(0xFFECFDF5)
                                      .withValues(alpha: 0.7),
                                ],
                          begin: .topLeft,
                          end: .bottomRight,
                        ),
                        borderRadius: .circular(24),
                        border: Border.all(color: context.borderColor),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Avatar
                          Stack(
                            children: [
                              Container(
                                width: 78,
                                height: 78,
                                decoration: BoxDecoration(
                                  color: context.incomeBg,
                                  shape: .circle,
                                  border: .all(color: context.cardBg, width: 3),
                                ),
                                alignment: .center,
                                child: Text(
                                  _getInitial(fullName),
                                  style: TextStyle(
                                    fontSize: 26,
                                    fontWeight: .bold,
                                    color: context.incomeAccent,
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: GestureDetector(
                                  onTap: () {
                                    _showEditNameDialog(context, fullName);
                                  },
                                  child: Container(
                                    padding: .all(6),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      shape: .circle,
                                      border: .all(
                                        color: context.cardBg,
                                        width: 2,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.edit,
                                      size: 13,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Name and Email
                          Text(
                            fullName,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: .bold,
                              color: context.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            email,
                            style: TextStyle(
                              fontSize: 13,
                              color: context.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            "${context.tr('member_since')}: ${DateFormat('MMM yyyy').format(memberSince)}",
                            style: TextStyle(
                              fontSize: 11,
                              color: context.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Account Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      children: [
                        _SectionHeader(
                          title: context.tr('account'),
                          subtitle: context.tr('identity_sync'),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: context.cardBg,
                            borderRadius: .circular(20),
                            border: Border.all(color: context.borderColor),
                          ),
                          child: Column(
                            children: [
                              _SettingsTile(
                                icon: Icons.badge_outlined,
                                title: context.tr('personal_info'),
                                subtitle: context.tr('update_display_name'),
                                trailing: Icon(
                                  Icons.chevron_right,
                                  color: context.textSecondary,
                                ),
                                onTap: () =>
                                    _showEditNameDialog(context, fullName),
                              ),
                              const _TileDivider(),
                              _SettingsTile(
                                icon: Icons.category_outlined,
                                title: context.tr('manage_categories'),
                                subtitle: context.tr('manage_categories_sub'),
                                trailing: Icon(
                                  Icons.chevron_right,
                                  color: context.textSecondary,
                                ),
                                onTap: () => context.push('/categories'),
                              ),
                              const _TileDivider(),
                              _SettingsTile(
                                icon: Icons.payment_outlined,
                                title: context.tr('default_currency'),
                                subtitle: context.tr('currency_sub'),
                                trailing: Container(
                                  padding: .symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: .circular(10),
                                    color: context.subtleSurface,
                                  ),
                                  child: Row(
                                    mainAxisSize: .min,
                                    spacing: 4,
                                    children: [
                                      Text(
                                        'MMK',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: .bold,
                                          color: context.textPrimary,
                                        ),
                                      ),
                                      Icon(
                                        Icons.lock_outline,
                                        size: 16,
                                        color: context.textSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 20)),

                // Preferences Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      children: [
                        _SectionHeader(
                          title: context.tr('preferences'),
                          subtitle: context.tr('theme_and_language'),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: context.cardBg,
                            borderRadius: .circular(20),
                            border: Border.all(color: context.borderColor),
                          ),
                          child: Column(
                            children: [
                              BlocBuilder<ThemeCubit, ThemeMode>(
                                builder: (context, themeMode) {
                                  final subtitleKey = switch (themeMode) {
                                    ThemeMode.system => 'theme_system_sub',
                                    ThemeMode.light => 'theme_light_sub',
                                    ThemeMode.dark => 'theme_dark_sub',
                                  };

                                  final icon = switch (themeMode) {
                                    ThemeMode.system =>
                                      Icons.brightness_auto_outlined,
                                    ThemeMode.light =>
                                      Icons.light_mode_outlined,
                                    ThemeMode.dark => Icons.dark_mode_outlined,
                                  };

                                  return _ThemeSwitcher(
                                    icon: icon,
                                    subtitle: context.tr(subtitleKey),
                                    themeMode: themeMode,
                                  );
                                },
                              ),
                              const _TileDivider(),
                              BlocBuilder<LocaleCubit, Locale>(
                                builder: (context, locale) {
                                  return Padding(
                                    padding: .symmetric(
                                      horizontal: 14,
                                      vertical: 14,
                                    ),
                                    child: Column(
                                      crossAxisAlignment: .start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              width: 38,
                                              height: 38,
                                              decoration: BoxDecoration(
                                                color: context.incomeBg,
                                                borderRadius: .circular(11),
                                              ),
                                              child: Icon(
                                                Icons.language_outlined,
                                                size: 19,
                                                color: context.incomeAccent,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: .start,
                                                children: [
                                                  Text(
                                                    context.tr('language'),
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight: .bold,
                                                      color:
                                                          context.textPrimary,
                                                    ),
                                                  ),
                                                  Text(
                                                    context.tr('language_sub'),
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color:
                                                          context.textSecondary,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        SizedBox(
                                          width: double.infinity,
                                          child: SegmentedButton<String>(
                                            showSelectedIcon: false,
                                            segments: const [
                                              ButtonSegment(
                                                value: 'en',
                                                label: Text(
                                                  'English',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ),
                                              ButtonSegment(
                                                value: 'my',
                                                label: Text(
                                                  'မြန်မာ (Burmese)',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ),
                                            ],
                                            selected: {locale.languageCode},
                                            onSelectionChanged: (selection) {
                                              context
                                                  .read<LocaleCubit>()
                                                  .setLocale(
                                                    Locale(selection.first),
                                                  );
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 20)),

                // Logout Button
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                    child: PrimaryButton(
                      backgroundColor: AppColors.expense.withValues(
                        alpha: 0.85,
                      ),
                      foregroundColor: Colors.white,
                      label: context.tr('logout'),
                      onPressed: () => _confirmSignOut(context),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ThemeSwitcher extends StatelessWidget {
  const _ThemeSwitcher({
    required this.icon,
    required this.subtitle,
    required this.themeMode,
  });

  final IconData icon;
  final String subtitle;
  final ThemeMode themeMode;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: .symmetric(horizontal: 14, vertical: 14),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: context.incomeBg,
                  borderRadius: .circular(11),
                ),
                child: Icon(icon, size: 19, color: context.incomeAccent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      context.tr('appearance'),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: .w600,
                        color: context.textPrimary,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(
                    context.tr('theme_system'),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(
                    context.tr('theme_light'),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(
                    context.tr('theme_dark'),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
              selected: {themeMode},
              onSelectionChanged: (selection) {
                context.read<ThemeCubit>().setThemeMode(selection.first);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: .spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: .bold,
            color: context.textPrimary,
          ),
        ),
        // Text(
        //   subtitle,
        //   style: TextStyle(
        //     fontSize: 12,
        //     fontWeight: .w500,
        //     color: context.textSecondary,
        //   ),
        // ),
      ],
    );
  }
}

class _TileDivider extends StatelessWidget {
  const _TileDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 62,
      endIndent: 16,
      color: context.borderColor,
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: .circular(18),
      child: Padding(
        padding: const .symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: context.incomeBg,
                borderRadius: .circular(11),
              ),
              child: Icon(icon, size: 19, color: context.incomeAccent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: .w600,
                      color: context.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: context.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing,
          ],
        ),
      ),
    );
  }
}
