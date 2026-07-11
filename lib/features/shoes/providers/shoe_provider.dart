import 'package:flutter/material.dart';
import '../data/models/shoe_model.dart';
import '../data/repositories/shoe_repository.dart';

class ShoeProvider extends ChangeNotifier {
  final ShoeRepository _repository = ShoeRepository();
  List<ShoeModel> _shoes = [];

  List<ShoeModel> get shoes => _shoes;

  ShoeModel? _selectedShoe;
  ShoeModel? get selectedShoe => _selectedShoe;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> loadShoes() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _shoes = await _repository.getAllShoes();
    } catch (e) {
      _errorMessage = e.toString();
      // Optionally fallback or clear
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchShoeDetail(String uid) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedShoe = await _repository.getShoeById(uid);
      
      // Also update the shoe in the list if it exists to keep data fresh
      final index = _shoes.indexWhere((s) => s.uid == uid);
      if (index != -1 && _selectedShoe != null) {
        _shoes[index] = _selectedShoe!;
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ShoeModel?> createShoe(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newShoe = await _repository.createShoe(data);
      _shoes.add(newShoe);
      return newShoe;
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ShoeModel?> updateShoe(String uid, Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updatedShoe = await _repository.updateShoe(uid, data);
      
      final index = _shoes.indexWhere((s) => s.uid == uid);
      if (index != -1) {
        _shoes[index] = updatedShoe;
      }
      
      if (_selectedShoe?.uid == uid) {
        _selectedShoe = updatedShoe;
      }
      
      return updatedShoe;
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteShoe(String uid) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.deleteShoe(uid);
      
      _shoes.removeWhere((s) => s.uid == uid);
      if (_selectedShoe?.uid == uid) {
        _selectedShoe = null;
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addReview(String shoeUid, int rating, String reviewText) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.addReview(shoeUid, rating, reviewText);
      await fetchShoeDetail(shoeUid);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteReview(String shoeUid, String reviewUid) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.deleteReview(reviewUid);
      await fetchShoeDetail(shoeUid);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
