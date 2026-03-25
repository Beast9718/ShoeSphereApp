import 'review_model.dart';

class ShoeModel {
  final String uid;
  final String name;
  final String company;
  final String category;
  final double price;
  final List<String>? imageUrl;
  final String publishedAt;
  final int stock;
  final String createdAt;
  final String updatedAt;
  final List<ReviewModel>? reviews;

  ShoeModel({
    required this.uid,
    required this.name,
    required this.company,
    required this.category,
    required this.price,
    this.imageUrl,
    required this.publishedAt,
    required this.stock,
    required this.createdAt,
    required this.updatedAt,
    this.reviews,
  });

  factory ShoeModel.fromJson(Map<String, dynamic> json) {
    return ShoeModel(
      uid: json['uid'] as String? ?? '',
      name: json['name'] as String? ?? '',
      company: json['company'] as String? ?? '',
      category: json['category'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: (json['image_url'] as List<dynamic>?)?.map((e) => e as String).toList(),
      publishedAt: json['published_at'] as String? ?? '',
      stock: json['stock'] as int? ?? 0,
      createdAt: json['created_at'] as String? ?? '',
      updatedAt: json['updated_at'] as String? ?? '',
      reviews: json['reviews'] != null
          ? (json['reviews'] as List).map((i) => ReviewModel.fromJson(i)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'name': name,
      'company': company,
      'category': category,
      'price': price,
      'image_url': imageUrl,
      'published_at': publishedAt,
      'stock': stock,
      'created_at': createdAt,
      'updated_at': updatedAt,
      if (reviews != null) 'reviews': reviews!.map((e) => e.toJson()).toList(),
    };
  }
}
