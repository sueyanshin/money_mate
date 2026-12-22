import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:money_mate/core/extensions/snackbar_extension.dart';
import 'package:money_mate/core/extensions/theme_extension.dart';
import 'package:money_mate/core/localization/app_localizations.dart';
import 'package:money_mate/core/localization/cubit/locale_cubit.dart';
import 'package:money_mate/features/category/cubit/category_cubit.dart';
import 'package:money_mate/models/category_model.dart';
import 'package:money_mate/widgets/primary_button.dart';
import 'package:money_mate/widgets/primary_text_field.dart';

class AddCategoryBottomSheet extends StatefulWidget {
  final TransactionType initialType;
  final CategoryModel? existingCategory;

  const AddCategoryBottomSheet({
    super.key,
    required this.initialType,
    this.existingCategory,
  });

  static Future<void> show(
    BuildContext context, {
    required TransactionType initialType,
    CategoryModel? existingCategory,
  }) {
    final categoryCubit = context.read<CategoryCubit>();
    final localeCubit = context.read<LocaleCubit>();

    return showModalBottomSheet(
      isDismissible: true,
      enableDrag: true,
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: .vertical(top: .circular(24)),
      ),
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: categoryCubit),
          BlocProvider.value(value: localeCubit),
        ],
        child: AddCategoryBottomSheet(
          initialType: existingCategory?.type ?? initialType,
          existingCategory: existingCategory,
        ),
      ),
    );
  }

  @override
  State<AddCategoryBottomSheet> createState() => _AddCategoryBottomSheetState();
}

class _AddCategoryBottomSheetState extends State<AddCategoryBottomSheet> {
  final _nameController = TextEditingController();
  late TransactionType _selectedType;
  late int _selectedColorValue;
  late IconData _selectedIcon;
  bool _isSaving = false;

  bool get _isEditing => widget.existingCategory != null;

  static const List<int> _presetColors = [
    0xFF10B981, // Emerald
    0xFF3B82F6, // Blue
    0xFFF97316, // Orange
    0xFFEC4899, // Pink
    0xFF8B5CF6, // Purple
    0xFFEF4444, // Red
    0xFFF59E0B, // Amber
    0xFF14B8A6, // Teal
    0xFF6366F1, // Indigo
    0xFF64748B, // Slate
  ];

  static const List<IconData> _presetIcons = [
    Icons.restaurant,
    Icons.local_cafe,
    Icons.directions_bus,
    Icons.local_gas_station,
    Icons.shopping_bag,
    Icons.shopping_cart,
    Icons.receipt,
    Icons.home,
    Icons.health_and_safety,
    Icons.fitness_center,
    Icons.movie,
    Icons.flight,
    Icons.school,
    Icons.pets,
    Icons.work,
    Icons.laptop,
    Icons.savings,
    Icons.card_giftcard,
    Icons.subscriptions,
    Icons.more_horiz,
  ];

