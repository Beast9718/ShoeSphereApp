import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../providers/favorites_provider.dart';
import '../../../shoes/providers/shoe_provider.dart';
import '../../../shoes/presentation/widgets/shoe_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Favorites', style: TextStyle(color: AppColors.textPrimary)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Consumer2<FavoritesProvider, ShoeProvider>(
        builder: (context, favoritesProvider, shoeProvider, child) {
          final favoriteShoes = shoeProvider.shoes
              .where((shoe) => favoritesProvider.isFavorite(shoe.uid))
              .toList();

          if (favoriteShoes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.favorite_border, size: 80, color: AppColors.textSecondary),
                  const SizedBox(height: 16),
                  const Text('No favorite shoes yet', style: TextStyle(fontSize: 18, color: AppColors.textSecondary)),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      // Handled by main screen
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                    child: const Text('Explore Shoes'),
                  )
                ],
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.65,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: favoriteShoes.length,
            itemBuilder: (context, index) {
              final shoe = favoriteShoes[index];
              return ShoeCard(
                shoe: shoe,
                onTap: () {
                  context.push('/shoes/${shoe.uid}');
                },
              );
            },
          );
        },
      ),
    );
  }
}
