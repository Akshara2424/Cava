import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';

class ShellScreen extends StatelessWidget {
  final Widget child;

  const ShellScreen({super.key, required this.child});

  static const _tabs = [
    (icon: Icons.home_rounded, label: 'Home', path: '/home'),
    (icon: Icons.chat_bubble_rounded, label: 'Chat', path: '/chat'),
    (icon: Icons.add, label: '', path: '/track'),
    (icon: Icons.explore_rounded, label: 'Explore', path: '/explore'),
    (icon: Icons.person_rounded, label: 'Profile', path: '/profile'),
  ];

  int _tabIndex(BuildContext context) {
    final loc = GoRouterState.of(context).matchedLocation;
    return switch (loc) {
      '/home' => 0,
      '/chat' => 1,
      '/track' => 2,
      '/explore' => 3,
      '/profile' => 4,
      _ => 0,
    };
  }

  @override
  Widget build(BuildContext context) {
    final current = _tabIndex(context);

    return Scaffold(
      backgroundColor: AppColors.black,
      body: child,
      bottomNavigationBar: Container(
        height: 76,
        decoration: BoxDecoration(
          color: AppColors.black2,
          border: Border(top: BorderSide(color: AppColors.hotPink.withOpacity(0.2))),
        ),
        child: Row(
          children: List.generate(_tabs.length, (i) {
            final tab = _tabs[i];
            final isActive = i == current;

            // Centre FAB
            if (i == 2) {
              return Expanded(
                child: GestureDetector(
                  onTap: () => context.go(tab.path),
                  child: Center(
                    child: Container(
                      width: 52, height: 52,
                      decoration: BoxDecoration(
                        gradient: AppColors.gradient,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: AppColors.hotPink.withOpacity(0.5), blurRadius: 16)],
                      ),
                      child: const Icon(Icons.add, color: Colors.white, size: 28),
                    ),
                  ),
                ),
              );
            }

            return Expanded(
              child: GestureDetector(
                onTap: () => context.go(tab.path),
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      tab.icon,
                      size: 24,
                      color: isActive ? AppColors.hotPink : AppColors.muted,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tab.label,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: isActive ? AppColors.hotPink : AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
