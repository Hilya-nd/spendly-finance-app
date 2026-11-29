import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../dashboard/dashboard_screen.dart';
import '../transactions/transaction_list_screen.dart';
import '../pockets/allocation_screen.dart';
import '../reports/financial_report_screen.dart';
import '../settings/profile_settings_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;
  const MainNavigationScreen({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(onNavigateTab: _switchTab),
      const TransactionListScreen(),
      const AllocationScreen(),
      const FinancialReportScreen(),
      const ProfileSettingsScreen(),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _switchTab,
          backgroundColor: Colors.white,
          indicatorColor: AppColors.primaryNavy,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          height: 68,
          destinations: [
            _navItem(Icons.home_outlined, Icons.home_rounded, 'Beranda', 0),
            _navItem(
              Icons.receipt_long_outlined,
              Icons.receipt_long_rounded,
              'Transaksi',
              1,
            ),
            _navItem(
              Icons.account_balance_wallet_outlined,
              Icons.account_balance_wallet_rounded,
              'Alokasi',
              2,
            ),
            _navItem(
              Icons.bar_chart_outlined,
              Icons.bar_chart_rounded,
              'Laporan',
              3,
            ),
            _navItem(
              Icons.person_outline_rounded,
              Icons.person_rounded,
              'Profil',
              4,
            ),
          ],
        ),
      ),
    );
  }

  NavigationDestination _navItem(
    IconData icon,
    IconData selectedIcon,
    String label,
    int idx,
  ) {
    final active = _currentIndex == idx;
    return NavigationDestination(
      icon: Icon(icon, color: AppColors.textSecondary, size: 21),
      selectedIcon: Icon(selectedIcon, color: Colors.white, size: 21),
      label: label,
      tooltip: active ? label : '',
    );
  }
}
