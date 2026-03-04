import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../widgets/bottom_nav_bar.dart';
import '../../providers/navigation_provider.dart';
import '../chat/chat_screen.dart';
import '../library/library_screen.dart';
import '../profile/profile_screen.dart';
import '../therapy/therapy_screen.dart';
import 'home_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final navigation = context.watch<NavigationProvider>();
    final navBar = BottomNavBar(
      currentIndex: navigation.index,
      onChanged: navigation.setIndex,
    );

    final List<Widget> screens = [
      HomeScreen(bottomNav: navBar),
      ChatScreen(bottomNav: navBar),
      TherapyScreen(bottomNav: navBar),
      LibraryScreen(bottomNav: navBar),
      ProfileScreen(bottomNav: navBar),
    ];

    return IndexedStack(
      index: navigation.index,
      children: screens,
    );
  }
}