  @override
  void initState() {
    super.initState();
    final existing = widget.existingCategory;
    if (existing != null) {
      _nameController.text = existing.name;
      _selectedType = existing.type;
      _selectedColorValue = existing.colorValue;
      _selectedIcon = _presetIcons.firstWhere(
        (icon) => icon.codePoint == existing.iconCodePoint,
        orElse: () => _presetIcons.first,
      );
    } else {
      _selectedType = widget.initialType;
      _selectedColorValue = _presetColors.first;
      _selectedIcon = _presetIcons.first;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> saveCategory() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    setState(() {
      _isSaving = true;
    });

    try {
      if (_isEditing) {
        final updated = widget.existingCategory!.copyWith(
          name: name,
          type: _selectedType,
          iconCodePoint: _selectedIcon.codePoint,
          colorValue: _selectedColorValue,
        );

        await context.read<CategoryCubit>().updateCategory(updated);
      } else {
        await context.read<CategoryCubit>().addCategory(
          title: name,
          type: _selectedType,
          iconCodePoint: _selectedIcon.codePoint,
          colorValue: _selectedColorValue,
        );
      }

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        context.showSnackBar(e.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final activeColor = Color(_selectedColorValue);

    return Padding(
      padding: .fromLTRB(20, 12, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .start,
          children: [
            // Drag Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: .only(bottom: 16),
                decoration: BoxDecoration(
                  color: context.textSecondary.withValues(alpha: 0.35),
                  borderRadius: .circular(10),
                ),
              ),
            ),

            // Title & Live Preview Badge
            Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                Text(
                  _isEditing
                      ? context.tr('edit_category')
                      : context.tr('new_category'),
                  style: const TextStyle(fontSize: 18, fontWeight: .bold),
                ),
                Container(
                  padding: const .all(10),
                  decoration: BoxDecoration(
                    color: activeColor.withValues(alpha: 0.15),
                    shape: .circle,
                  ),
                  child: Icon(_selectedIcon, color: activeColor, size: 24),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Type Toggle (Expense / Income)
            SegmentedButton<TransactionType>(
              segments: [
                ButtonSegment(
                  value: TransactionType.expense,
                  label: Text(context.tr('expense')),
                  icon: const Icon(Icons.arrow_circle_up),
                ),
                ButtonSegment(
                  value: TransactionType.income,
                  label: Text(context.tr('income')),
                  icon: const Icon(Icons.arrow_circle_down),
                ),
              ],
              selected: {_selectedType},
              onSelectionChanged: (newSelection) {
                setState(() {
                  _selectedType = newSelection.first;
                });
              },
            ),

            const SizedBox(height: 16),

            // Category Name Field
            PrimaryTextField(
              isEnable: !_isSaving,
              controller: _nameController,
              label: context.tr('category_name'),
              hint: "e.g. Coffee, Rent, Freelance",
              prefixIcon: _selectedIcon,
            ),

            const SizedBox(height: 20),

            // Color Picker
            Text(
              context.tr('select_color'),
              style: const TextStyle(fontSize: 14, fontWeight: .bold),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: .horizontal,
                itemCount: _presetColors.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final colorVal = _presetColors[index];
                  final isSelected = colorVal == _selectedColorValue;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedColorValue = colorVal;
                      });
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Color(colorVal),
                        borderRadius: .circular(12),
                        border: isSelected
                            ? Border.all(
                                color: context.isDark
                                    ? Colors.white54
                                    : Colors.black26,
                                width: 2.5,
                              )
                            : null,
                      ),
                      child: isSelected
                          ? const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 20,
                            )
                          : null,
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // Icon Picker
            Text(
              context.tr('select_icon'),
              style: const TextStyle(fontSize: 14, fontWeight: .bold),
            ),
            const SizedBox(height: 10),

            GridView.builder(
              padding: .zero,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _presetIcons.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
              ),
              itemBuilder: (context, index) {
                final icon = _presetIcons[index];
                final isSelected = icon.codePoint == _selectedIcon.codePoint;

                return InkWell(
                  borderRadius: .circular(14),
                  onTap: () {
                    setState(() {
                      _selectedIcon = icon;
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? activeColor.withValues(alpha: 0.15)
                          : context.subtleSurface,
                      borderRadius: .circular(14),
                      border: .all(
                        color: isSelected ? activeColor : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Icon(
                      icon,
                      color: isSelected ? activeColor : context.textPrimary,
                      size: 24,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            // Create / Update Button
            ValueListenableBuilder(
              valueListenable: _nameController,
              builder: (context, value, _) {
                final isDisabled = value.text.trim().isEmpty || _isSaving;

                return SizedBox(
                  width: double.infinity,
                  child: PrimaryButton(
                    label: _isSaving
                        ? context.tr('saving')
                        : (_isEditing
                              ? context.tr('update_category')
                              : context.tr('create_category')),
                    onPressed: isDisabled ? null : saveCategory,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
