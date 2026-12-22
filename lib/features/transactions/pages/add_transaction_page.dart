import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:money_mate/core/constants/default_categories.dart';
import 'package:money_mate/core/extensions/snackbar_extension.dart';
import 'package:money_mate/core/extensions/theme_extension.dart';
import 'package:money_mate/core/localization/app_localizations.dart';
import 'package:money_mate/core/localization/cubit/locale_cubit.dart';
import 'package:money_mate/core/theme/app_colors.dart';
import 'package:money_mate/features/category/cubit/category_cubit.dart';
import 'package:money_mate/features/category/cubit/category_state.dart';
import 'package:money_mate/features/category/pages/add_category_bottom_sheet.dart';
import 'package:money_mate/features/transactions/cubit/add_transaction_cubit.dart';
import 'package:money_mate/features/transactions/cubit/add_transaction_state.dart';
import 'package:money_mate/features/transactions/widgets/amount_text_field_card.dart';
import 'package:money_mate/features/transactions/widgets/category_card.dart';
import 'package:money_mate/main.dart';
import 'package:money_mate/models/category_model.dart';
import 'package:money_mate/models/transaction_model.dart';
import 'package:money_mate/services/transaction_service.dart';
import 'package:money_mate/widgets/primary_button.dart';
import 'package:money_mate/widgets/primary_text_field.dart';
import 'package:money_mate/widgets/segment_tab.dart';

class AddTransactionPage extends StatelessWidget {
  final TransactionModel? transaction;
  const AddTransactionPage({super.key, this.transaction});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AddTransactionCubit(
            transactionService: sl<TransactionService>(),
            existingTransaction: transaction,
          ),
        ),
        BlocProvider(create: (_) => sl<CategoryCubit>()),
      ],
      child: _AddTransactionView(existingTransaction: transaction),
    );
  }
}

class _AddTransactionView extends StatefulWidget {
  final TransactionModel? existingTransaction;
  const _AddTransactionView({required this.existingTransaction});

  @override
  State<_AddTransactionView> createState() => __AddTransactionViewState();
}

