import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:money_mate/core/extensions/snackbar_extension.dart';
import 'package:money_mate/core/extensions/theme_extension.dart';
import 'package:money_mate/core/localization/app_localizations.dart';
import 'package:money_mate/core/theme/app_colors.dart';
import 'package:money_mate/features/auth/cubit/signup_cubit.dart';
import 'package:money_mate/features/auth/cubit/signup_state.dart';
import 'package:money_mate/main.dart';
import 'package:money_mate/widgets/primary_button.dart';
import 'package:money_mate/widgets/primary_text_field.dart';

class SignupPage extends StatelessWidget {
  const SignupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SignUpCubit>(),
      child: const _SignUpForm(),
    );
  }
}

class _SignUpForm extends StatefulWidget {
  const _SignUpForm();

  @override
  State<_SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<_SignUpForm> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _cPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool isPasswordVisible = false;
  bool isCPasswordVisible = false;

  void _signUp() {
    if (!_formKey.currentState!.validate()) return;
    context.read<SignUpCubit>().signUp(
      fullName: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _cPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('register')), centerTitle: true),
      body: BlocConsumer<SignUpCubit, SignUpState>(
        listener: (context, state) {
          if (state is SignUpFailure) {
            context.showSnackBar(
              state.errorMessage,
              backgroundColor: AppColors.expense,
            );
          } else if (state is SignUpSuccess) {
            context.showSnackBar("Welcome, ${state.user.email}!");
          }
        },
        builder: (context, state) {
          final isLoading = state is SignUpLoading;

          return SafeArea(
            child: SingleChildScrollView(
              padding: .symmetric(horizontal: 16),
              child: Column(
                spacing: 8,
                mainAxisAlignment: .center,
                crossAxisAlignment: .start,
                children: [
                  Text(
                    context.tr('create_account'),
                    style: theme.textTheme.titleLarge!.copyWith(
                      fontSize: 24,
                      height: 1.3,
                      color: context.textPrimary,
                    ),
                  ),
                  Text(
                    context.tr('signup_subtitle'),
                    style: theme.textTheme.bodyMedium!.copyWith(
                      fontWeight: .w400,
                      fontSize: 14,
                      height: 1.4,
                      color: context.textSecondary,
                    ),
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
                            // Name
                            PrimaryTextField(
                              controller: _nameController,
                              label: context.tr('full_name'),
                              hint: 'Mg Mg',
                              isEnable: !isLoading,
                              prefixIcon: Icons.person,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return context.tr('name_required');
                                }
                                return null;
                              },
                            ),

                            // Email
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

                            // Password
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
                                  isPasswordVisible
                                      ? Icons.visibility
                                      : Icons.visibility_off,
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

                            // Confirm Password
                            PrimaryTextField(
                              controller: _cPasswordController,
                              label: context.tr('confirm_password'),
                              hint: context.tr('enter_password'),
                              isPassword: true,
                              isEnable: !isLoading,
                              obscureText: !isCPasswordVisible,
                              prefixIcon: Icons.lock_outline,
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    isCPasswordVisible = !isCPasswordVisible;
                                  });
                                },
                                icon: Icon(
                                  isCPasswordVisible
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                  color: context.textSecondary,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return context.tr(
                                    'confirm_password_required',
                                  );
                                }
                                if (_passwordController.text !=
                                    _cPasswordController.text) {
                                  return context.tr('passwords_not_match');
                                }
                                return null;
                              },
                            ),

                            SizedBox(
                              width: double.infinity,
                              child: PrimaryButton(
                                label: isLoading
                                    ? context.tr('loading')
                                    : context.tr('sign_up'),
                                onPressed: isLoading ? null : _signUp,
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
                        context.tr('already_have_account'),
                        style: TextStyle(color: context.textSecondary),
                      ),
                      InkWell(
                        onTap: isLoading ? null : () => context.pop(),
                        child: Text(
                          context.tr('login'),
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
