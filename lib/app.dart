import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:money_mate/core/theme/app_colors.dart';

class App extends StatefulWidget {
  const new({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final StreamSubscription<List<ConnectivityResult>> _connectivitySub;
  bool _isOffline = false;

  @override
  void initState() {
    super.initState();
    Connectivity().checkConnectivity().then(_updateStatus);
    _connectivitySub = Connectivity().onConnectivityChanged.listen(
      _updateStatus,
    );
  }

  void _updateStatus(List<ConnectivityResult> results) {
    final offline =
        results.isNotEmpty &&
        results.every((r) => r == ConnectivityResult.none);

    if (mounted && _isOffline != offline) {
      setState(() => _isOffline = offline);
    }
    debugPrint('Connectivity: $results');
  }

  @override
  void dispose() {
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
      body:
          // StreamBuilder<List<ConnectivityResult>>(
          //   stream: Connectivity().onConnectivityChanged,
          //   builder: (context, snapshot) {
          //     final results = snapshot.data ?? [];
          //     final isOffline = results.contains(ConnectivityResult.none);
          // return
          Column(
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
      //   },
      // ),
      floatingActionButtonLocation: .centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.push("/add-transaction");
        },
        shape: const CircleBorder(),
        tooltip: 'Add new',
        elevation: 0,
        child: Icon(Icons.add),
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        shape: CircularNotchedRectangle(),
        notchMargin: 8,
        child: Row(
          mainAxisSize: .min,
          mainAxisAlignment: .spaceBetween,
          children: [
            _buildTabItem(
              unselectedIcon: Icons.dashboard_outlined,
              selectedIcon: Icons.dashboard_rounded,
              label: 'Home',
              index: 0,
              onPressed: _onTap,
            ),
            _buildTabItem(
              unselectedIcon: Icons.receipt_long_outlined,
              selectedIcon: Icons.receipt_long_rounded,
              label: 'Transactions',
              index: 1,
              onPressed: _onTap,
            ),
            // const SizedBox(width: 40),
            _buildTabItem(
              unselectedIcon: Icons.bar_chart_outlined,
              selectedIcon: Icons.bar_chart_rounded,
              label: 'Reports',
              index: 2,
              onPressed: _onTap,
            ),
            _buildTabItem(
              unselectedIcon: Icons.person_outlined,
              selectedIcon: Icons.person_rounded,
              label: 'Profile',
              index: 3,
              onPressed: _onTap,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabItem({
    required IconData unselectedIcon,
    required IconData selectedIcon,
    required String label,
    required int index,
    required ValueChanged<int> onPressed,
  }) {
    final isSelected = widget.navigationShell.currentIndex == index;
    Color color = isSelected ? AppColors.primary : AppColors.textMuted;
    IconData icon = isSelected ? selectedIcon : unselectedIcon;
    return Expanded(
      child: SizedBox(
        child: InkResponse(
          radius: 30,
          onTap: () => onPressed(index),
          child: Column(
            mainAxisSize: .min,
            mainAxisAlignment: .center,
            children: [
              Icon(icon, size: 24, color: color),
              Text(
                label,
                style: TextStyle(color: color, fontWeight: .bold),
              ),
            ],
          ),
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
      child: const SafeArea(
        bottom: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off, color: Colors.white, size: 14),
            SizedBox(width: 8),
            Flexible(
              child: Text(
                'You are offline. Changes will sync automatically.',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
