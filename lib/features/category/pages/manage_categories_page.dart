import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:money_mate/core/extensions/snackbar_extension.dart';
import 'package:money_mate/core/extensions/theme_extension.dart';
import 'package:money_mate/core/localization/app_localizations.dart';
import 'package:money_mate/core/localization/cubit/locale_cubit.dart';
import 'package:money_mate/features/category/cubit/category_cubit.dart';
import 'package:money_mate/features/category/cubit/category_state.dart';
import 'package:money_mate/features/category/pages/add_category_bottom_sheet.dart';
import 'package:money_mate/main.dart';
import 'package:money_mate/models/category_model.dart';
import 'package:money_mate/widgets/empty_view.dart';
import 'package:money_mate/widgets/error_view.dart';
import 'package:money_mate/widgets/loading_view.dart';
import 'package:money_mate/widgets/primary_button.dart';
import 'package:money_mate/widgets/segment_tab.dart';

class ManageCategoriesPage extends StatelessWidget {
  const ManageCategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CategoryCubit>(),
      child: const _ManageCategoriesView(),
    );
  }
}

class _ManageCategoriesView extends StatefulWidget {
  const _ManageCategoriesView();

  @override
  State<_ManageCategoriesView> createState() => _ManageCategoriesViewState();
}

class _ManageCategoriesViewState extends State<_ManageCategoriesView> {
  TransactionType _selectedType = TransactionType.expense;

