import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../theme.dart';
import '../constans.dart';
import 'organize_home.dart';
import 'my_event_page.dart';
import 'create_event_page.dart';

class OrganizerShell extends StatefulWidget {
  const OrganizerShell({super.key});
  @override
  State<OrganizerShell> createState() => _OrganizerShellState();
}

class _OrganizerShellState extends State<OrganizerShell> {
  int _index = 0;

  final _pages = const [
    OrganizerHomePage(),
    MyEventsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      floatingActionButton: _index == 1
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const CreateEventPage())),
              icon: const Icon(Icons.add),
              label: Text('+ New', style: AppTextStyles.button),
              backgroundColor: AppColors.primaryMain,
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event),
            label: 'My Events',
          ),
        ],
        indicatorColor: AppColors.primaryTint,
      ),
    );
  }
}