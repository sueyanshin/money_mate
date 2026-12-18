import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:money_mate/core/extensions/theme_extension.dart';
import 'package:money_mate/core/localization/app_localizations.dart';
import 'package:money_mate/features/reports/cubit/report_state.dart';

class ExpenseDonutChart extends StatelessWidget {
  final List<CategoryReportItem> items;
  final double totalSpent;
  final int? selectedIndex;
  final ValueChanged<int> onSegmentTap;

  const ExpenseDonutChart({
    super.key,
    required this.items,
    required this.totalSpent,
    required this.selectedIndex,
    required this.onSegmentTap,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat('#,##0.##');
    final hasData = items.isNotEmpty && totalSpent > 0;
    final selectedItem =
        (selectedIndex != null && selectedIndex! < items.length)
        ? items[selectedIndex!]
        : null;

    return SizedBox(
      width: 250,
      height: 250,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              startDegreeOffset: -90,
              centerSpaceRadius: 68,
              sectionsSpace: hasData && items.length > 1 ? 3 : 0,
              pieTouchData: PieTouchData(
                enabled: hasData,
                touchCallback:
                    (FlTouchEvent event, PieTouchResponse? response) {
                      if (event is FlTapUpEvent &&
                          response != null &&
                          response.touchedSection != null) {
                        final index =
                            response.touchedSection!.touchedSectionIndex;
                        if (index >= 0 && index < items.length) {
                          onSegmentTap(index);
                        }
                      }
                    },
              ),
              sections: hasData
                  ? List.generate(items.length, (i) {
                      final item = items[i];
                      final isSelected = selectedIndex == i;
                      final hasSelection = selectedIndex != null;
                      final showInlineTitle = item.percentage >= 10;

                      return PieChartSectionData(
                        value: item.totalAmount,
                        color: (hasSelection && !isSelected)
                            ? item.color.withValues(alpha: 0.35)
                            : item.color,
                        radius: isSelected ? 38 : 32,
                        showTitle: showInlineTitle,
                        title: '${item.percentage.toStringAsFixed(0)}%',
                        titleStyle: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        // Floating pill label shown on the selected slice
                        badgeWidget: isSelected
                            ? _SelectedSliceBadge(item: item)
                            : null,
                        badgePositionPercentageOffset: 1.28,
                      );
                    })
                  : [
                      PieChartSectionData(
                        value: 1,
                        color: context.subtleSurface,
                        radius: 32,
                        showTitle: false,
                      ),
                    ],
            ),
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
          ),

          // Center Summary Text
          IgnorePointer(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    selectedItem != null
                        ? context
                              .trCategory(
                                selectedItem.categoryId,
                                selectedItem.categoryName,
                              )
                              .toUpperCase()
                        : context.tr('total_spent'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      height: 1.3,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.6,
                      color: context.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      currencyFormat.format(
                        selectedItem != null
                            ? selectedItem.totalAmount
                            : totalSpent,
                      ),
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: context.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    selectedItem != null
                        ? '${selectedItem.percentage.toStringAsFixed(0)}%'
                        : 'ks',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: selectedItem != null
                          ? selectedItem.color
                          : context.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectedSliceBadge extends StatelessWidget {
  final CategoryReportItem item;

  const _SelectedSliceBadge({required this.item});

  @override
  Widget build(BuildContext context) {
    final label = context.trCategory(item.categoryId, item.categoryName);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDark ? 0.35 : 0.12),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: item.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            '$label (${item.percentage.toStringAsFixed(0)}%)',
            style: TextStyle(
              fontSize: 11,
              height: 1.3,
              fontWeight: FontWeight.bold,
              color: context.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
