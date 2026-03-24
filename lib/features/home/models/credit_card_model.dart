import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

part 'credit_card_model.g.dart';

/// Credit Card Model for Bataqati App
/// Models credit card data with all financial metrics
@HiveType(typeId: 0)
class CreditCardModel extends HiveObject {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String bankName;
  
  @HiveField(2)
  final String cardName;
  
  @HiveField(3)
  final String cardLast4;
  
  @HiveField(4)
  final String cardType;
  
  @HiveField(5)
  final int cardColorValue;
  
  @HiveField(6)
  final double creditLimit;
  
  @HiveField(7)
  final double currentBalance;
  
  @HiveField(8)
  final double statementBalance;
  
  @HiveField(9)
  final double minimumPayment;
  
  @HiveField(10)
  final DateTime dueDate;
  
  @HiveField(11)
  final double interestRate;
  
  @HiveField(12)
  final double cashBackRate;
  
  @HiveField(13)
  final double rewardRate;
  
  @HiveField(14)
  final String network;
  
  @HiveField(15)
  final bool isPremium;
  
  @HiveField(16)
  final String? cardLogo;
  
  @HiveField(17)
  final int loyaltyPoints;
  
  // Transient property - not stored in Hive
  Color get cardColor => Color(cardColorValue);
  
  CreditCardModel({
    required this.id,
    required this.bankName,
    required this.cardName,
    required this.cardLast4,
    required this.cardType,
    required this.cardColorValue,
    required this.creditLimit,
    required this.currentBalance,
    required this.statementBalance,
    required this.minimumPayment,
    required this.dueDate,
    this.interestRate = 0.249,
    this.cashBackRate = 0.01,
    this.rewardRate = 0.01,
    this.network = 'VISA',
    this.isPremium = false,
    this.cardLogo,
    this.loyaltyPoints = 0,
  });
  
  /// Factory constructor from Color
  factory CreditCardModel.withColor({
    required String id,
    required String bankName,
    required String cardName,
    required String cardLast4,
    required String cardType,
    required Color cardColor,
    required double creditLimit,
    required double currentBalance,
    required double statementBalance,
    required double minimumPayment,
    required DateTime dueDate,
    double interestRate = 0.249,
    double cashBackRate = 0.01,
    double rewardRate = 0.01,
    String network = 'VISA',
    bool isPremium = false,
    String? cardLogo,
    int loyaltyPoints = 0,
  }) {
    return CreditCardModel(
      id: id,
      bankName: bankName,
      cardName: cardName,
      cardLast4: cardLast4,
      cardType: cardType,
      cardColorValue: cardColor.toARGB32(),
      creditLimit: creditLimit,
      currentBalance: currentBalance,
      statementBalance: statementBalance,
      minimumPayment: minimumPayment,
      dueDate: dueDate,
      interestRate: interestRate,
      cashBackRate: cashBackRate,
      rewardRate: rewardRate,
      network: network,
      isPremium: isPremium,
      cardLogo: cardLogo,
      loyaltyPoints: loyaltyPoints,
    );
  }
  
  /// Calculate available credit
  double get availableCredit => creditLimit - currentBalance;
  
  /// Calculate utilization percentage
  double get utilizationPercent => (currentBalance / creditLimit) * 100;
  
  /// Check if high utilization (> 50%)
  bool get isHighUtilization => utilizationPercent > 50;
  
  /// Check if near limit (> 80%)
  bool get isNearLimit => utilizationPercent > 80;
  
  /// Days until due date
  int get daysUntilDue {
    final now = DateTime.now();
    return dueDate.difference(now).inDays;
  }
  
  /// Check if payment is due soon (within 7 days)
  bool get isDueSoon => daysUntilDue <= 7 && daysUntilDue >= 0;
  
  /// Check if payment is overdue
  bool get isOverdue => daysUntilDue < 0;
  
  /// Check if minimum payment trap is detected
  bool get isMinPaymentTrap {
    if (minimumPayment <= 0 || statementBalance <= 0) return false;
    final minPercent = (minimumPayment / statementBalance) * 100;
    return minPercent <= 5 && interestRate > 0.20;
  }
  
  /// Calculate total interest if only minimum is paid
  double get minPaymentTotalInterest {
    if (isMinPaymentTrap) {
      return statementBalance * 0.5;
    }
    return 0;
  }
  
  /// Get card gradient colors
  List<Color> get gradientColors {
    if (cardColorValue != Colors.transparent.toARGB32()) {
      return [
        Color(cardColorValue),
        Color(cardColorValue).withValues(alpha: 0.7),
      ];
    }
    switch (bankName.toLowerCase()) {
      case 'snb':
        return const [Color(0xFF667eea), Color(0xFF764ba2)];
      case 'riyadh':
        return const [Color(0xFF11998e), Color(0xFF38ef7d)];
      case 'alrajhi':
        return const [Color(0xFF4facfe), Color(0xFF00f2fe)];
      default:
        return const [Color(0xFF667eea), Color(0xFF764ba2)];
    }
  }
  
  /// Copy with new values
  CreditCardModel copyWith({
    String? id,
    String? bankName,
    String? cardName,
    String? cardLast4,
    String? cardType,
    int? cardColorValue,
    Color? cardColor,
    double? creditLimit,
    double? currentBalance,
    double? statementBalance,
    double? minimumPayment,
    DateTime? dueDate,
    double? interestRate,
    double? cashBackRate,
    double? rewardRate,
    String? network,
    bool? isPremium,
    String? cardLogo,
    int? loyaltyPoints,
  }) {
    return CreditCardModel(
      id: id ?? this.id,
      bankName: bankName ?? this.bankName,
      cardName: cardName ?? this.cardName,
      cardLast4: cardLast4 ?? this.cardLast4,
      cardType: cardType ?? this.cardType,
      cardColorValue: cardColorValue ?? this.cardColorValue,
      creditLimit: creditLimit ?? this.creditLimit,
      currentBalance: currentBalance ?? this.currentBalance,
      statementBalance: statementBalance ?? this.statementBalance,
      minimumPayment: minimumPayment ?? this.minimumPayment,
      dueDate: dueDate ?? this.dueDate,
      interestRate: interestRate ?? this.interestRate,
      cashBackRate: cashBackRate ?? this.cashBackRate,
      rewardRate: rewardRate ?? this.rewardRate,
      network: network ?? this.network,
      isPremium: isPremium ?? this.isPremium,
      cardLogo: cardLogo ?? this.cardLogo,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
    );
  }
}

/// Extension to convert Color to List<Color>
extension ColorExtension on Color {
  List<Color> toList() => [this, withValues(alpha: 0.7)];
}

/// Comparison criteria for AI engine
enum ComparisonCriteria {
  cashBack,
  rewards,
  travel,
  lowInterest,
  bestOverall,
}

/// AI Comparison result
class CardComparisonResult {
  final CreditCardModel card;
  final double score;
  final String reason;
  final ComparisonCriteria criteria;
  
  CardComparisonResult({
    required this.card,
    required this.score,
    required this.reason,
    required this.criteria,
  });
}
