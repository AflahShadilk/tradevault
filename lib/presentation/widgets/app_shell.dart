import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_display/responsive_display.dart';
import '../../../core/constants/index.dart';

class AppShell extends StatelessWidget {
  final Widget child;
  final int selectedIndex;

  const AppShell({
    super.key,
    required this.child,
    required this.selectedIndex,
  });

  void _onItemTapped(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/dashboard');
        break;
      case 1:
        context.go('/trades');
        break;
      case 2:
        context.go('/calendar');
        break;
      case 3:
        context.go('/reports');
        break;
      case 4:
        context.go('/settings');
        break;
    }
  }

  @override
    Widget build(BuildContext context) {
      return ResponsiveValue<Widget>(
        context,
        small: Scaffold(
          body: child,
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: selectedIndex,
            backgroundColor: AppColors.backgroundSurface,
            selectedItemColor: AppColors.accentBlue,
            unselectedItemColor: AppColors.textSecondary,
            type: BottomNavigationBarType.fixed,
            onTap: (index) => _onItemTapped(context, index),
            items: const [
              BottomNavigationBarItem(
                  icon: Icon(Icons.dashboard_outlined), label: 'Dash'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.history_outlined), label: 'Trades'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.calendar_month_outlined), label: 'Calendar'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.assessment_outlined), label: 'Reports'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.settings_outlined), label: 'Settings'),
            ],
          ),
        ),
        medium: _desktopLayout(context),
        large: _desktopLayout(context),
      ).value;
    }

  Widget _desktopLayout(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: selectedIndex,
            onDestinationSelected: (index) => _onItemTapped(context, index),
            backgroundColor: AppColors.backgroundSurface,
            selectedIconTheme: const IconThemeData(color: AppColors.accentBlue),
            unselectedIconTheme:
                const IconThemeData(color: AppColors.textSecondary),
            labelType: NavigationRailLabelType.all,
            destinations: const [
              NavigationRailDestination(
                  icon: Icon(Icons.dashboard_outlined), label: Text('Dashboard')),
              NavigationRailDestination(
                  icon: Icon(Icons.history_outlined), label: Text('Trades')),
              NavigationRailDestination(
                  icon: Icon(Icons.calendar_month_outlined),
                  label: Text('Calendar')),
              NavigationRailDestination(
                  icon: Icon(Icons.assessment_outlined), label: Text('Reports')),
              NavigationRailDestination(
                  icon: Icon(Icons.settings_outlined), label: Text('Settings')),
            ],
          ),
          const VerticalDivider(thickness: 1, width: 1, color: AppColors.borderSubtle),
          Expanded(child: child),
        ],
      ),
    );
  }
}
