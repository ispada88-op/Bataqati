import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

part 'reward_model.g.dart';

/// Reward Model - نموذج المكافأة
@HiveType(typeId: 1)
class RewardModel extends HiveObject {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String title;
  
  @HiveField(2)
  final String titleEn;
  
  @HiveField(3)
  final String category;
  
  @HiveField(4)
  final int pointsPrice;
  
  @HiveField(5)
  final int milesPrice;
  
  @HiveField(6)
  final String description;
  
  @HiveField(7)
  final String? imageUrl;
  
  @HiveField(8)
  final int? imageIconCode;
  
  @HiveField(9)
  final IconData? imageIcon;
  
  @HiveField(10)
  final List<String> cardNetworks;
  
  @HiveField(11)
  final int expiryDays;
  
  @HiveField(12)
  final bool isFeatured;
  
  @HiveField(13)
  final int? stock;

  RewardModel({
    required this.id,
    required this.title,
    required this.titleEn,
    required this.category,
    required this.pointsPrice,
    this.milesPrice = 0,
    required this.description,
    this.imageUrl,
    this.imageIconCode,
    this.imageIcon,
    required this.cardNetworks,
    this.expiryDays = 30,
    this.isFeatured = false,
    this.stock,
  });
}

/// Redeemed Reward Model for Hive
@HiveType(typeId: 2)
class RedeemedReward extends HiveObject {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String rewardId;
  
  @HiveField(2)
  final String title;
  
  @HiveField(3)
  final String titleEn;
  
  @HiveField(4)
  final String category;
  
  @HiveField(5)
  final int pointsUsed;
  
  @HiveField(6)
  final DateTime redeemedAt;
  
  @HiveField(7)
  final DateTime? expiresAt;
  
  @HiveField(8)
  final String? voucherCode;
  
  @HiveField(9)
  final bool isUsed;
  
  RedeemedReward({
    required this.id,
    required this.rewardId,
    required this.title,
    required this.titleEn,
    required this.category,
    required this.pointsUsed,
    required this.redeemedAt,
    this.expiresAt,
    this.voucherCode,
    this.isUsed = false,
  });
  
  RedeemedReward copyWith({
    String? id,
    String? rewardId,
    String? title,
    String? titleEn,
    String? category,
    int? pointsUsed,
    DateTime? redeemedAt,
    DateTime? expiresAt,
    String? voucherCode,
    bool? isUsed,
  }) {
    return RedeemedReward(
      id: id ?? this.id,
      rewardId: rewardId ?? this.rewardId,
      title: title ?? this.title,
      titleEn: titleEn ?? this.titleEn,
      category: category ?? this.category,
      pointsUsed: pointsUsed ?? this.pointsUsed,
      redeemedAt: redeemedAt ?? this.redeemedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      voucherCode: voucherCode ?? this.voucherCode,
      isUsed: isUsed ?? this.isUsed,
    );
  }
  
  /// Create from RewardModel
  factory RedeemedReward.fromReward(RewardModel reward) {
    return RedeemedReward(
      id: 'reward_${DateTime.now().millisecondsSinceEpoch}',
      rewardId: reward.id,
      title: reward.title,
      titleEn: reward.titleEn,
      category: reward.category,
      pointsUsed: reward.pointsPrice,
      redeemedAt: DateTime.now(),
      expiresAt: DateTime.now().add(Duration(days: reward.expiryDays)),
      voucherCode: _generateVoucherCode(),
      isUsed: false,
    );
  }
  
  static String _generateVoucherCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = DateTime.now().millisecondsSinceEpoch;
    return List.generate(8, (index) => chars[(random + index * 7) % chars.length]).join();
  }
}
