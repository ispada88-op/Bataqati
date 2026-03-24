import 'package:hive_flutter/hive_flutter.dart';
import '../features/home/models/credit_card_model.dart';
import '../features/home/models/reward_model.dart';

/// Hive Service for persistent storage
/// Handles all Hive database operations for Bataqati app
class HiveService {
  static const String cardsBoxName = 'cardsBox';
  static const String rewardsBoxName = 'rewardsBox';
  static const String settingsBoxName = 'settingsBox';
  static const String subscriptionBoxName = 'subscriptionBox';
  
  static late Box<CreditCardModel> cardsBox;
  static late Box<RedeemedReward> rewardsBox;
  static late Box<dynamic> settingsBox;
  static late Box<dynamic> subscriptionBox;
  
  /// Initialize Hive and register adapters
  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Register TypeAdapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(CreditCardModelAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(RewardModelAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(RedeemedRewardAdapter());
    }
    
    // Open boxes
    cardsBox = await Hive.openBox<CreditCardModel>(cardsBoxName);
    rewardsBox = await Hive.openBox<RedeemedReward>(rewardsBoxName);
    settingsBox = await Hive.openBox(settingsBoxName);
    subscriptionBox = await Hive.openBox(subscriptionBoxName);
    
    // Initialize demo data if empty
    if (cardsBox.isEmpty) {
      await _initializeDemoData();
    }
  }
  
  /// Initialize demo cards for first-time users
  static Future<void> _initializeDemoData() async {
    final demoCards = [
      CreditCardModel(
        id: '1',
        bankName: 'الراجحي',
        cardName: 'توقيع',
        cardLast4: '4521',
        cardType: 'Signature',
        cardColorValue: 0xFF667eea,
        creditLimit: 50000,
        currentBalance: 32500,
        statementBalance: 12500,
        minimumPayment: 625,
        dueDate: DateTime.now().add(const Duration(days: 5)),
        interestRate: 0.229,
        cashBackRate: 0.02,
        rewardRate: 0.025,
        network: 'VISA',
        isPremium: true,
        loyaltyPoints: 12500,
      ),
      CreditCardModel(
        id: '2',
        bankName: 'البنك الأهلي',
        cardName: 'بلاتينيوم',
        cardLast4: '8892',
        cardType: 'Platinum',
        cardColorValue: 0xFF11998e,
        creditLimit: 30000,
        currentBalance: 24000,
        statementBalance: 8400,
        minimumPayment: 420,
        dueDate: DateTime.now().add(const Duration(days: 12)),
        interestRate: 0.249,
        cashBackRate: 0.015,
        rewardRate: 0.02,
        network: 'MASTERCARD',
        isPremium: true,
        loyaltyPoints: 8300,
      ),
      CreditCardModel(
        id: '3',
        bankName: 'البنك السعودي الأول',
        cardName: 'ذهبي',
        cardLast4: '1234',
        cardType: 'Gold',
        cardColorValue: 0xFFf093fb,
        creditLimit: 20000,
        currentBalance: 8500,
        statementBalance: 3200,
        minimumPayment: 160,
        dueDate: DateTime.now().add(const Duration(days: 18)),
        interestRate: 0.269,
        cashBackRate: 0.01,
        rewardRate: 0.015,
        network: 'VISA',
        isPremium: false,
        loyaltyPoints: 4100,
      ),
    ];
    
    for (final card in demoCards) {
      await cardsBox.put(card.id, card);
    }
  }
  
  // ==================== CARDS OPERATIONS ====================
  
  /// Get all cards from Hive
  static List<CreditCardModel> getAllCards() {
    return cardsBox.values.toList();
  }
  
  /// Get card by ID
  static CreditCardModel? getCard(String id) {
    return cardsBox.get(id);
  }
  
  /// Save a card (add or update)
  static Future<void> saveCard(CreditCardModel card) async {
    await cardsBox.put(card.id, card);
  }
  
  /// Delete a card
  static Future<void> deleteCard(String cardId) async {
    await cardsBox.delete(cardId);
  }
  
  /// Watch cards box for changes
  static Stream<BoxEvent> watchCards() {
    return cardsBox.watch();
  }
  
  /// Get cards count
  static int get cardsCount => cardsBox.length;
  
  /// Clear all cards
  static Future<void> clearAllCards() async {
    await cardsBox.clear();
  }
  
  // ==================== REWARDS OPERATIONS ====================
  
  /// Get all redeemed rewards
  static List<RedeemedReward> getAllRedeemedRewards() {
    return rewardsBox.values.toList();
  }
  
  /// Save a redeemed reward
  static Future<void> saveRedeemedReward(RedeemedReward reward) async {
    await rewardsBox.put(reward.id, reward);
  }
  
  /// Delete a redeemed reward
  static Future<void> deleteRedeemedReward(String rewardId) async {
    await rewardsBox.delete(rewardId);
  }
  
  /// Watch rewards box for changes
  static Stream<BoxEvent> watchRewards() {
    return rewardsBox.watch();
  }
  
  // ==================== SUBSCRIPTION OPERATIONS ====================
  
  /// Get subscription status (true = Pro, false = Free)
  static bool get isPro {
    return subscriptionBox.get('isPro', defaultValue: false) as bool;
  }
  
  /// Set subscription status
  static Future<void> setProStatus(bool proStatus) async {
    await subscriptionBox.put('isPro', proStatus);
  }
  
  /// Get subscription expiry date
  static DateTime? get subscriptionExpiry {
    final expiry = subscriptionBox.get('expiryDate');
    if (expiry == null) return null;
    return DateTime.parse(expiry as String);
  }
  
  /// Set subscription expiry date
  static Future<void> setSubscriptionExpiry(DateTime date) async {
    await subscriptionBox.put('expiryDate', date.toIso8601String());
  }
  
  // ==================== SETTINGS OPERATIONS ====================
  
  /// Get locale
  static String get locale {
    return settingsBox.get('locale', defaultValue: 'ar') as String;
  }
  
  /// Set locale
  static Future<void> setLocale(String localeCode) async {
    await settingsBox.put('locale', localeCode);
  }
  
  /// Get card limit for free users
  static int get cardLimit {
    return settingsBox.get('cardLimit', defaultValue: 3) as int;
  }
  
  /// Check if user can add more cards (free = 3, pro = unlimited)
  static bool canAddCard(int currentCount) {
    if (isPro) return true;
    return currentCount < cardLimit;
  }
  
  /// Close all boxes
  static Future<void> close() async {
    await cardsBox.close();
    await rewardsBox.close();
    await settingsBox.close();
    await subscriptionBox.close();
  }
}
