import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;
  
  AppLocalizations(this.locale);
  
  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }
  
  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();
  
  bool get isArabic => locale.languageCode == 'ar';
  bool get isRtl => isArabic;
  
  // App Name
  String get appName => isArabic ? 'بطاقاتي الائتمانية' : 'Bataqati';
  String get appTagline => isArabic ? 'إدارة ذكية لبطاقاتك' : 'Smart Card Management';
  
  // Tab Bar
  String get tabHome => isArabic ? 'الرئيسية' : 'Home';
  String get tabCards => isArabic ? 'البطاقات' : 'Cards';
  String get tabCompare => isArabic ? 'المقارنة' : 'Compare';
  String get tabInsights => isArabic ? 'رؤى' : 'Insights';
  String get tabSettings => isArabic ? 'الإعدادات' : 'Settings';
  
  // Home Screen
  String get totalBalance => isArabic ? 'إجمالي الرصيد' : 'Total Balance';
  String get creditLimit => isArabic ? 'الحد الائتماني' : 'Credit Limit';
  String get available => isArabic ? 'متاح' : 'Available';
  String get used => isArabic ? 'مستخدم' : 'Used';
  String get statementBalance => isArabic ? 'رصيد الكشف' : 'Statement Balance';
  String get minimumPayment => isArabic ? 'الحد الأدنى' : 'Minimum Payment';
  String get dueDate => isArabic ? 'تاريخ الاستحقاق' : 'Due Date';
  String get currentBalance => isArabic ? 'الرصيد الحالي' : 'Current Balance';
  String get utilization => isArabic ? 'نسبة الاستهلاك' : 'Utilization';
  
  // Nudge Messages
  String get nudgeHighUtilization => isArabic 
    ? '⚠️ استهلاك عالي! سدد جزءاً لتجنب فوائد عالية'
    : '⚠️ High utilization! Pay down to avoid high interest';
  
  String get nudgePaymentDueSoon => isArabic 
    ? '⏰ فاتورتك مستحقة قريباً!' 
    : '⏰ Payment due soon!';
  
  String get nudgeMinPaymentTrap => isArabic 
    ? '🚨 فخ الدفع الأدنى: ستدفع فوائد لسنوات!'
    : '🚨 Minimum Payment Trap: You\'ll pay interest for years!';
  
  // AI Comparison
  String get aiCompareTitle => isArabic ? 'مقارنة البطاقات بالذكاء الاصطناعي' : 'AI Card Comparison';
  String get aiCompareSubtitle => isArabic 
    ? 'اختر أفضل بطاقة لاحتياجاتك' 
    : 'Find the best card for your needs';
  String get compareByCashBack => isArabic ? 'استرداد نقدي' : 'Cash Back';
  String get compareByRewards => isArabic ? 'مكافآت' : 'Rewards';
  String get compareByTravel => isArabic ? 'سفر' : 'Travel';
  String get compareByLowRate => isArabic ? 'أقل فائدة' : 'Low Interest';
  String get recommendedCard => isArabic ? 'البطاقة الموصى بها' : 'Recommended Card';
  String get yourCards => isArabic ? 'بطاقاتك' : 'Your Cards';
  
  // Upgrade Screen
  String get upgradeTitle => isArabic ? 'الترقية إلى Pro' : 'Upgrade to Pro';
  String get upgradeSubtitle => isArabic 
    ? 'افتح كل الميزات الذكية' 
    : 'Unlock all smart features';
  String get proFeatures => isArabic ? 'ميزات Pro' : 'Pro Features';
  String get unlimitedCards => isArabic ? 'بطاقات غير محدودة' : 'Unlimited Cards';
  String get smartInsights => isArabic ? 'رؤى ذكية متقدمة' : 'Advanced Smart Insights';
  String get aiComparison => isArabic ? 'مقارنة AI متقدمة' : 'Advanced AI Comparison';
  String get noAds => isArabic ? 'بدون إعلانات' : 'No Ads';
  String get prioritySupport => isArabic ? 'دعم أولوي' : 'Priority Support';
  String get monthlyPrice => isArabic ? '5.99 ريال/شهر' : '5.99 SAR/month';
  String get yearlyPrice => isArabic ? '49 ريال/سنة' : '49 SAR/year';
  String get yearlySave => isArabic ? 'وفر 30%' : 'Save 30%';
  String get upgradeNow => isArabic ? 'ترقية الآن' : 'Upgrade Now';
  String get freePlan => isArabic ? 'الخطة المجانية' : 'Free Plan';
  String get currentPlan => isArabic ? 'خطتك الحالية' : 'Current Plan';
  String get cardsRemaining => isArabic 
    ? 'لديك 3 بطاقات متبقية' 
    : 'You have 3 cards remaining';
  
  // Card Details
  String get addNewCard => isArabic ? 'إضافة بطاقة جديدة' : 'Add New Card';
  String get cardNumber => isArabic ? 'رقم البطاقة' : 'Card Number';
  String get cardHolder => isArabic ? 'اسم حامل البطاقة' : 'Cardholder Name';
  String get expiryDate => isArabic ? 'تاريخ الانتهاء' : 'Expiry Date';
  String get cvv => isArabic ? 'رمز الأمان' : 'CVV';
  
  // Common
  String get loading => isArabic ? 'جاري التحميل...' : 'Loading...';
  String get error => isArabic ? 'خطأ' : 'Error';
  String get retry => isArabic ? 'إعادة المحاولة' : 'Retry';
  String get save => isArabic ? 'حفظ' : 'Save';
  String get cancel => isArabic ? 'إلغاء' : 'Cancel';
  String get done => isArabic ? 'تم' : 'Done';
  String get sar => isArabic ? 'ر.س' : 'SAR';
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();
  
  @override
  bool isSupported(Locale locale) => ['en', 'ar'].contains(locale.languageCode);
  
  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }
  
  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
