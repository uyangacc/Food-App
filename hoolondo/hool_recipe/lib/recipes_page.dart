import 'package:flutter/material.dart';
import 'ogogdol.dart';
import 'jor_detail_page.dart';
import 'jor_nemeh.dart';
import 'zagvar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_prompt.dart';

class RecipesPage extends StatefulWidget {
  const RecipesPage({super.key});
  @override
  State<RecipesPage> createState() => _RecipesPageState();
}

class _RecipesPageState extends State<RecipesPage> {
  String selectedCategory = 'Бүгд';
  String query = '';

  Future<void> _openCreatePage() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getString('access')?.isNotEmpty ?? false;

    if (!mounted) return;
    if (!isLoggedIn) {
      await showLoginRequiredDialog(context);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RecipeFormPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: MockStore.version,
      builder: (_, __, ___) {
        final items = MockStore.recipes.where((r) {
          final matchCat =
              selectedCategory == 'Бүгд' || r.category == selectedCategory;
          final matchQ = query.isEmpty ||
              r.name.toLowerCase().contains(query.toLowerCase());
          return matchCat && matchQ;
        }).toList();

        return Scaffold(
          backgroundColor: AppColors.bg,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openCreatePage,
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
            icon: const Icon(Icons.add),
            label: const Text('Жор нэмэх',
                style: TextStyle(fontWeight: FontWeight.w800)),
          ),
          body: Column(
            children: [
              // Дээд толгой хэсэг
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
                decoration: const BoxDecoration(
                  gradient: yellowGradient,
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(32)),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      const Text('Сайн байна уу!',
                          style: TextStyle(
                              fontSize: 14, color: Color(0xFF5B4410))),
                      const SizedBox(height: 2),
                      const Text('Өнөөдөр юу хийж идэх вэ?',
                          style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w800,
                              color: AppColors.onPrimary)),
                      const SizedBox(height: 14),
                      TextField(
                        onChanged: (v) => setState(() => query = v),
                        decoration: InputDecoration(
                          hintText: 'Жорын нэрээр хайх...',
                          prefixIcon: const Icon(Icons.search,
                              color: AppColors.primaryDark),
                          filled: true,
                          fillColor: AppColors.white,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              // Өнөөдрийн онцлох хоолын banner
              if (MockStore.recipes.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Builder(
                    builder: (context) {
                      final featured = MockStore.recipes.first;
                      return InkWell(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RecipeDetailPage(recipe: featured),
                          ),
                        ),
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          height: 150,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFFFFD84D),
                                Color(0xFFF7B500),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: cardShadow,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.white,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: const Text(
                                        'Өнөөдрийн онцлох',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.primaryDark,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      featured.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 21,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      '${featured.minutes} мин  •  ${featured.kcal} ккал',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.onPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: SizedBox(
                                  width: 118,
                                  height: 122,
                                  child: RecipeThumb(
                                    recipe: featured,
                                    width: 118,
                                    height: 122,
                                    emojiSize: 48,
                                    radius: BorderRadius.circular(18),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              if (MockStore.recipes.isNotEmpty) const SizedBox(height: 14),
              // Ангиллын сонголт
              SizedBox(
                height: 40,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final c in ['Бүгд', ...categories])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label:
                              Text('${c == 'Бүгд' ? '🍽️' : emojiOf(c)}  $c'),
                          selected: selectedCategory == c,
                          showCheckmark: false,
                          onSelected: (_) =>
                              setState(() => selectedCategory = c),
                          selectedColor: AppColors.primary,
                          backgroundColor: AppColors.white,
                          side: BorderSide.none,
                          labelStyle: TextStyle(
                            color: AppColors.ink,
                            fontWeight: selectedCategory == c
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // Жорын карт жагсаалт
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 90),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 230,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.76,
                  ),
                  itemCount: items.length,
                  itemBuilder: (_, i) => TweenAnimationBuilder<double>(
                    key: ValueKey('recipe-$i-${items[i].id}'),
                    duration: Duration(milliseconds: 380 + (i * 55)),
                    curve: Curves.easeOutBack,
                    tween: Tween(begin: 0.82, end: 1),
                    builder: (context, scale, child) {
                      return Transform.scale(
                        scale: scale,
                        alignment: Alignment.bottomCenter,
                        child: Opacity(
                          opacity: scale.clamp(0.0, 1.0),
                          child: child,
                        ),
                      );
                    },
                    child: RecipeCard(recipe: items[i]),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: MockStore.version,
      builder: (_, __, ___) {
        final items = MockStore.recipes.where((r) => r.isFavorite).toList();
        return SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Text('Дуртай жорууд',
                    style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink)),
              ),
              Expanded(
                child: items.isEmpty
                    ? const Center(
                        child: Text('Дуртай жор одоогоор алга',
                            style: TextStyle(color: AppColors.muted)))
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 230,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: 0.76,
                        ),
                        itemCount: items.length,
                        itemBuilder: (_, i) => RecipeCard(recipe: items[i]),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class RecipeCard extends StatefulWidget {
  final Recipe recipe;
  const RecipeCard({super.key, required this.recipe});

  @override
  State<RecipeCard> createState() => _RecipeCardState();
}

class _RecipeCardState extends State<RecipeCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: () {
        Navigator.push(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 650),
            reverseTransitionDuration: const Duration(milliseconds: 450),
            pageBuilder: (context, animation, secondaryAnimation) {
              return RecipeDetailPage(recipe: recipe);
            },
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              final offset = Tween<Offset>(
                begin: const Offset(0.08, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ));
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: offset,
                  child: child,
                ),
              );
            },
          ),
        );
      },
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOut,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: cardShadow,
          ),
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Hero(
                        tag: 'recipe-${recipe.id}',
                        child: RecipeThumb(
                          recipe: recipe,
                          emojiSize: 52,
                          radius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: GestureDetector(
                        onTap: () => MockStore.toggleFavorite(recipe),
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: Colors.white.withValues(alpha: 0.9),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 260),
                            transitionBuilder: (child, animation) =>
                                ScaleTransition(
                              scale: CurvedAnimation(
                                parent: animation,
                                curve: Curves.elasticOut,
                              ),
                              child: child,
                            ),
                            child: Icon(
                              recipe.isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              key: ValueKey(recipe.isFavorite),
                              size: 18,
                              color: recipe.isFavorite
                                  ? Colors.red
                                  : AppColors.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(recipe.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: AppColors.ink)),
                    const SizedBox(height: 2),
                    Text('${recipe.category} · ${recipe.level}',
                        style: const TextStyle(
                            color: AppColors.muted, fontSize: 12)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.schedule,
                            size: 14, color: AppColors.primaryDark),
                        const SizedBox(width: 3),
                        Text('${recipe.minutes} мин',
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w600)),
                        const SizedBox(width: 10),
                        const Icon(Icons.local_fire_department_outlined,
                            size: 14, color: AppColors.primaryDark),
                        const SizedBox(width: 3),
                        Text('${recipe.kcal} ккал',
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
