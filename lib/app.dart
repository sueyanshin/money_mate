import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:money_mate/core/extensions/theme_extension.dart';
import 'package:money_mate/core/localization/app_localizations.dart';
import 'package:money_mate/core/theme/app_colors.dart';

class App extends StatefulWidget {
  const App({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final StreamSubscription<List<ConnectivityResult>> _connectivitySub;
  bool _isOffline = false;
  Timer? _offlineBounce;

  @override
  void initState() {
    super.initState();
    Connectivity().checkConnectivity().then(_updateStatus);
    _connectivitySub = Connectivity().onConnectivityChanged.listen(
      _updateStatus,
    );
  }

  void _updateStatus(List<ConnectivityResult> results) {
    final looksOffline =
        results.isEmpty || results.every((r) => r == ConnectivityResult.none);
    if (!looksOffline) {
      _offlineBounce?.cancel();
      if (mounted && _isOffline) {
        setState(() {
          _isOffline = false;
        });
      }
      debugPrint('Connectivity: $results');
      return;
    }

    _offlineBounce?.cancel();
    _offlineBounce = Timer(const Duration(milliseconds: 800), () async {
      final rechecked = await Connectivity().checkConnectivity();
      final confirmedOffline =
          rechecked.isEmpty ||
          rechecked.every((r) => r == ConnectivityResult.none);

      if (mounted && _isOffline != confirmedOffline) {
        setState(() {
          _isOffline = confirmedOffline;
        });
      }
    });
  }

  @override
  void dispose() {
    _offlineBounce?.cancel();
    _connectivitySub.cancel();
    super.dispose();
  }

  void _onTap(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Column(
        children: [
          if (_isOffline) const _OfflineBanner(),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: _isOffline,
              child: widget.navigationShell,
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/add-transaction'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        tooltip: context.tr('add_transaction'),
        elevation: 2,
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomAppBar(
        color: context.cardBg,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withValues(
          alpha: context.isDark ? 0.45 : 0.1,
        ),
        elevation: 8,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildTabItem(
              context: context,
              unselectedIcon: Icons.dashboard_outlined,
              selectedIcon: Icons.dashboard_rounded,
              label: context.tr('nav_home'),
              index: 0,
              onPressed: _onTap,
            ),
            _buildTabItem(
              context: context,
              unselectedIcon: Icons.receipt_long_outlined,
              selectedIcon: Icons.receipt_long_rounded,
              label: context.tr('nav_transactions'),
              index: 1,
              onPressed: _onTap,
            ),
            const SizedBox(width: 44), // Space for the center docked FAB
            _buildTabItem(
              context: context,
              unselectedIcon: Icons.bar_chart_outlined,
              selectedIcon: Icons.bar_chart_rounded,
              label: context.tr('nav_reports'),
              index: 2,
              onPressed: _onTap,
            ),
            _buildTabItem(
              context: context,
              unselectedIcon: Icons.person_outlined,
              selectedIcon: Icons.person_rounded,
              label: context.tr('nav_profile'),
              index: 3,
              onPressed: _onTap,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabItem({
    required BuildContext context,
    required IconData unselectedIcon,
    required IconData selectedIcon,
    required String label,
    required int index,
    required ValueChanged<int> onPressed,
  }) {
    final isSelected = widget.navigationShell.currentIndex == index;
    final selectedColor = context.isDark
        ? const Color(0xFF34D399)
        : AppColors.primary;
    final color = isSelected ? selectedColor : context.textSecondary;
    final icon = isSelected ? selectedIcon : unselectedIcon;

    return Expanded(
      child: InkResponse(
        radius: 30,
        onTap: () => onPressed(index),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                height: 1.25,
                color: color,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.orange.shade800,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      child: SafeArea(
        bottom: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off, color: Colors.white, size: 14),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                context.tr('offline_banner'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
