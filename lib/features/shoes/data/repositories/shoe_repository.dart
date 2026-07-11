import 'dart:convert';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_constants.dart';
import '../models/shoe_model.dart';

class ShoeRepository {
  final ApiClient _apiClient = ApiClient();

  Future<List<ShoeModel>> getAllShoes() async {
    try {
      final response = await _apiClient.get(ApiConstants.shoes);

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        return jsonList.map((json) => ShoeModel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load shoes: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching shoes: $e');
    }
  }

  Future<ShoeModel> getShoeById(String uid) async {
    try {
      final response = await _apiClient.get('${ApiConstants.shoes}$uid');

      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);
        return ShoeModel.fromJson(json);
      } else {
        throw Exception('Failed to load shoe details: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching shoe details: $e');
    }
  }

  Future<ShoeModel> createShoe(Map<String, dynamic> shoeData) async {
    try {
      final response = await _apiClient.post(
        ApiConstants.shoes,
        body: shoeData,
      );

      if (response.statusCode == 201) {
        final Map<String, dynamic> json = jsonDecode(response.body);
        return ShoeModel.fromJson(json);
      } else {
        throw Exception('Failed to create shoe. Status code: ${response.statusCode}\nBody: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error creating shoe: $e');
    }
  }

  Future<ShoeModel> updateShoe(String uid, Map<String, dynamic> shoeData) async {
    try {
      final response = await _apiClient.patch(
        '${ApiConstants.shoes}$uid',
        body: shoeData,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);
        return ShoeModel.fromJson(json);
      } else {
        throw Exception('Failed to update shoe. Status code: ${response.statusCode}\nBody: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error updating shoe: $e');
    }
  }

  Future<void> deleteShoe(String uid) async {
    try {
      final response = await _apiClient.delete('${ApiConstants.shoes}$uid');

      // Depending on the backend, successful delete might return 204 No Content or 200 OK
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete shoe. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting shoe: $e');
    }
  }

  Future<void> addReview(String shoeUid, int rating, String reviewText) async {
    try {
      final response = await _apiClient.post(
        '${ApiConstants.baseUrl}/reviews/shoe/$shoeUid',
        body: {
          'rating': rating,
          'review_text': reviewText,
        },
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Failed to add review. Status code: ${response.statusCode}\nBody: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error adding review: $e');
    }
  }

  Future<void> deleteReview(String reviewUid) async {
    try {
      final response = await _apiClient.delete(
        '${ApiConstants.baseUrl}/reviews/$reviewUid',
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete review. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting review: $e');
    }
  }
}
