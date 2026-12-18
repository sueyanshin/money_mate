import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:money_mate/core/constants/default_categories.dart';
import 'package:money_mate/core/extensions/snackbar_extension.dart';
import 'package:money_mate/core/extensions/theme_extension.dart';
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
  const new({super.key, this.transaction});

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
  const new({required this.existingTransaction});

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
      final initialCatName = DefaultCategories.expense.first.name;
      _titleController.text = initialCatName;
      _lastAutoTitle = initialCatName;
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
    // auto-fill
    if (currentText.isEmpty || currentText == _lastAutoTitle) {
      _titleController.text = category.name;
      _lastAutoTitle = category.name;
    }
  }

  Future<void> _selectDate(DateTime currentDate) async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: currentDate.isAfter(now) ? now : currentDate,
      firstDate: DateTime(2020),
      lastDate: now,
      helpText: "Select Date",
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
    final rawAount = _amountController.text.replaceAll(",", "").trim();
    final amount = double.tryParse(rawAount) ?? 0.0;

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
        // sync auto-filled title when expense/income switch
        final currentText = _titleController.text.trim();
        if (currentText.isEmpty || currentText == _lastAutoTitle) {
          _titleController.text = state.selectedCategory.name;
          _lastAutoTitle = state.selectedCategory.name;
        }

        if (state.status == AddTransactionStatus.failure &&
            state.errorMessage != null) {
          context.showSnackBar(
            state.errorMessage,
            backgroundColor: AppColors.expense,
          );
        } else if (state.status == AddTransactionStatus.success) {
          context.showSnackBar("Transaction Saved");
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
                  ? 'Edit Transaction'
                  : 'Add Transaction',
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
                            label: 'Expense',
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
                            label: 'Income',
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
                        "Select Category",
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
                          "Add New",
                          style: TextStyle(fontWeight: .bold, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Horizontal Category List (Default + Custom from CategoryCubit)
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
                        physics: NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              mainAxisExtent: 110,
                            ),
                        itemCount: categories.length,

                        itemBuilder: ((context, index) {
                          final category = categories[index];

                          final isSelected =
                              category.id == txState.selectedCategory.id;

                          return CategoryCard(
                            category: category,
                            isSelected: isSelected,
                            onTap: () => _onCategoryTapped(category),
                          );
                        }),
                      );
                    },
                  ),

                  const SizedBox(height: 20),
                  // Details Info Textfields:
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
                                label: "Title",
                                hint: "City Mart Groceries",
                                prefixIcon: Icons.shopping_bag_outlined,
                                suffixIcon: value.text.isNotEmpty
                                    ? IconButton(
                                        onPressed: () {
                                          _titleController.clear();
                                        },
                                        icon: Icon(Icons.close, size: 18),
                                        tooltip: 'Clear title',
                                      )
                                    : null,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return "Please enter transaction title";
                                  }
                                  return null;
                                },
                              );
                            },
                          ),
                          PrimaryTextField(
                            onTap: () => _selectDate(txState.dateTime),
                            controller: _dateController,
                            label: "Date",
                            hint: "",
                            readOnly: true,
                            prefixIcon: Icons.calendar_month,
                          ),

                          PrimaryTextField(
                            controller: _noteController,
                            label: "Note  (Optional)",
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
                              ? "Saving..."
                              : (widget.existingTransaction != null)
                              ? 'Update Transaction'
                              : 'Save Transaction',
                          onPressed: isDisabled
                              ? null
                              : isSubmitting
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
