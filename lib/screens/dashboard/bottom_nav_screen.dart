import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:project_tracker/screens/dashboard/dashboard_screen.dart';

import '../../utils/app_colors.dart';
import '../ project/project_list_screen.dart';
import '../customer/customer_list_screen.dart';
import '../profile/profile_screen.dart';

class BottomNavScreen extends StatefulWidget {
  const BottomNavScreen({super.key});

  @override
  State<BottomNavScreen> createState() =>
      _BottomNavScreenState();
}

class _BottomNavScreenState
    extends State<BottomNavScreen> {
  int selectedIndex = 0;
  final screens = [
    const DashboardScreen(),
    const CustomerListScreen(),
    const ProjectListScreen(),
    const ProfileScreen(),
  ];
  @override
  Widget build(BuildContext context) {
    Color bgColor = AppColors.card(context);
    Color activeColor =
    AppColors.secondary(context);
    Color inactiveColor =
    AppColors.subText(context);
    return Scaffold(
      body: screens[selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: bgColor,
        selectedItemColor: activeColor,
        unselectedItemColor: inactiveColor,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: "Dashboard",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: "Customers",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.apartment),
            label: "Projects",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.apartment),
            label: "Quotations",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}