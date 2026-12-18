import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:money_mate/core/extensions/snackbar_extension.dart';
import 'package:money_mate/core/extensions/theme_extension.dart';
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
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CategoryCubit>(),
      child: _ManageCategoriesView(),
    );
  }
}

class _ManageCategoriesView extends StatefulWidget {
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

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text(
          'Delete ${category.name}? Existing transactions using this category will keep their history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: TextButton.styleFrom(foregroundColor: context.textSecondary),
            child: const Text('Cancel'),
          ),
          PrimaryButton(
            backgroundColor: context.expenseBg,
            foregroundColor: context.expenseAccent,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            label: 'Delete',
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await categoryCubit.deleteCategory(category);
      if (context.mounted) {
        context.showSnackBar("${category.name} deleted");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Categories'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: IconButton.filled(
              onPressed: () => AddCategoryBottomSheet.show(
                context,
                initialType: _selectedType,
              ),
              icon: Icon(Icons.add),
              style: IconButton.styleFrom(foregroundColor: Colors.white),
            ),
          ),
        ],
      ),

      body: BlocBuilder<CategoryCubit, CategoryState>(
        builder: (context, state) {
          if (state is CategoryLoading || state is CategoryInitial) {
            return LoadingView();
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
                          label: 'Expense (${loaded.expenseCategories.length})',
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
                          label: 'Income (${loaded.incomeCategories.length})',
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
                      // Custom categories section
                      Row(
                        mainAxisAlignment: .spaceBetween,
                        children: [
                          Text(
                            'Custom Categories',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: .bold,
                              color: context.textPrimary,
                            ),
                          ),
                          Text(
                            '${customCategories.length} created',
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
                          title: 'No custom categories yet',
                          message: 'Tap + at the top right to create your own category',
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
                            separatorBuilder: (_, _) => Divider(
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
                      // built in default categories section
                      Row(
                        mainAxisAlignment: .spaceBetween,
                        children: [
                          Text(
                            'Default Categories',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: .bold,
                              color: context.textPrimary,
                            ),
                          ),
                          Text(
                            'Built-in',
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
                          separatorBuilder: (_, _) => Divider(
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

  const new({required this.category, this.onEdit, this.onDelete});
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
              category.name,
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
                    'Default',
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
                  tooltip: 'Edit',
                  icon: Icon(
                    Icons.edit_outlined,
                    size: 20,
                    color: context.incomeAccent,
                  ),
                ),
                IconButton(
                  onPressed: onDelete,
                  tooltip: 'Delete',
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
