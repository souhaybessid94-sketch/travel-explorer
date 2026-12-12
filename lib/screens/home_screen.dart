import 'package:flutter/material.dart';

import 'compare_screen.dart';
import 'explore_screen.dart';
import 'my_trips_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0; // which tab: local UI state only

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [ExploreScreen(), MyTripsScreen(), CompareScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.explore), label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.luggage), label: 'My Trips'),
          NavigationDestination(
              icon: Icon(Icons.compare_arrows), label: 'Compare'),
        ],
      ),
    );
  }
}
