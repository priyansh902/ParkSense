import 'package:flutter/material.dart';

import '../theme/parksense_colors.dart';
import '../theme/parksense_spacing.dart';

class ResponsiveNavigation extends StatelessWidget {
  const ResponsiveNavigation({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget body;

  static const List<NavigationDestination> _destinations = [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home_rounded),
      label: 'Dashboard',
    ),
    NavigationDestination(
      icon: Icon(Icons.bluetooth_outlined),
      selectedIcon: Icon(Icons.bluetooth_rounded),
      label: 'Devices',
    ),
    NavigationDestination(
      icon: Icon(Icons.settings_outlined),
      selectedIcon: Icon(Icons.settings_rounded),
      label: 'Settings',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop =
            constraints.maxWidth >= ParkSenseSpacing.desktopBreakpoint;

        if (isDesktop) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: selectedIndex,
                  onDestinationSelected: onDestinationSelected,
                  backgroundColor: ParkSenseColors.surface,
                  indicatorColor: ParkSenseColors.primary.withAlpha(36),
                  selectedIconTheme:
                      const IconThemeData(color: ParkSenseColors.primary),
                  selectedLabelTextStyle: const TextStyle(
                    color: ParkSenseColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                  unselectedIconTheme:
                      const IconThemeData(color: ParkSenseColors.secondaryText),
                  unselectedLabelTextStyle: const TextStyle(
                    color: ParkSenseColors.secondaryText,
                  ),
                  labelType: NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home_rounded),
                      label: Text('Dashboard'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.bluetooth_outlined),
                      selectedIcon: Icon(Icons.bluetooth_rounded),
                      label: Text('Devices'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.settings_outlined),
                      selectedIcon: Icon(Icons.settings_rounded),
                      label: Text('Settings'),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1, color: ParkSenseColors.border),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: ParkSenseSpacing.maxDesktopWidth,
                      ),
                      child: body,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          body: SafeArea(child: body),
          bottomNavigationBar: NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            backgroundColor: ParkSenseColors.surface,
            indicatorColor: ParkSenseColors.primary.withAlpha(36),
            destinations: _destinations,
          ),
        );
      },
    );
  }
}
