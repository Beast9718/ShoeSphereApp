class ReviewModel {
  final String uid;
  final int rating;
  final String reviewText;
  final String? userUid;
  final String? shoeUid;
  final String createdAt;
  final String updatedAt;

  ReviewModel({
    required this.uid,
    required this.rating,
    required this.reviewText,
    this.userUid,
    this.shoeUid,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      uid: json['uid'] as String? ?? '',
      rating: json['rating'] as int? ?? 0,
      reviewText: json['review_text'] as String? ?? '',
      userUid: json['user_uid'] as String?,
      shoeUid: json['shoe_uid'] as String?,
      createdAt: json['created_at'] as String? ?? '',
      updatedAt: json['updated_at'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'rating': rating,
      'review_text': reviewText,
      'user_uid': userUid,
      'shoe_uid': shoeUid,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
