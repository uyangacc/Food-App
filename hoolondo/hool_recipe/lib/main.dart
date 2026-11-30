import 'package:flutter/material.dart';
import 'recipes_page.dart';
import 'horgogch.dart';
import 'profile.dart';
import 'zagvar.dart';
import 'jor_nemeh.dart';
import 'package:native_liquid_glass_navbar/native_liquid_glass_navbar.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_prompt.dart';

void main() {
  runApp(const HoolApp());
}

class HoolApp extends StatelessWidget {
  const HoolApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Амттай',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
        ),
        scaffoldBackgroundColor: AppColors.bg,
      ),
      home: const Shell(),
    );
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _currentIndex = 0;

  Future<bool> _isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access')?.isNotEmpty ?? false;
  }

  Future<void> _openCreateModal() async {
    if (!await _isLoggedIn()) {
      if (!mounted) return;
      await showLoginRequiredDialog(context);
      return;
    }

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RecipeFormPage()),
    );
  }

  Future<void> _onNavigationTap(int index) async {
    if (index == 2 || index == 3) {
      if (!await _isLoggedIn()) {
        if (!mounted) return;
        await showLoginRequiredDialog(context);
        return;
      }
    }

    if (!mounted) return;
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          // Үндсэн хуудас солигдох хэсэг (Доороо navigation bar-д дарагдахгүй зайтай)
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                final offset = Tween<Offset>(
                  begin: const Offset(0.035, 0),
                  end: Offset.zero,
                ).animate(animation);
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: offset,
                    child: child,
                  ),
                );
              },
              child: IndexedStack(
                key: ValueKey(_currentIndex),
                index: _currentIndex,
                children: const [
                  RecipesPage(),
                  FridgePage(),
                  FavoritesPage(),
                  ProfilePage(),
                ],
              ),
            ),
          ),

          // Доод талын Liquid Glass Navbar-ийг дээд давхаргад (Stack) байрлуулах
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: NativeLiquidGlassNavBar(
              currentIndex: _currentIndex,
              tintColor: AppColors.primary,
              unselectedColor: Colors.grey,
              iconSize: 24.0,
              fontSize: 11.0,
              onTap: _onNavigationTap,
              actionButton: NativeLiquidGlassActionButton.icon(
                icon: Icons.add_rounded,
                onTap: _openCreateModal,
              ),
              tabs: const [
                NativeLiquidGlassNavBarItem.icon(
                  label: 'Жорууд',
                  icon: Icons.restaurant_menu_rounded,
                ),
                NativeLiquidGlassNavBarItem.icon(
                  label: 'Хөргөгч',
                  icon: Icons.kitchen_rounded,
                ),
                NativeLiquidGlassNavBarItem.icon(
                  label: 'Дуртай',
                  icon: Icons.favorite_rounded,
                ),
                NativeLiquidGlassNavBarItem.icon(
                  label: 'Профайл',
                  icon: Icons.person_rounded,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget buildLoading() {
  return Center(
    child: Lottie.asset(
      'assets/animations/loading.json',
      width: 150,
      height: 150,
      fit: BoxFit.fill,
    ),
  );
}
