import 'package:flutter/material.dart';
import '../state/cart_store.dart';
import 'cart_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.cartStore, required this.accessToken, required this.onSignOut});
  final CartStore cartStore;
  final String accessToken;
  final VoidCallback onSignOut;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(cartStore: widget.cartStore, onSearch: () => setState(() => index = 1)),
      SearchScreen(cartStore: widget.cartStore),
      CartScreen(cartStore: widget.cartStore, accessToken: widget.accessToken),
      ProfileScreen(cartStore: widget.cartStore, accessToken: widget.accessToken, onSignOut: widget.onSignOut),
    ];
    return AnimatedBuilder(
      animation: widget.cartStore,
      builder: (context, _) => Scaffold(
        body: SafeArea(child: IndexedStack(index: index, children: pages)),
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (value) => setState(() => index = value),
          destinations: [
            const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
            const NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
            NavigationDestination(
              icon: Badge(isLabelVisible: widget.cartStore.itemCount > 0, label: Text('${widget.cartStore.itemCount}'), child: const Icon(Icons.shopping_bag_outlined)),
              label: 'Cart',
            ),
            const NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
