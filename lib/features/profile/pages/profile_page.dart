import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:money_mate/core/extensions/snackbar_extension.dart';
import 'package:money_mate/core/theme/app_colors.dart';
import 'package:money_mate/features/profile/cubit/profile_cubit.dart';
import 'package:money_mate/features/profile/cubit/profile_state.dart';
import 'package:money_mate/main.dart';
import 'package:money_mate/services/auth_service.dart';
import 'package:money_mate/widgets/primary_button.dart';

class ProfilePage extends StatelessWidget {
  const new({super.key});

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
    bool isSaving = false;

    final updated = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            title: Text('Personal Information'),
            content: TextField(
              controller: controller,
              autofocus: true,
              textCapitalization: .words,
              enabled: !isSaving,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                border: OutlineInputBorder(),
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSaving
                    ? null
                    : () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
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
                        controller.dispose();
                      },
                child: isSaving ? Text('Saving...') : Text('Save'),
              ),
            ],
          );
        },
      ),
    );
    if (updated == true && context.mounted) {
      context.showSnackBar('Profile name updated successfully');
    }
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Logout'),
        content: const Text('Are you sure you want to log out of MoneyMate?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Logout'),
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
                // profile summary card
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                    child: Container(
                      padding: .all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.white,
                            const Color(0xFFECFDF5).withValues(alpha: 0.7),
                          ],
                          begin: .topLeft,
                          end: .bottomRight,
                        ),
                        borderRadius: .circular(24),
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
                                  color: const Color(0xFFD1FAE5),
                                  shape: .circle,
                                  border: .all(color: Colors.white, width: 3),
                                ),
                                alignment: .center,
                                child: Text(
                                  _getInitial(fullName),
                                  style: TextStyle(
                                    fontSize: 26,
                                    fontWeight: .bold,
                                    color: AppColors.primary,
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
                                        color: Colors.white,
                                        width: 2,
                                      ),
                                    ),
                                    child: Icon(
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
                          // Name and email
                          Text(
                            fullName,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: .bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            email,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            "Member since: ${DateFormat('MMM yyyy').format(memberSince)}",
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textPrimary,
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
                          title: 'Account',
                          subtitle: 'Identity & Sync',
                        ),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: .circular(20),
                          ),
                          child: Column(
                            children: [
                              _SettingsTile(
                                icon: Icons.badge_outlined,
                                title: 'Personal Information',
                                subtitle: 'Update your display name',
                                trailing: Icon(
                                  Icons.chevron_right,
                                  color: AppColors.textMuted,
                                ),
                                onTap: () =>
                                    _showEditNameDialog(context, fullName),
                              ),
                              _TileDivider(),
                              _SettingsTile(
                                icon: Icons.category_outlined,
                                title: 'Manage Categories',
                                subtitle:
                                    'Create, edit or delete custom categories',
                                trailing: (Icon(
                                  Icons.chevron_right,
                                  color: AppColors.textMuted,
                                )),
                                onTap: () => context.push('/categories'),
                              ),
                              _TileDivider(),
                              _SettingsTile(
                                icon: Icons.payment_outlined,
                                title: 'Default Currency',
                                subtitle: 'System fixed regional payment',
                                trailing: Container(
                                  padding: .symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: .circular(10),
                                    color: AppColors.infoBg,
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
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      Icon(
                                        Icons.lock_outline,
                                        size: 20,
                                        color: AppColors.textMuted,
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

                SliverToBoxAdapter(child: SizedBox(height: 20)),
                // Logout btn
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: PrimaryButton(
                      backgroundColor: AppColors.expense.withValues(alpha: 0.8),
                      label: "Logout",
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

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const new({required this.title, required this.subtitle});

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
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            fontWeight: .w500,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}

class _TileDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 62,
      endIndent: 16,
      color: Colors.grey.shade100,
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  const new({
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
                color: AppColors.successAccentBg.withValues(alpha: 0.7),
                borderRadius: .circular(11),
              ),
              child: Icon(icon, size: 19, color: AppColors.primary),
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
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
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
