import 'package:flutter/material.dart';
import '../theme.dart';
import 'home_page.dart';
import 'my_ticket_page.dart';

class VisitorShell extends StatefulWidget {
  const VisitorShell({super.key});
  @override
  State<VisitorShell> createState() => _VisitorShellState();
}

class _VisitorShellState extends State<VisitorShell> {
  int _index = 0;

  final _pages = const [
    VisitorHomePage(),
    VisitorHomePage(),
    MyTicketsPage(),
    _WishlistPlaceholder(),
    _ProfilePlaceholder(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined),   selectedIcon: Icon(Icons.home),          label: 'Home'),
          NavigationDestination(icon: Icon(Icons.search_outlined), selectedIcon: Icon(Icons.search),        label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.confirmation_number_outlined), selectedIcon: Icon(Icons.confirmation_number), label: 'Tickets'),
          NavigationDestination(icon: Icon(Icons.favorite_outline),selectedIcon: Icon(Icons.favorite),      label: 'Wishlist'),
          NavigationDestination(icon: Icon(Icons.person_outline),  selectedIcon: Icon(Icons.person),        label: 'Profile'),
        ],
      ),
    );
  }
}

class _WishlistPlaceholder extends StatelessWidget {
  const _WishlistPlaceholder();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Wishlist')),
    body: Center(child: Text('Wishlist kosong', style: AppTextStyles.body.copyWith(color: AppColors.textMuted))),
  );
}

class _ProfilePlaceholder extends StatelessWidget {
  const _ProfilePlaceholder();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Profile')),
    body: Center(child: Text('Profile', style: AppTextStyles.body)),
  );
}