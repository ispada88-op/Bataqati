import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/credit_card_model.dart';
import '../../../services/hive_service.dart';

/// User subscription status
enum SubscriptionStatus {
  free,
  pro,
}

/// User subscription provider with Hive persistence
final subscriptionProvider = StateNotifierProvider<SubscriptionNotifier, SubscriptionStatus>((ref) {
  return SubscriptionNotifier();
});

class SubscriptionNotifier extends StateNotifier<SubscriptionStatus> {
  SubscriptionNotifier() : super(HiveService.isPro ? SubscriptionStatus.pro : SubscriptionStatus.free);
  
  void upgradeToPro() {
    state = SubscriptionStatus.pro;
    HiveService.setProStatus(true);
  }
  
  void downgradeToFree() {
    state = SubscriptionStatus.free;
    HiveService.setProStatus(false);
  }
  
  bool get isPro => state == SubscriptionStatus.pro;
}

/// Current locale provider
final localeProvider = StateProvider<Locale>((ref) => const Locale('ar'));

/// User cards provider with Hive persistence
final userCardsProvider = StateNotifierProvider<UserCardsNotifier, List<CreditCardModel>>((ref) {
  return UserCardsNotifier(ref);
});

/// User cards notifier with Hive persistence
class UserCardsNotifier extends StateNotifier<List<CreditCardModel>> {
  final Ref ref;
  
  UserCardsNotifier(this.ref) : super([]) {
    _loadCards();
  }
  
  /// Load cards from Hive storage
  void _loadCards() {
    final cards = HiveService.getAllCards();
    state = cards;
  }
  
  /// Add a new card and save to Hive
  Future<void> addCard(CreditCardModel card) async {
    await HiveService.saveCard(card);
    state = [...state, card];
  }
  
  /// Update an existing card and save to Hive
  Future<void> updateCard(CreditCardModel card) async {
    await HiveService.saveCard(card);
    state = state.map((c) => c.id == card.id ? card : c).toList();
  }
  
  /// Remove a card and delete from Hive
  Future<void> removeCard(String cardId) async {
    await HiveService.deleteCard(cardId);
    state = state.where((c) => c.id != cardId).toList();
  }
  
  /// Refresh cards from Hive (useful after external changes)
  void refresh() {
    _loadCards();
  }
  
  /// Check if user can add more cards (free = 3, pro = unlimited)
  bool get canAddMoreCards {
    final isPro = ref.read(subscriptionProvider) == SubscriptionStatus.pro;
    return HiveService.canAddCard(state.length);
  }
  
  /// Get remaining cards slot for free users
  int get remainingSlots {
    if (ref.read(subscriptionProvider) == SubscriptionStatus.pro) {
      return -1; // Unlimited
    }
    return HiveService.cardLimit - state.length;
  }
}

/// Total balance provider
final totalBalanceProvider = Provider<double>((ref) {
  final cards = ref.watch(userCardsProvider);
  return cards.fold(0.0, (sum, card) => sum + card.currentBalance);
});

/// Total credit limit provider
final totalCreditLimitProvider = Provider<double>((ref) {
  final cards = ref.watch(userCardsProvider);
  return cards.fold(0.0, (sum, card) => sum + card.creditLimit);
});

/// Total available credit provider
final totalAvailableCreditProvider = Provider<double>((ref) {
  final cards = ref.watch(userCardsProvider);
  return cards.fold(0.0, (sum, card) => sum + card.availableCredit);
});

/// Total loyalty points provider
final totalLoyaltyPointsProvider = Provider<int>((ref) {
  final cards = ref.watch(userCardsProvider);
  return cards.fold(0, (sum, card) => sum + card.loyaltyPoints);
});

/// Cards with alerts (high utilization, due soon, etc.)
final cardsWithAlertsProvider = Provider<List<CreditCardModel>>((ref) {
  final cards = ref.watch(userCardsProvider);
  return cards.where((card) => 
    card.isHighUtilization || 
    card.isDueSoon || 
    card.isMinPaymentTrap ||
    card.isNearLimit
  ).toList();
});

/// Selected card for details
final selectedCardProvider = StateProvider<CreditCardModel?>((ref) => null);

/// AI Comparison state
final aiComparisonCriteriaProvider = StateProvider<ComparisonCriteria>((ref) => ComparisonCriteria.bestOverall);

/// AI Comparison results
final aiComparisonResultsProvider = Provider<List<CardComparisonResult>>((ref) {
  final cards = ref.watch(userCardsProvider);
  final criteria = ref.watch(aiComparisonCriteriaProvider);
  
  if (cards.isEmpty) return [];
  
  return cards.map((card) {
    double score;
    String reason;
    
    switch (criteria) {
      case ComparisonCriteria.cashBack:
        score = card.cashBackRate * 100;
        reason = 'استرداد نقدي ${card.cashBackRate * 100}% على جميع المشتريات';
        break;
      case ComparisonCriteria.rewards:
        score = card.rewardRate * 100;
        reason = 'مكافآت ${card.rewardRate * 100}% قابلة للتجميع';
        break;
      case ComparisonCriteria.travel:
        score = card.isPremium ? 90 : 60;
        reason = card.isPremium 
          ? 'تأمين سفر مجاني + صالات مطار'
          : 'تأمين سفر أساسي';
        break;
      case ComparisonCriteria.lowInterest:
        score = (1 - card.interestRate) * 100;
        reason = 'نسبة فائدة ${card.interestRate * 100}% سنوياً';
        break;
      case ComparisonCriteria.bestOverall:
        score = (card.cashBackRate * 40) + 
                (card.rewardRate * 30) + 
                ((1 - card.interestRate) * 20) +
                (card.isPremium ? 10 : 0);
        reason = 'أفضل قيمة شاملة';
        break;
    }
    
    return CardComparisonResult(
      card: card,
      score: score,
      reason: reason,
      criteria: criteria,
    );
  }).toList()
    ..sort((a, b) => b.score.compareTo(a.score));
});

/// Recommended card based on current usage
final recommendedCardProvider = Provider<CreditCardModel?>((ref) {
  final cards = ref.watch(userCardsProvider);
  if (cards.isEmpty) return null;
  
  // Find card with best cash back that's not maxed out
  final availableCards = cards.where((c) => !c.isNearLimit).toList();
  if (availableCards.isEmpty) return cards.first;
  
  return availableCards.reduce((a, b) => 
    a.cashBackRate >= b.cashBackRate ? a : b
  );
});
