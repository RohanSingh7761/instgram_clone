import 'package:flutter/material.dart';
import 'package:instagram/pages/explore_page.dart';
import 'package:instagram/pages/home_page.dart';
import 'package:instagram/pages/message_page.dart';
import 'package:instagram/pages/profile_page.dart';
import 'package:instagram/pages/reels_page.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  static const List<Widget> _screens = [
    HomePage(),
    ExplorePage(),
    ReelsPage(),
    MessagePage(),
    ProfilePage(),
  ];

  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = isDark ? Colors.white : Colors.black;
    final inactiveColor = isDark ? Colors.grey.shade600 : Colors.grey.shade400;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: isDark
                  ? const Color(0xFF262626)
                  : const Color(0xFFDBDBDB),
              width: 0.5,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onTabTapped,
          items: [
            _navItem(
              outlineIcon: Icons.home_outlined,
              filledIcon: Icons.home,
              index: 0,
              iconColor: iconColor,
              inactiveColor: inactiveColor,
            ),
            _navItem(
              outlineIcon: Icons.search,
              filledIcon: Icons.search,
              index: 1,
              iconColor: iconColor,
              inactiveColor: inactiveColor,
            ),
            _navItem(
              outlineIcon: Icons.add_box_outlined,
              filledIcon: Icons.add_box,
              index: 2,
              iconColor: iconColor,
              inactiveColor: inactiveColor,
            ),
            _navItem(
              outlineIcon: Icons.movie_outlined,
              filledIcon: Icons.movie,
              index: 3,
              iconColor: iconColor,
              inactiveColor: inactiveColor,
            ),
            // Profile tab uses avatar
            BottomNavigationBarItem(
              icon: _ProfileAvatar(
                isActive: _currentIndex == 4,
                iconColor: iconColor,
              ),
              label: '',
            ),
          ],
        ),
      ),
    );
  }

  BottomNavigationBarItem _navItem({
    required IconData outlineIcon,
    required IconData filledIcon,
    required int index,
    required Color iconColor,
    required Color inactiveColor,
  }) {
    final isActive = _currentIndex == index;
    return BottomNavigationBarItem(
      icon: Icon(
        isActive ? filledIcon : outlineIcon,
        size: 28,
        color: isActive ? iconColor : inactiveColor,
      ),
      label: '',
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.isActive, required this.iconColor});
  final bool isActive;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: isActive
            ? Border.all(color: iconColor, width: 2)
            : null,
      ),
      child: ClipOval(
        child: Icon(
          Icons.person,
          size: 22,
          color: iconColor,
        ),
      ),
    );
  }
}
