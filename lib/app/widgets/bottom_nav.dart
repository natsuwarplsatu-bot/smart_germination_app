import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../routes/app_pages.dart';

class BottomNav extends StatelessWidget {
  const BottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    String current = Get.currentRoute;

    // index aktif
    int activeIndex = 0;
    if (current == AppRoutes.akuator) activeIndex = 1;
    if (current == AppRoutes.report) activeIndex = 2;

    // posisi x indikator
    double indicatorX = 0;
    if (activeIndex == 0) indicatorX = 0;          // kiri
    if (activeIndex == 1) indicatorX = 1;          // tengah
    if (activeIndex == 2) indicatorX = 2;          // kanan

    return Container(
      margin: const EdgeInsets.all(12),
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xFF48A4FF),
        borderRadius: BorderRadius.circular(30),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          double itemWidth = constraints.maxWidth / 3;
          double indicatorSize = 46;

          return Stack(
            children: [
              // INDICATOR PUTIH
              AnimatedPositioned(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutQuad,
                left: (itemWidth * indicatorX) + (itemWidth / 2) - (indicatorSize / 2),
                top: 5,
                child: Container(
                  width: indicatorSize,
                  height: indicatorSize,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ),

              // ICONS
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _navItem(
                    route: AppRoutes.dashboard,
                    icon: Icons.home,
                    isActive: activeIndex == 0,
                  ),
                  _navItem(
                    route: AppRoutes.akuator,
                    icon: Icons.tune,
                    isActive: activeIndex == 1,
                  ),
                  _navItem(
                    route: AppRoutes.report,
                    icon: Icons.bar_chart,
                    isActive: activeIndex == 2,
                  ),
                ],
              )
            ],
          );
        },
      ),
    );
  }

  Widget _navItem({
    required String route,
    required IconData icon,
    required bool isActive,
  }) {
    return GestureDetector(
      onTap: () => Get.toNamed(route),
      child: SizedBox(
        width: 60,
        height: 56,
        child: Center(
          child: Icon(
            icon,
            size: 26,
            color: isActive ? const Color(0xFF48A4FF) : Colors.white,
          ),
        ),
      ),
    );
  }
}
