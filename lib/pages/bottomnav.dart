import 'package:flutter/material.dart';
import 'package:movieapp/pages/home.dart';
import 'package:movieapp/pages/booking.dart';
import 'package:movieapp/pages/profile.dart';

class Bottomnav extends StatefulWidget {
  const Bottomnav({super.key});

  @override
  State<Bottomnav> createState() => _BottomnavState();
}

class _BottomnavState extends State<Bottomnav> {
  final List<Widget> pages = [
    Home(),
    Booking(),
    Profile(),
  ];

  int currentTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Color(0xffedb41d);
    final Color backgroundColor = Colors.black;

    return Scaffold(
      body: IndexedStack(
        index: currentTabIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentTabIndex,
        onDestinationSelected: (int index) {
          setState(() {
            currentTabIndex = index;
          });
        },
        height: 70, // Standard height
        backgroundColor: backgroundColor,
        indicatorColor: primaryColor.withOpacity(0.2), // Color of the selected item's background
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.home_outlined, color: Colors.white70),
            selectedIcon: Icon(Icons.home, color: primaryColor, size: 28),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.confirmation_num_outlined, color: Colors.white70),
            selectedIcon: Icon(Icons.confirmation_num, color: primaryColor, size: 28),
            label: 'Bookings',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline, color: Colors.white70),
            selectedIcon: Icon(Icons.person, color: primaryColor, size: 28),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}