  Future<void> confirmDelete(
    BuildContext context,
    CategoryModel category,
  ) async {
    final categoryCubit = context.read<CategoryCubit>();
    final langCode = context.read<LocaleCubit>().state.languageCode;
    final isMy = langCode == 'my';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppStrings.translate(langCode, 'delete_category')),
        content: SingleChildScrollView(
          child: Text(
            isMy
                ? '"${category.name}" အမျိုးအစားကို ဖျက်မည်လား? ဤအမျိုးအစားဖြင့် မှတ်တမ်းတင်ထားပြီးသော ငွေစာရင်းများ ဆက်လက်ကျန်ရှိနေပါမည်။'
                : 'Delete "${category.name}"? Existing transactions using this category will keep their history.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: TextButton.styleFrom(foregroundColor: context.textSecondary),
            child: Text(AppStrings.translate(langCode, 'cancel')),
          ),
          PrimaryButton(
            backgroundColor: context.expenseBg,
            foregroundColor: context.expenseAccent,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            label: AppStrings.translate(langCode, 'delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await categoryCubit.deleteCategory(category);
      if (context.mounted) {
        context.showSnackBar(
          isMy
              ? '"${category.name}" ဖျက်ပြီးပါပြီ'
              : '"${category.name}" deleted',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMy = context.watch<LocaleCubit>().isMyanmar;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('manage_categories')),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: IconButton.filled(
              onPressed: () => AddCategoryBottomSheet.show(
                context,
                initialType: _selectedType,
              ),
              icon: const Icon(Icons.add),
              style: IconButton.styleFrom(foregroundColor: Colors.white),
            ),
          ),
        ],
      ),
      body: BlocBuilder<CategoryCubit, CategoryState>(
        builder: (context, state) {
          if (state is CategoryLoading || state is CategoryInitial) {
            return const LoadingView();
          }

          if (state is CategoryError) {
            return ErrorView(errorMessage: state.message);
          }

          final loaded = state as CategoryLoaded;

          final categories = _selectedType == TransactionType.expense
              ? loaded.expenseCategories
              : loaded.incomeCategories;

          final customCategories = categories
              .where((c) => !c.isDefault)
              .toList();
          final defaultCategories = categories
              .where((c) => c.isDefault)
              .toList();

          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              children: [
                Container(
                  padding: .all(4),
                  decoration: BoxDecoration(
                    color: context.subtleSurface,
                    borderRadius: .circular(25),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SegmentTab(
                          label:
                              "${context.tr('expense')} (${loaded.expenseCategories.length})",
                          isSelected: _selectedType == TransactionType.expense,
                          onTap: () {
                            setState(() {
                              _selectedType = TransactionType.expense;
                            });
                          },
                        ),
                      ),
                      Expanded(
                        child: SegmentTab(
                          label:
                              "${context.tr('income')} (${loaded.incomeCategories.length})",
                          isSelected: _selectedType == TransactionType.income,
                          onTap: () {
                            setState(() {
                              _selectedType = TransactionType.income;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: .fromLTRB(0, 16, 0, 32),
                    children: [
                      // Custom Categories Section
                      Row(
                        mainAxisAlignment: .spaceBetween,
                        children: [
                          Text(
                            context.tr('custom_categories'),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: .bold,
                              color: context.textPrimary,
                            ),
                          ),
                          Text(
                            isMy
                                ? '${customCategories.length} ခု ဖန်တီးထားသည်'
                                : '${customCategories.length} created',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: .bold,
                              color: context.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      if (customCategories.isEmpty)
                        EmptyView(
                          icon: Icons.category_outlined,
                          title: context.tr('no_custom_categories'),
                          message: context.tr('no_custom_categories_sub'),
                        )
                      else
                        Container(
                          decoration: BoxDecoration(
                            color: context.cardBg,
                            borderRadius: .circular(18),
                            border: Border.all(color: context.borderColor),
                          ),
                          child: ListView.separated(
                            padding: .zero,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: customCategories.length,
                            separatorBuilder: (_, __) => Divider(
                              height: 1,
                              indent: 66,
                              endIndent: 16,
                              color: context.borderColor,
                            ),
                            itemBuilder: (context, index) {
                              final cat = customCategories[index];
                              return _CategoryManageTile(
                                category: cat,
                                onEdit: () => AddCategoryBottomSheet.show(
                                  context,
                                  initialType: cat.type,
                                  existingCategory: cat,
                                ),
                                onDelete: () => confirmDelete(context, cat),
                              );
                            },
                          ),
                        ),
                      const SizedBox(height: 22),

                      // Built-in Default Categories Section
                      Row(
                        mainAxisAlignment: .spaceBetween,
                        children: [
                          Text(
                            context.tr('default_categories'),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: .bold,
                              color: context.textPrimary,
                            ),
                          ),
                          Text(
                            context.tr('built_in'),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: .bold,
                              color: context.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      Container(
                        decoration: BoxDecoration(
                          color: context.cardBg,
                          borderRadius: .circular(18),
                          border: Border.all(color: context.borderColor),
                        ),
                        child: ListView.separated(
                          padding: .zero,
                          shrinkWrap: true,
                          itemCount: defaultCategories.length,
                          physics: const NeverScrollableScrollPhysics(),
                          separatorBuilder: (_, __) => Divider(
                            height: 1,
                            indent: 66,
                            endIndent: 16,
                            color: context.borderColor,
                          ),
                          itemBuilder: (context, index) {
                            final cat = defaultCategories[index];
                            return _CategoryManageTile(category: cat);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CategoryManageTile extends StatelessWidget {
  final CategoryModel category;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _CategoryManageTile({
    required this.category,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final badgeColor = Color(category.colorValue);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.14),
              borderRadius: .circular(12),
            ),
            child: Icon(category.icon, color: category.color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              context.trCategory(category.id, category.name),
              style: TextStyle(
                fontSize: 15,
                fontWeight: .w600,
                color: context.textPrimary,
              ),
            ),
          ),
          if (category.isDefault)
            Container(
              padding: .symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: context.subtleSurface,
                borderRadius: .circular(10),
              ),
              child: Row(
                mainAxisSize: .min,
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 12,
                    color: context.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    context.tr('default_badge'),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: .w600,
                      color: context.textSecondary,
                    ),
                  ),
                ],
              ),
            )
          else
            Row(
              mainAxisSize: .min,
              children: [
                IconButton(
                  onPressed: onEdit,
                  tooltip: context.tr('edit'),
                  icon: Icon(
                    Icons.edit_outlined,
                    size: 20,
                    color: context.incomeAccent,
                  ),
                ),
                IconButton(
                  onPressed: onDelete,
                  tooltip: context.tr('delete'),
                  icon: Icon(
                    Icons.delete_outlined,
                    size: 20,
                    color: context.expenseAccent,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