class __AddTransactionViewState extends State<_AddTransactionView> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _dateController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? _lastAutoTitle;

  String _localizedCategoryLabel(CategoryModel category) {
    final langCode = context.read<LocaleCubit>().state.languageCode;
    return AppStrings.categoryName(
      langCode,
      categoryId: category.id,
      fallbackName: category.name,
    );
  }

  @override
  void initState() {
    super.initState();
    final tx = widget.existingTransaction;
    if (tx != null) {
      _titleController.text = tx.title;
      _amountController.text = tx.amount % 1 == 0
          ? tx.amount.toInt().toString()
          : tx.amount.toString();
      _noteController.text = tx.note ?? "";
      _dateController.text = DateFormat("MMM d, yyyy").format(tx.dateTime);
    } else {
      _dateController.text = DateFormat("MMM d, yyyy").format(DateTime.now());
      final initialCat = DefaultCategories.expense.first;
      final localizedName = _localizedCategoryLabel(initialCat);
      _titleController.text = localizedName;
      _lastAutoTitle = localizedName;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    _dateController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _onCategoryTapped(CategoryModel category) {
    context.read<AddTransactionCubit>().selectCategory(category);
    final currentText = _titleController.text.trim();
    final localizedName = _localizedCategoryLabel(category);

    // Auto-fill with localized category name if empty or still auto-filled
    if (currentText.isEmpty || currentText == _lastAutoTitle) {
      _titleController.text = localizedName;
      _lastAutoTitle = localizedName;
    }
  }

  Future<void> _selectDate(DateTime currentDate) async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: currentDate.isAfter(now) ? now : currentDate,
      firstDate: DateTime(2020),
      lastDate: now,
      helpText: context.read<LocaleCubit>().isMyanmar
          ? 'ရက်စွဲရွေးချယ်ပါ'
          : 'Select Date',
    );
    if (picked != null && mounted) {
      final updateDateTime = DateTime(
        picked.year,
        picked.month,
        picked.day,
        now.hour,
        now.minute,
        now.second,
      );

      context.read<AddTransactionCubit>().changeDateTime(updateDateTime);
      _dateController.text = DateFormat("MMM d, yyyy").format(updateDateTime);
    }
  }

  void _onSave() {
    if (!_formKey.currentState!.validate()) return;
    final rawAmount = _amountController.text.replaceAll(",", "").trim();
    final amount = double.tryParse(rawAmount) ?? 0.0;

    context.read<AddTransactionCubit>().submitTransaction(
      amount: amount,
      title: _titleController.text,
      note: _noteController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<AddTransactionCubit, AddTransactionState>(
      listenWhen: (prev, curr) =>
          prev.type != curr.type || prev.status != curr.status,
      listener: (context, state) {
        final currentText = _titleController.text.trim();
        final localizedName = _localizedCategoryLabel(state.selectedCategory);
        if (currentText.isEmpty || currentText == _lastAutoTitle) {
          _titleController.text = localizedName;
          _lastAutoTitle = localizedName;
        }

        if (state.status == AddTransactionStatus.failure &&
            state.errorMessage != null) {
          context.showSnackBar(
            state.errorMessage,
            backgroundColor: AppColors.expense,
          );
        } else if (state.status == AddTransactionStatus.success) {
          context.showSnackBar(context.tr('transaction_saved', listen: false));
          context.pop();
        }
      },
      builder: (context, txState) {
        final isExpense = txState.type == TransactionType.expense;
        final isSubmitting = txState.status == AddTransactionStatus.submitting;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.existingTransaction != null
                  ? context.tr('edit_transaction')
                  : context.tr('add_transaction'),
            ),
          ),
          body: SingleChildScrollView(
            padding: .symmetric(horizontal: 16),
            child: Form(
              key: _formKey,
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
                            label: context.tr('expense'),
                            isSelected: txState.type == TransactionType.expense,
                            onTap: () {
                              context.read<AddTransactionCubit>().changeType(
                                TransactionType.expense,
                              );
                            },
                          ),
                        ),
                        Expanded(
                          child: SegmentTab(
                            label: context.tr('income'),
                            isSelected: txState.type == TransactionType.income,
                            onTap: () {
                              context.read<AddTransactionCubit>().changeType(
                                TransactionType.income,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Amount
                  AmountTextFieldCard(
                    isExpense: isExpense,
                    amountController: _amountController,
                  ),
                  const SizedBox(height: 20),

                  // Select Category
                  Row(
                    mainAxisAlignment: .spaceBetween,
                    children: [
                      Text(
                        context.tr('select_category'),
                        style: TextStyle(
                          fontWeight: .bold,
                          color: theme.colorScheme.onSurface,
                          fontSize: 14,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          AddCategoryBottomSheet.show(
                            context,
                            initialType: txState.type,
                          );
                        },
                        child: Text(
                          context.tr('add_new'),
                          style: const TextStyle(
                            fontWeight: .bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Category Grid (Default + Custom)
                  BlocBuilder<CategoryCubit, CategoryState>(
                    builder: (context, catState) {
                      if (catState is CategoryLoading) {
                        return const SizedBox(
                          height: 110,
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }

                      final List<CategoryModel> categories =
                          catState is CategoryLoaded
                          ? (isExpense
                                ? catState.expenseCategories
                                : catState.incomeCategories)
                          : [];

                      return GridView.builder(
                        padding: .zero,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              mainAxisExtent: 110,
                            ),
                        itemCount: categories.length,
                        itemBuilder: (context, index) {
                          final category = categories[index];
                          final isSelected =
                              category.id == txState.selectedCategory.id;

                          return CategoryCard(
                            category: category,
                            isSelected: isSelected,
                            onTap: () => _onCategoryTapped(category),
                          );
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  // Details Info Textfields
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        spacing: 20,
                        children: [
                          ValueListenableBuilder<TextEditingValue>(
                            valueListenable: _titleController,
                            builder: (context, value, _) {
                              return PrimaryTextField(
                                controller: _titleController,
                                label: context.tr('title'),
                                hint: "City Mart Groceries",
                                prefixIcon: Icons.shopping_bag_outlined,
                                suffixIcon: value.text.isNotEmpty
                                    ? IconButton(
                                        onPressed: () {
                                          _titleController.clear();
                                        },
                                        icon: const Icon(Icons.close, size: 18),
                                        tooltip: 'Clear title',
                                      )
                                    : null,
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return context.tr(
                                      'title_required',
                                      listen: false,
                                    );
                                  }
                                  return null;
                                },
                              );
                            },
                          ),
                          PrimaryTextField(
                            onTap: () => _selectDate(txState.dateTime),
                            controller: _dateController,
                            label: context.tr('date'),
                            hint: "",
                            readOnly: true,
                            prefixIcon: Icons.calendar_month,
                          ),
                          PrimaryTextField(
                            controller: _noteController,
                            label: context.tr('note_optional'),
                            maxLines: 3,
                            hint: "Weekly vegetable and pantry restocking",
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  ValueListenableBuilder(
                    valueListenable: _amountController,
                    builder: (context, value, child) {
                      final isDisabled = value.text.trim().isEmpty;
                      return SizedBox(
                        width: double.infinity,
                        child: PrimaryButton(
                          label: isSubmitting
                              ? context.tr('saving')
                              : (widget.existingTransaction != null)
                              ? context.tr('update_transaction')
                              : context.tr('save_transaction'),
                          onPressed: (isDisabled || isSubmitting)
                              ? null
                              : _onSave,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
