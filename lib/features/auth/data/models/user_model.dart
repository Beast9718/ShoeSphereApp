import '../../../shoes/data/models/shoe_model.dart';
import '../../../shoes/data/models/review_model.dart';

class UserModel {
  final String uid;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final bool isVerified;
  final String createdAt;
  final String updatedAt;
  final List<ShoeModel> shoes;
  final List<ReviewModel> reviews;

  UserModel({
    required this.uid,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.isVerified,
    required this.createdAt,
    required this.updatedAt,
    required this.shoes,
    required this.reviews,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] as String? ?? '',
      username: json['username'] as String? ?? '',
      email: json['email'] as String? ?? '',
      firstName: json['first_name'] as String? ?? '',
      lastName: json['last_name'] as String? ?? '',
      isVerified: json['is_verified'] as bool? ?? false,
      createdAt: json['created_at'] as String? ?? '',
      updatedAt: json['updated_at'] as String? ?? '',
      shoes: json['shoes'] != null
          ? (json['shoes'] as List).map((i) => ShoeModel.fromJson(i)).toList()
          : [],
      reviews: json['reviews'] != null
          ? (json['reviews'] as List).map((i) => ReviewModel.fromJson(i)).toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'username': username,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'is_verified': isVerified,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'shoes': shoes.map((e) => e.toJson()).toList(),
      'reviews': reviews.map((e) => e.toJson()).toList(),
    };
  }
}
