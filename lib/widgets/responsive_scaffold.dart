import 'package:flutter/material.dart';
import '../utils/responsive.dart';

class ResponsiveScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final int? selectedIndex;
  final Function(int)? onNavTap;

  const ResponsiveScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
    this.selectedIndex,
    this.onNavTap,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: Responsive.isDesktop(context)
          ? null
          : AppBar(
              title: Text(
                title,
                style: TextStyle(
                  fontSize: Responsive.fontSize(context,
                      mobile: 18, tablet: 20, desktop: 22),
                ),
              ),
              actions: actions,
              centerTitle: false,
            ),
      body: Row(
        children: [
          if (Responsive.isDesktop(context) || Responsive.isTablet(context))
            NavigationRail(
              selectedIndex: selectedIndex ?? 0,
              onDestinationSelected: onNavTap,
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.home),
                  label: Text('Home'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.favorite),
                  label: Text('Favorites'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.person),
                  label: Text('Profile'),
                ),
              ],
            ),
          Expanded(
            child: body,
          ),
        ],
      ),
      floatingActionButton: floatingActionButton,
    );
  }
}
