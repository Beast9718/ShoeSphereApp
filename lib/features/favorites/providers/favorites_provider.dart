import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class FavoritesProvider with ChangeNotifier {
  final _storage = const FlutterSecureStorage();
  final String _favoritesKey = 'user_favorites';

  List<String> _favoriteShoeUids = [];

  List<String> get favoriteShoeUids => _favoriteShoeUids;

  FavoritesProvider() {
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    try {
      final favString = await _storage.read(key: _favoritesKey);
      if (favString != null) {
        final List<dynamic> decoded = jsonDecode(favString);
        _favoriteShoeUids = List<String>.from(decoded);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading favorites: $e');
    }
  }

  Future<void> _saveFavorites() async {
    try {
      final String encoded = jsonEncode(_favoriteShoeUids);
      await _storage.write(key: _favoritesKey, value: encoded);
    } catch (e) {
      debugPrint('Error saving favorites: $e');
    }
  }

  bool isFavorite(String shoeUid) {
    return _favoriteShoeUids.contains(shoeUid);
  }

  void toggleFavorite(String shoeUid) {
    if (_favoriteShoeUids.contains(shoeUid)) {
      _favoriteShoeUids.remove(shoeUid);
    } else {
      _favoriteShoeUids.add(shoeUid);
    }
    _saveFavorites();
    notifyListeners();
  }
}
