import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class NavAppBar extends StatelessWidget {
  final int currentIndex;
  final PageController pageController;

  const NavAppBar({
    super.key,
    required this.currentIndex,
    required this.pageController,
  });

  @override
  Widget build(BuildContext context) {
    NavigationDestination portfolio = const NavigationDestination(
      icon: Icon(
        Icons.pie_chart_outline_outlined,
        color: Color.fromRGBO(68, 68, 68, 1),
        size: 36,
      ),
      selectedIcon: Icon(
        Icons.pie_chart_outline_outlined,
        color: Colors.white,
        size: 36,
      ),
      label: "Portfolio",
    );

    NavigationDestination market = NavigationDestination(
      icon: SvgPicture.asset(
        'assets/nav_bar_icons/graphics_icon.svg',
        // ignore: deprecated_member_use
        color: const Color.fromRGBO(68, 68, 68, 1),
        height: 36,
        width: 36,
      ),
      selectedIcon: SvgPicture.asset(
        'assets/nav_bar_icons/graphics_icon.svg',
        // ignore: deprecated_member_use
        color: Colors.white,
        height: 36,
        width: 36,
      ),
      label: "Market",
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 50),
      child: NavigationBar(
          height: 70,
          animationDuration: const Duration(seconds: 2),
          backgroundColor: Colors.transparent,
          indicatorColor: Colors.green,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
          selectedIndex: currentIndex,
          onDestinationSelected: (index) {
            int pageDifference = (currentIndex - index).abs();
            switch (pageDifference) {
              case 1:
                pageController.animateToPage(
                  index,
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeInOut,
                );
                break;
              case 2:
                pageController.animateToPage(
                  index,
                  duration: const Duration(milliseconds: 450),
                  curve: Curves.easeInOut,
                );
                break;
            }
          },
          destinations: [portfolio, market]),
    );
  }
}
