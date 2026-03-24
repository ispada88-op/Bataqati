import 'package:intl/intl.dart';

/// منسق العملات المركزي لتحويل المبالغ المخزنة بالسنتات إلى تنسيق مقروء.
/// 
/// جميع المبالغ في قاعدة البيانات مخزنة كـ Integer (بالسنت/الهللة) لتجنب مشاكل
/// تقريب الفواصل العشرية. هذا الكلاس مسؤول عن تحويلها إلى تنسيق عرض مناسب.
class CurrencyFormatter {
  /// تنسيق رقم مخزن بالسنتات إلى نص مالي مقروء.
  /// 
  /// مثال:
  /// - 10000 → '100.00'
  /// - 500 → '5.00'
  /// - 0 → '0.00'
  static String format(int cents) {
    final amount = cents / 100.0;
    return NumberFormat.currency(
      locale: 'ar_SA',
      symbol: '',
      decimalDigits: 2,
    ).format(amount);
  }

  /// تنسيق رقم مخزن بالسنتات مع إضافة رمز العملة.
  /// 
  /// مثال:
  /// - 10000 → '100.00 ر.س'
  /// - 500 → '5.00 ر.س'
  static String formatWithSymbol(int cents) {
    final amount = cents / 100.0;
    return NumberFormat.currency(
      locale: 'ar_SA',
      symbol: 'ر.س',
      decimalDigits: 2,
    ).format(amount);
  }

  /// تحويل مبلغ عشري إلى سنتات (Integer).
  /// 
  /// مثال:
  /// - 100.50 → 10050
  /// - 5.00 → 500
  static int toCents(double amount) {
    return (amount * 100).round();
  }

  /// تنسيق مبلغ عشري مباشر إلى نص مالي.
  /// 
  /// مفيد عند التعامل مع مبالغ غير مخزنة في قاعدة البيانات.
  static String formatDouble(double amount) {
    return NumberFormat.currency(
      locale: 'ar_SA',
      symbol: '',
      decimalDigits: 2,
    ).format(amount);
  }

  /// تنسيق مبلغ مع إضافة فاصلة الآلاف.
  /// 
  /// مثال:
  /// - 1000000 → '1,000,000.00'
  static String formatWithThousands(int cents) {
    final amount = cents / 100.0;
    final formatter = NumberFormat('#,##0.00', 'ar_SA');
    return formatter.format(amount);
  }

  /// تنسيق مبلغ مختصر (بالآلاف أو الملايين).
  /// 
  /// مثال:
  /// - 1500000 → '1.5 مليون'
  /// - 2500 → '2.5 ألف'
  static String formatShort(int cents) {
    final amount = cents / 100.0;
    
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)} مليون';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)} ألف';
    } else {
      return format(cents);
    }
  }
}