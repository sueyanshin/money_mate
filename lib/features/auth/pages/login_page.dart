import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:money_mate/core/extensions/snackbar_extension.dart';
import 'package:money_mate/core/extensions/theme_extension.dart';
import 'package:money_mate/core/localization/app_localizations.dart';
import 'package:money_mate/core/localization/cubit/locale_cubit.dart';
import 'package:money_mate/core/theme/app_colors.dart';
import 'package:money_mate/features/auth/cubit/login_cubit.dart';
import 'package:money_mate/features/auth/cubit/login_state.dart';
import 'package:money_mate/main.dart';
import 'package:money_mate/widgets/primary_button.dart';
import 'package:money_mate/widgets/primary_text_field.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LoginCubit>(),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => __LoginViewState();
}

class __LoginViewState extends State<_LoginView> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool isPasswordVisible = false;

  void _login() {
    if (!_formKey.currentState!.validate()) return;
    context.read<LoginCubit>().login(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMy = context.watch<LocaleCubit>().isMyanmar;

    return Scaffold(
      body: BlocConsumer<LoginCubit, LoginState>(
        listener: (context, state) {
          if (state is LoginFailure) {
            context.showSnackBar(
              state.errorMessage,
              backgroundColor: AppColors.expense,
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is LoginLoading;

          return SafeArea(
            child: SingleChildScrollView(
              padding: .symmetric(horizontal: 16),
              child: Column(
                spacing: 8,
                mainAxisAlignment: .center,
                crossAxisAlignment: .stretch,
                children: [
                  const SizedBox(height: 12),

                  // Top-Right Compact Language Toggle Pill
                  Align(
                    alignment: Alignment.centerRight,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () =>
                          context.read<LocaleCubit>().toggleLanguage(!isMy),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: context.cardBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: context.borderColor),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.language_outlined,
                              size: 16,
                              color: context.incomeAccent,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isMy ? 'မြန်မာ' : 'EN',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: context.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Image.asset(
                    "assets/images/money-mate.png",
                    width: 60,
                    height: 60,
                  ),

                  Text(
                    context.tr('welcome_back'),
                    textAlign: .center,
                    style: theme.textTheme.titleLarge!.copyWith(
                      fontSize: 24,
                      height: 1.3,
                      color: context.textPrimary,
                    ),
                  ),
                  Text(
                    context.tr('login_subtitle'),
                    style: theme.textTheme.bodyMedium!.copyWith(
                      fontWeight: .w400,
                      fontSize: 14,
                      height: 1.4,
                      color: context.textSecondary,
                    ),
                    textAlign: .center,
                  ),

                  const SizedBox(height: 20),

                  // Form Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 32,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          spacing: 20,
                          children: [
                            PrimaryTextField(
                              controller: _emailController,
                              label: context.tr('email_address'),
                              hint: 'mgmg@example.com',
                              prefixIcon: Icons.email_outlined,
                              isEnable: !isLoading,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return context.tr('email_required');
                                }
                                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                                    .hasMatch(value.trim())) {
                                  return context.tr('email_invalid');
                                }
                                return null;
                              },
                            ),
                            PrimaryTextField(
                              controller: _passwordController,
                              label: context.tr('password'),
                              hint: context.tr('enter_password'),
                              isPassword: true,
                              isEnable: !isLoading,
                              obscureText: !isPasswordVisible,
                              prefixIcon: Icons.lock_outline,
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    isPasswordVisible = !isPasswordVisible;
                                  });
                                },
                                icon: Icon(
                                  !isPasswordVisible
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: context.textSecondary,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return context.tr('password_required');
                                }
                                if (value.length < 6) {
                                  return context.tr('password_min_length');
                                }
                                return null;
                              },
                            ),
                            SizedBox(
                              width: double.infinity,
                              child: PrimaryButton(
                                label: isLoading
                                    ? context.tr('loading')
                                    : context.tr('login'),
                                onPressed: isLoading ? null : _login,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    spacing: 8,
                    mainAxisAlignment: .center,
                    children: [
                      Text(
                        context.tr('no_account'),
                        style: TextStyle(color: context.textSecondary),
                      ),
                      InkWell(
                        onTap: isLoading ? null : () => context.push("/signup"),
                        child: Text(
                          context.tr('sign_up_free'),
                          style: TextStyle(
                            decoration: .underline,
                            decorationColor: context.incomeAccent,
                            color: context.incomeAccent,
                            fontWeight: .bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
