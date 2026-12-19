import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'orders_screen.dart';
import 'menu_screen.dart';
import 'settings_screen.dart';
class MerchantShell extends StatefulWidget {
  const MerchantShell({super.key});
  @override State<MerchantShell> createState()=>_MerchantShellState();
}
class _MerchantShellState extends State<MerchantShell> {
  int index=0;
  static const pages=[DashboardScreen(),OrdersScreen(),MenuScreen(),SettingsScreen()];
  @override Widget build(BuildContext context)=>Scaffold(
    body:SafeArea(child:IndexedStack(index:index,children:pages)),
    bottomNavigationBar:NavigationBar(selectedIndex:index,onDestinationSelected:(v)=>setState(()=>index=v),destinations:const [
      NavigationDestination(icon:Icon(Icons.space_dashboard_outlined),label:'Home'),
      NavigationDestination(icon:Icon(Icons.receipt_long_outlined),label:'Orders'),
      NavigationDestination(icon:Icon(Icons.restaurant_menu_outlined),label:'Menu'),
      NavigationDestination(icon:Icon(Icons.settings_outlined),label:'Settings'),
    ]),
  );
}
