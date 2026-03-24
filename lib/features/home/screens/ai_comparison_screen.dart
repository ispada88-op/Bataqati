import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:ui';
import '../models/credit_card_model.dart';
import '../../../core/theme/glass_theme.dart';
import '../providers/card_providers.dart';
import 'upgrade_screen.dart';

/// AI Card Comparison Engine - الشاشة الذكية الأساسية
class AIComparisonScreen extends ConsumerStatefulWidget {
  const AIComparisonScreen({super.key});

  @override
  ConsumerState<AIComparisonScreen> createState() => _AIComparisonScreenState();
}

class _AIComparisonScreenState extends ConsumerState<AIComparisonScreen>
    with TickerProviderStateMixin {
  final Set<String> _selectedCardIds = {};
  late AnimationController _headerAnimController;
  late AnimationController _cardsAnimController;
  late AnimationController _resultsAnimController;
  late Animation<double> _headerFade;
  late Animation<double> _headerSlide;
  late Animation<double> _cardsFade;
  late Animation<double> _resultsFade;
  late Animation<double> _resultsSlide;
  String? _recommendedCardId;
  Map<String, dynamic>? _analysis;
  bool _showResults = false;
  bool _isAnalyzing = false;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _headerAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _headerFade = CurvedAnimation(
      parent: _headerAnimController,
      curve: Curves.easeOut,
    );
    _headerSlide = Tween<double>(begin: -30, end: 0).animate(
      CurvedAnimation(parent: _headerAnimController, curve: Curves.easeOutCubic),
    );

    _cardsAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _cardsFade = CurvedAnimation(
      parent: _cardsAnimController,
      curve: Curves.easeOut,
    );

    _resultsAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _resultsFade = CurvedAnimation(
      parent: _resultsAnimController,
      curve: Curves.easeOut,
    );
    _resultsSlide = Tween<double>(begin: 50, end: 0).animate(
      CurvedAnimation(parent: _resultsAnimController, curve: Curves.easeOutCubic),
    );

    _headerAnimController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      _cardsAnimController.forward();
    });
  }

  @override
  void dispose() {
    _headerAnimController.dispose();
    _cardsAnimController.dispose();
    _resultsAnimController.dispose();
    super.dispose();
  }

  void _toggleCardSelection(String cardId) {
    final isPro = ref.read(subscriptionProvider) == SubscriptionStatus.pro;
    
    setState(() {
      if (_selectedCardIds.contains(cardId)) {
        _selectedCardIds.remove(cardId);
      } else {
        if (!isPro && _selectedCardIds.length >= 2) {
          _showProDialog();
          return;
        }
        _selectedCardIds.add(cardId);
      }
      _recommendedCardId = null;
      _analysis = null;
      _showResults = false;
    });
  }

  Future<void> _runAnalysis() async {
    if (_selectedCardIds.length < 2) return;

    setState(() {
      _isAnalyzing = true;
      _showResults = false;
    });

    // Simulate AI processing delay for better UX
    await Future.delayed(const Duration(milliseconds: 1500));

    final cards = ref.read(userCardsProvider);
    final selectedCards = cards.where((c) => _selectedCardIds.contains(c.id)).toList();

    setState(() {
      _analysis = _analyzeCards(selectedCards);
      _recommendedCardId = _analysis!['recommendedId'];
      _isAnalyzing = false;
      _showResults = true;
    });

    _resultsAnimController.forward(from: 0);
  }

  Map<String, dynamic> _analyzeCards(List<CreditCardModel> cards) {
    double maxScore = 0;
    String? recommendedId;
    List<Map<String, dynamic>> insights = [];
    Map<String, Map<String, dynamic>> rewards = {};
    List<Map<String, dynamic>> detailedComparison = [];

    for (final card in cards) {
      double score = 0;
      
      // Credit limit score (up to 25 points)
      score += (card.creditLimit / 100000).clamp(0, 1) * 25;
      
      // Low utilization bonus (up to 25 points)
      if (card.utilizationPercent < 30) {
        score += 25;
        insights.add({
          'icon': CupertinoIcons.checkmark_shield_fill,
          'text': '${card.cardName}: نسبة استهلاك ممتازة ${card.utilizationPercent.toStringAsFixed(0)}%',
          'type': 'positive'
        });
      } else if (card.utilizationPercent > 70) {
        score -= 20;
        insights.add({
          'icon': CupertinoIcons.exclamationmark_triangle_fill,
          'text': '${card.cardName}: نسبة استهلاك عالية ${card.utilizationPercent.toStringAsFixed(0)}%',
          'type': 'warning'
        });
      }
      
      // Due date score (up to 20 points)
      if (card.daysUntilDue > 10) {
        score += 20;
        insights.add({
          'icon': CupertinoIcons.calendar,
          'text': '${card.cardName}: متبقي ${card.daysUntilDue} يوم للاستحقاق',
          'type': 'positive'
        });
      } else if (card.daysUntilDue < 3) {
        score -= 15;
        insights.add({
          'icon': CupertinoIcons.clock_fill,
          'text': '${card.cardName}: مستحقة قريباً خلال ${card.daysUntilDue} يوم!',
          'type': 'warning'
        });
      }
      
      // Min payment trap detection (-35 points)
      if (card.isMinPaymentTrap) {
        score -= 35;
        insights.add({
          'icon': CupertinoIcons.exclamationmark_octagon_fill,
          'text': '${card.cardName}: فخ الدفع الأدنى - ستدفع فوائد مرتفعة!',
          'type': 'danger'
        });
      } else {
        insights.add({
          'icon': CupertinoIcons.checkmark_circle_fill,
          'text': '${card.cardName}: لا يوجد فخ فوائد',
          'type': 'positive'
        });
      }

      // Cashback & Rewards analysis
      final cashback = _estimateCashback(card);
      final points = _estimatePoints(card);
      final annualFee = _estimateAnnualFee(card);
      
      rewards[card.id] = {
        'cashback': cashback,
        'points': points,
        'annualFee': annualFee,
      };

      // Add to detailed comparison
      detailedComparison.add({
        'cardId': card.id,
        'cardName': card.cardName,
        'bankName': card.bankName,
        'cashback': cashback,
        'points': points,
        'annualFee': annualFee,
        'interestRate': card.interestRate * 100,
        'score': score,
        'utilization': card.utilizationPercent,
        'daysUntilDue': card.daysUntilDue,
      });

      if (score > maxScore) {
        maxScore = score;
        recommendedId = card.id;
      }
    }

    // Sort insights by priority
    insights.sort((a, b) {
      const order = {'danger': 0, 'warning': 1, 'positive': 2};
      return order[a['type']]!.compareTo(order[b['type']]!);
    });

    return {
      'recommendedId': recommendedId,
      'score': maxScore,
      'insights': insights,
      'rewards': rewards,
      'detailedComparison': detailedComparison,
    };
  }

  double _estimateCashback(CreditCardModel card) {
    if (card.network == 'AMEX') return 2.5;
    if (card.cardName.toLowerCase().contains('infinite')) return 2.2;
    if (card.cardName.toLowerCase().contains('platinum')) return 2.0;
    if (card.cardName.toLowerCase().contains('signature')) return 1.8;
    if (card.cardName.toLowerCase().contains('gold')) return 1.5;
    return 1.0;
  }

  double _estimatePoints(CreditCardModel card) {
    if (card.network == 'AMEX') return 4.0;
    if (card.cardName.toLowerCase().contains('infinite')) return 3.5;
    if (card.cardName.toLowerCase().contains('signature')) return 3.0;
    if (card.cardName.toLowerCase().contains('platinum')) return 3.0;
    return 2.0;
  }

  double _estimateAnnualFee(CreditCardModel card) {
    if (card.isPremium) return 0;
    if (card.cardName.toLowerCase().contains('infinite')) return 500;
    if (card.cardName.toLowerCase().contains('signature')) return 400;
    if (card.cardName.toLowerCase().contains('platinum')) return 300;
    if (card.cardName.toLowerCase().contains('gold')) return 200;
    return 100;
  }

  void _showProDialog() {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Color(0xFF1C1C1E),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              const Icon(CupertinoIcons.sparkles, 
                color: GlassTheme.primaryBlue, size: 48),
              const SizedBox(height: 12),
              const Text('ترقية إلى Pro',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('قارن بطاقات غير محدودة مع ذكاء اصطناعي متقدم',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      CupertinoPageRoute(fullscreenDialog: true, 
                        builder: (_) => const UpgradeScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: GlassTheme.primaryBlue,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('ترقية الآن - 5.99 ر.س/شهر',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('ليس الآن',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.5))),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cards = ref.watch(userCardsProvider);
    final isPro = ref.watch(subscriptionProvider) == SubscriptionStatus.pro;

    return Scaffold(
      backgroundColor: GlassTheme.scaffoldDark,
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildAppBar(isPro),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(GlassTheme.spaceM),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedBuilder(
                          animation: _headerAnimController,
                          builder: (context, child) {
                            return Transform.translate(
                              offset: Offset(0, _headerSlide.value),
                              child: Opacity(opacity: _headerFade.value, child: child),
                            );
                          },
                          child: _buildHeaderSection(),
                        ),
                        const SizedBox(height: GlassTheme.spaceL),
                        AnimatedBuilder(
                          animation: _cardsAnimController,
                          builder: (context, child) {
                            return Opacity(opacity: _cardsFade.value, child: child);
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildCardsSection(cards),
                              const SizedBox(height: GlassTheme.spaceL),
                              _buildCompareButton(isPro),
                            ],
                          ),
                        ),
                        if (_showResults && _analysis != null) ...[
                          const SizedBox(height: GlassTheme.spaceL),
                          AnimatedBuilder(
                            animation: _resultsAnimController,
                            builder: (context, child) {
                              return Transform.translate(
                                offset: Offset(0, _resultsSlide.value),
                                child: Opacity(opacity: _resultsFade.value, child: child),
                              );
                            },
                            child: _buildResultsSection(cards),
                          ),
                        ],
                        const SizedBox(height: GlassTheme.spaceXL),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_isAnalyzing) _buildLoadingOverlay(),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A0A0F), Color(0xFF1A1A2E), Color(0xFF16213E)],
        ),
      ),
    );
  }

  Widget _buildAppBar(bool isPro) {
    return SliverAppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      floating: true,
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ),
        ),
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: GlassTheme.primaryBlue.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(CupertinoIcons.sparkles, color: GlassTheme.primaryBlue, size: 18),
          ),
          const SizedBox(width: 8),
          const Text(
            'مقارنة البطاقات',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ],
      ),
      centerTitle: true,
      actions: [
        if (!isPro)
          Padding(
            padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
            child: GestureDetector(
              onTap: () => Navigator.push(
                context,
                CupertinoPageRoute(fullscreenDialog: true, 
                  builder: (_) => const UpgradeScreen()),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [GlassTheme.primaryBlue, GlassTheme.primaryPurple],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(CupertinoIcons.sparkles, color: Colors.white, size: 14),
                    SizedBox(width: 4),
                    Text('Pro', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.all(GlassTheme.spaceL),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            GlassTheme.primaryBlue.withValues(alpha: 0.3),
            GlassTheme.primaryPurple.withValues(alpha: 0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(GlassTheme.radiusXL),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: GlassTheme.primaryBlue.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(CupertinoIcons.lightbulb_fill, color: Colors.white, size: 32),
          ),
          const SizedBox(height: 12),
          const Text('محرك المقارنة الذكي',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
            'اختر بطاقتين أو أكثر للحصول على توصية مخصصة حسب نمط إنفاقك',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCardsSection(List<CreditCardModel> cards) {
    if (cards.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 20,
              decoration: BoxDecoration(
                color: GlassTheme.primaryBlue,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'البطاقات المتاحة (${cards.length})',
              style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            Text(
              '${_selectedCardIds.length} مختارة',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...cards.asMap().entries.map((entry) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _buildSelectableCard(entry.value),
          );
        }),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(GlassTheme.spaceL),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(GlassTheme.radiusL),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Icon(CupertinoIcons.creditcard, color: Colors.white.withValues(alpha: 0.3), size: 48),
          const SizedBox(height: 12),
          Text(
            'لا توجد بطاقات',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(
            'أضف بطاقات للمقارنة',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectableCard(CreditCardModel card) {
    final isSelected = _selectedCardIds.contains(card.id);
    final isRecommended = _recommendedCardId == card.id;

    return GestureDetector(
      onTap: () => _toggleCardSelection(card.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected 
            ? GlassTheme.primaryBlue.withValues(alpha: 0.2)
            : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(GlassTheme.radiusM),
          border: Border.all(
            color: isRecommended 
              ? GlassTheme.primaryGreen
              : isSelected 
                ? GlassTheme.primaryBlue
                : Colors.white.withValues(alpha: 0.1),
            width: isRecommended || isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
            ? [
                BoxShadow(
                  color: (isRecommended ? GlassTheme.primaryGreen : GlassTheme.primaryBlue).withValues(alpha: 0.3),
                  blurRadius: 16,
                  spreadRadius: 0,
                ),
              ]
            : null,
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? GlassTheme.primaryBlue : Colors.transparent,
                border: Border.all(
                  color: isSelected ? GlassTheme.primaryBlue : Colors.white54,
                  width: 2,
                ),
              ),
              child: isSelected 
                ? const Icon(CupertinoIcons.checkmark, color: Colors.white, size: 16)
                : null,
            ),
            const SizedBox(width: 12),
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [card.cardColor, card.cardColor.withValues(alpha: 0.7)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(CupertinoIcons.creditcard_fill, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    card.cardName,
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${card.bankName} • •••• ${card.cardLast4}',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${card.statementBalance.toStringAsFixed(0)}',
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  'SAR',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 10),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompareButton(bool isPro) {
    final canCompare = _selectedCardIds.length >= 2;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(GlassTheme.radiusM),
        gradient: canCompare
          ? const LinearGradient(
              colors: [GlassTheme.primaryBlue, GlassTheme.primaryPurple],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )
          : null,
        color: canCompare ? null : Colors.white.withValues(alpha: 0.1),
        boxShadow: canCompare
          ? [
              BoxShadow(
                color: GlassTheme.primaryBlue.withValues(alpha: 0.4),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ]
          : null,
      ),
      child: ElevatedButton(
        onPressed: canCompare && !_isAnalyzing ? _runAnalysis : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(GlassTheme.radiusM),
          ),
          disabledBackgroundColor: Colors.transparent,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              CupertinoIcons.sparkles,
              color: canCompare ? Colors.white : Colors.white38,
              size: 22,
            ),
            const SizedBox(width: 10),
            Text(
              canCompare ? 'قارن الآن بالذكاء الاصطناعي' : 'اختر بطاقتين للمقارنة${!isPro ? ' (الحد المجاني)' : ''}',
              style: TextStyle(
                color: canCompare ? Colors.white : Colors.white38,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 48,
                height: 48,
                child: CircularProgressIndicator(
                  color: GlassTheme.primaryBlue,
                  strokeWidth: 3,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'جاري التحليل...',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                'الذكاء الاصطناعي يفحص بطاقاتك',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultsSection(List<CreditCardModel> cards) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRecommendationBanner(cards),
        const SizedBox(height: 16),
        _buildComparisonTable(),
        const SizedBox(height: 16),
        _buildInsightsCard(),
        const SizedBox(height: 16),
        _buildRewardsCard(cards),
      ],
    );
  }

  Widget _buildRecommendationBanner(List<CreditCardModel> cards) {
    if (_recommendedCardId == null) return const SizedBox();
    
    final recommendedCard = cards.firstWhere((c) => c.id == _recommendedCardId);
    final confidence = ((_analysis!['score'] as double) / 100 * 100).clamp(65.0, 95.0);

    return Container(
      padding: const EdgeInsets.all(GlassTheme.spaceL),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            GlassTheme.primaryGreen.withValues(alpha: 0.3),
            GlassTheme.primaryBlue.withValues(alpha: 0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(GlassTheme.radiusXL),
        border: Border.all(color: GlassTheme.primaryGreen.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: GlassTheme.primaryGreen.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(CupertinoIcons.checkmark_seal_fill, color: GlassTheme.primaryGreen, size: 36),
          ),
          const SizedBox(height: 12),
          Text(
            'التوصية: ${recommendedCard.cardName}',
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: GlassTheme.primaryGreen,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'أنسب لك بنسبة ${confidence.toStringAsFixed(0)}%',
              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _generateRecommendationReason(recommendedCard),
            style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                // Action for using this card
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: GlassTheme.primaryGreen,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(CupertinoIcons.checkmark_circle, color: Colors.white),
              label: const Text('استخدم هذه البطاقة الآن',
                style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  String _generateRecommendationReason(CreditCardModel card) {
    final reasons = <String>[];
    
    if (card.utilizationPercent < 30) {
      reasons.add('نسبة استهلاك منخفضة');
    }
    if (card.daysUntilDue > 10) {
      reasons.add('وقت كافٍ للسداد');
    }
    if (card.cashBackRate >= 0.02) {
      reasons.add('استرداد نقدي ${card.cashBackRate * 100}%');
    }
    if (!card.isMinPaymentTrap) {
      reasons.add('بدون فخ فوائد');
    }
    
    return reasons.isNotEmpty 
      ? 'لأنها تقدم: ${reasons.join(' + ')}'
      : 'أفضل قيمة شاملة';
  }

  Widget _buildComparisonTable() {
    final comparison = _analysis!['detailedComparison'] as List<Map<String, dynamic>>;
    
    return Container(
      padding: const EdgeInsets.all(GlassTheme.spaceM),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(GlassTheme.radiusXL),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(CupertinoIcons.table, color: GlassTheme.primaryBlue, size: 20),
              SizedBox(width: 8),
              Text('جدول المقارنة التفصيلي',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(GlassTheme.primaryBlue.withValues(alpha: 0.15)),
              dataRowColor: WidgetStateProperty.resolveWith((states) {
                return Colors.white.withValues(alpha: 0.03);
              }),
              headingTextStyle: const TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              dataTextStyle: const TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
              columns: const [
                DataColumn(label: Text('البطاقة')),
                DataColumn(label: Text('كاش باك'), numeric: true),
                DataColumn(label: Text('نقاط'), numeric: true),
                DataColumn(label: Text('رسوم'), numeric: true),
                DataColumn(label: Text('فوائد'), numeric: true),
                DataColumn(label: Text('الاستخدام'), numeric: true),
              ],
              rows: comparison.map((row) {
                final isRecommended = row['cardId'] == _recommendedCardId;
                return DataRow(
                  color: isRecommended 
                    ? WidgetStateProperty.all(GlassTheme.primaryGreen.withValues(alpha: 0.15))
                    : null,
                  cells: [
                    DataCell(Text(
                      row['cardName'],
                      style: TextStyle(
                        color: isRecommended ? GlassTheme.primaryGreen : Colors.white,
                        fontWeight: isRecommended ? FontWeight.bold : FontWeight.normal,
                      ),
                    )),
                    DataCell(Text(
                      '${row['cashback']}%',
                      style: const TextStyle(color: GlassTheme.primaryGreen, fontWeight: FontWeight.w600),
                    )),
                    DataCell(Text(
                      '${row['points']}x',
                      style: const TextStyle(color: GlassTheme.primaryPurple),
                    )),
                    DataCell(Text(
                      '${row['annualFee'].toStringAsFixed(0)} ر.س',
                      style: TextStyle(
                        color: (row['annualFee'] as double) == 0 ? GlassTheme.primaryGreen : Colors.white,
                      ),
                    )),
                    DataCell(Text(
                      '${(row['interestRate'] as double).toStringAsFixed(1)}%',
                      style: TextStyle(
                        color: (row['interestRate'] as double) < 23 ? GlassTheme.primaryGreen : GlassTheme.primaryOrange,
                      ),
                    )),
                    DataCell(Text(
                      '${(row['utilization'] as double).toStringAsFixed(0)}%',
                      style: TextStyle(
                        color: (row['utilization'] as double) < 50 ? GlassTheme.primaryGreen : GlassTheme.primaryOrange,
                      ),
                    )),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightsCard() {
    return Container(
      padding: const EdgeInsets.all(GlassTheme.spaceM),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(GlassTheme.radiusXL),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(CupertinoIcons.lightbulb, color: GlassTheme.primaryOrange, size: 20),
              SizedBox(width: 8),
              Text('رؤى ومعلومات مهمة',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          ..._analysis!['insights'].asMap().entries.map<Widget>((entry) {
            final insight = entry.value;
            IconData icon;
            Color color;
            
            switch (insight['type']) {
              case 'danger':
                icon = CupertinoIcons.exclamationmark_octagon_fill;
                color = GlassTheme.primaryRed;
                break;
              case 'warning':
                icon = CupertinoIcons.exclamationmark_triangle_fill;
                color = GlassTheme.primaryOrange;
                break;
              default:
                icon = CupertinoIcons.checkmark_circle_fill;
                color = GlassTheme.primaryGreen;
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, color: color, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      insight['text'],
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 13),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildRewardsCard(List<CreditCardModel> cards) {
    return Container(
      padding: const EdgeInsets.all(GlassTheme.spaceM),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(GlassTheme.radiusXL),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(CupertinoIcons.gift_fill, color: GlassTheme.primaryPurple, size: 20),
              SizedBox(width: 8),
              Text('تقدير المكافآت الشهرية',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'بناءً على إنفاق 5,000 ر.س شهرياً',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 11),
          ),
          const SizedBox(height: 16),
          Row(
            children: _selectedCardIds.map((id) {
              final card = cards.firstWhere((c) => c.id == id);
              final rewards = _analysis!['rewards'][id];
              final isRecommended = _recommendedCardId == id;
              final monthlyCashback = (5000 * (rewards['cashback'] as double) / 100);

              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: id != _selectedCardIds.first ? 8 : 0),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isRecommended 
                      ? GlassTheme.primaryGreen.withValues(alpha: 0.15)
                      : Colors.white.withValues(alpha: 0.03),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isRecommended ? GlassTheme.primaryGreen : Colors.white12,
                      width: isRecommended ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      if (isRecommended) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: GlassTheme.primaryGreen,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text('الأفضل',
                            style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(height: 8),
                      ],
                      Text(
                        card.cardName,
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${monthlyCashback.toStringAsFixed(0)} ر.س',
                        style: const TextStyle(color: GlassTheme.primaryGreen, fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'كاش باك شهري',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 9),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildRewardBadge(
                            '${rewards['cashback']}%',
                            'CB',
                            GlassTheme.primaryGreen,
                          ),
                          const SizedBox(width: 6),
                          _buildRewardBadge(
                            '${rewards['points']}x',
                            'Pts',
                            GlassTheme.primaryPurple,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildRewardBadge(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
          ),
          Text(
            label,
            style: TextStyle(color: color.withValues(alpha: 0.7), fontSize: 7),
          ),
        ],
      ),
    );
  }
}
