import 'package:flutter/material.dart';

import 'state/parksense_controller.dart';
import 'theme/parksense_theme.dart';
import 'ui/dashboard_screen.dart';
import 'ui/device_details_screen.dart';
import 'ui/settings_screen.dart';
import 'widgets/responsive_navigation.dart';

void main() {
  runApp(const ParkSenseApp());
}

class ParkSenseApp extends StatefulWidget {
  const ParkSenseApp({super.key, this.controller});

  final ParkSenseController? controller;

  @override
  State<ParkSenseApp> createState() => _ParkSenseAppState();
}

class _ParkSenseAppState extends State<ParkSenseApp> {
  late final ParkSenseController _controller;
  late final bool _ownsController;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? ParkSenseController();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _navigateToSettings() {
    setState(() {
      _selectedIndex = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ParkSense',
      debugShowCheckedModeBanner: false,
      theme: ParkSenseTheme.darkTheme,
      home: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          return ResponsiveNavigation(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            body: IndexedStack(
              index: _selectedIndex,
              children: [
                DashboardScreen(
                  controller: _controller,
                  onNavigateToConnect: _navigateToSettings,
                ),
                DeviceDetailsScreen(
                  controller: _controller,
                  onNavigateToConnect: _navigateToSettings,
                ),
                SettingsScreen(controller: _controller),
              ],
            ),
          );
        },
      ),
    );
  }
}
