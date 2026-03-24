import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/glass_theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../providers/card_providers.dart';
import '../models/credit_card_model.dart';
import '../widgets/glass_credit_card.dart';
import 'ai_comparison_screen.dart';
import 'upgrade_screen.dart';
import 'add_card_screen.dart';

/// Home Screen with Floating 3D Glass Cards
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> with TickerProviderStateMixin {
  late PageController _cardPageController;
  int _currentCardIndex = 0;
  double _cardRotationX = 0;
  double _cardRotationY = 0;
  
  @override
  void initState() {
    super.initState();
    _cardPageController = PageController(viewportFraction: 0.88, initialPage: 0);
  }
  
  @override
  void dispose() {
    _cardPageController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cards = ref.watch(userCardsProvider);
    final totalBalance = ref.watch(totalBalanceProvider);
    final totalLimit = ref.watch(totalCreditLimitProvider);
    final totalAvailable = ref.watch(totalAvailableCreditProvider);
    final subscription = ref.watch(subscriptionProvider);
    
    return CupertinoPageScaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      child: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _buildHeader(l10n, subscription)),
                SliverToBoxAdapter(child: _buildTotalBalanceSection(l10n, totalBalance, totalLimit, totalAvailable)),
                SliverToBoxAdapter(child: _buildCardsSection(l10n, cards)),
                SliverToBoxAdapter(child: _buildPageIndicator(cards)),
                SliverToBoxAdapter(child: _buildQuickActions(l10n)),
                if (cards.any((c) => c.isHighUtilization || c.isDueSoon || c.isMinPaymentTrap))
                  SliverToBoxAdapter(child: _buildAlertsSection(l10n, cards)),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildBackground() {
    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [const Color(0xFFF5F5F7), Theme.of(context).scaffoldBackgroundColor],
          ),
        ),
      ),
    );
  }
  
  Widget _buildHeader(AppLocalizations l10n, SubscriptionStatus subscription) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(GlassTheme.spaceL, GlassTheme.spaceM, GlassTheme.spaceL, GlassTheme.spaceS),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.appName, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1C1C1E), letterSpacing: -0.5)),
              Text(l10n.appTagline, style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
            ],
          ),
          if (subscription == SubscriptionStatus.free)
            GestureDetector(
              onTap: () => _showUpgradeScreen(context),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: GlassTheme.spaceM, vertical: GlassTheme.spaceXS),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [GlassTheme.primaryBlue, Color(0xFF5856D6)]),
                  borderRadius: BorderRadius.circular(GlassTheme.radiusXL),
                  boxShadow: [BoxShadow(color: GlassTheme.primaryBlue.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(CupertinoIcons.sparkles, color: Colors.white, size: 16),
                    SizedBox(width: 6),
                    Text('Pro', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: GlassTheme.spaceM, vertical: GlassTheme.spaceXS),
              decoration: BoxDecoration(
                color: GlassTheme.primaryOrange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(GlassTheme.radiusXL),
                border: Border.all(color: GlassTheme.primaryOrange.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(CupertinoIcons.checkmark_seal_fill, color: GlassTheme.primaryOrange, size: 16),
                  const SizedBox(width: 6),
                  Text('Pro Active', style: TextStyle(color: GlassTheme.primaryOrange, fontSize: 13, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
        ],
      ),
    );
  }
  
  Widget _buildTotalBalanceSection(AppLocalizations l10n, double totalBalance, double totalLimit, double totalAvailable) {
    final utilization = totalLimit > 0 ? (totalBalance / totalLimit) * 100 : 0.0;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: GlassTheme.spaceL),
      child: GlassContainer(
        blur: 30,
        opacity: 0.15,
        borderRadius: GlassTheme.radiusXXL,
        padding: const EdgeInsets.all(GlassTheme.spaceL),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(GlassTheme.spaceXS),
                  decoration: BoxDecoration(color: GlassTheme.primaryBlue.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(GlassTheme.radiusS)),
                  child: Icon(CupertinoIcons.creditcard_fill, color: GlassTheme.primaryBlue, size: 18),
                ),
                const SizedBox(width: GlassTheme.spaceS),
                Text(l10n.totalBalance, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey.shade600)),
              ],
            ),
            const SizedBox(height: GlassTheme.spaceM),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(totalBalance.toStringAsFixed(0), style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: Color(0xFF1C1C1E), letterSpacing: -1)),
                const SizedBox(width: GlassTheme.spaceXS),
                Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(l10n.sar, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.grey.shade600))),
              ],
            ),
            const SizedBox(height: GlassTheme.spaceL),
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${l10n.creditLimit}: ${totalLimit.toStringAsFixed(0)} ${l10n.sar}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    Text('${utilization.toStringAsFixed(1)}% ${l10n.used}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: utilization > 50 ? GlassTheme.primaryOrange : GlassTheme.primaryGreen)),
                  ],
                ),
                const SizedBox(height: GlassTheme.spaceXS),
                ClipRRect(
                  borderRadius: BorderRadius.circular(GlassTheme.radiusS),
                  child: LinearProgressIndicator(
                    value: utilization / 100,
                    minHeight: 8,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation(utilization > 50 ? GlassTheme.primaryOrange : GlassTheme.primaryGreen),
                  ),
                ),
              ],
            ),
            const SizedBox(height: GlassTheme.spaceM),
            Row(
              children: [
                Expanded(child: _buildStatItem(l10n.available, '${totalAvailable.toStringAsFixed(0)} ${l10n.sar}', GlassTheme.primaryGreen)),
                Container(width: 1, height: 40, color: Colors.grey.shade200),
                Expanded(child: _buildStatItem(l10n.used, '${totalBalance.toStringAsFixed(0)} ${l10n.sar}', GlassTheme.primaryOrange)),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
      ],
    );
  }
  
  Widget _buildCardsSection(AppLocalizations l10n, List<CreditCardModel> cards) {
    if (cards.isEmpty) return _buildEmptyCardsState(l10n);
    
    return Container(
      height: 280,
      margin: const EdgeInsets.only(top: GlassTheme.spaceXL),
      child: PageView.builder(
        controller: _cardPageController,
        onPageChanged: (index) => setState(() => _currentCardIndex = index),
        itemCount: cards.length,
        itemBuilder: (context, index) {
          return AnimatedBuilder(
            animation: _cardPageController,
            builder: (context, child) {
              double value = 0;
              if (_cardPageController.position.haveDimensions) {
                value = index - (_cardPageController.page ?? 0);
                value = (1 - (value.abs() * 0.3)).clamp(0.0, 1.0);
              }
              return AnimatedScale(
                scale: value.clamp(0.85, 1.0),
                duration: const Duration(milliseconds: 200),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: value.clamp(0.5, 1.0),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: GlassTheme.spaceS),
                    child: GestureDetector(
                      onPanUpdate: (details) {
                        setState(() {
                          _cardRotationY += details.delta.dx * 0.01;
                          _cardRotationX -= details.delta.dy * 0.01;
                        });
                      },
                      onPanEnd: (details) => setState(() { _cardRotationX = 0; _cardRotationY = 0; }),
                      child: GlassCreditCard(
                        card: cards[index],
                        isSelected: _currentCardIndex == index,
                        rotationX: _cardRotationX,
                        rotationY: _cardRotationY,
                        onTap: () => _showCardDetails(cards[index]),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
  
  Widget _buildEmptyCardsState(AppLocalizations l10n) {
    return Container(
      height: 200,
      margin: const EdgeInsets.all(GlassTheme.spaceL),
      child: GlassContainer(
        blur: 20,
        opacity: 0.1,
        borderRadius: GlassTheme.radiusXL,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(CupertinoIcons.creditcard, size: 48, color: Colors.grey.shade400),
              const SizedBox(height: GlassTheme.spaceM),
              Text(l10n.addNewCard, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey.shade600)),
              const SizedBox(height: GlassTheme.spaceXS),
              Text(l10n.cardsRemaining, style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildPageIndicator(List<CreditCardModel> cards) {
    if (cards.length <= 1) return const SizedBox(height: GlassTheme.spaceL);
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: GlassTheme.spaceM),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          cards.length,
          (index) => AnimatedContainer(
            duration: GlassTheme.animFast,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: _currentCardIndex == index ? 24 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: _currentCardIndex == index ? GlassTheme.primaryBlue : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildQuickActions(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: GlassTheme.spaceL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('إجراءات سريعة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF1C1C1E))),
          const SizedBox(height: GlassTheme.spaceM),
          Row(
            children: [
              Expanded(child: _buildActionButton(CupertinoIcons.arrow_up_arrow_down, 'مقارنة البطاقات', GlassTheme.primaryPurple, () => _navigateToCompare())),
              const SizedBox(width: GlassTheme.spaceM),
              Expanded(child: _buildActionButton(CupertinoIcons.add_circled_solid, 'إضافة بطاقة', GlassTheme.primaryGreen, () => _showAddCardSheet())),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildActionButton(IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: GlassContainer(
        blur: 15,
        opacity: 0.1,
        borderRadius: GlassTheme.radiusL,
        padding: const EdgeInsets.all(GlassTheme.spaceM),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: GlassTheme.spaceXS),
            Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
          ],
        ),
      ),
    );
  }
  
  Widget _buildAlertsSection(AppLocalizations l10n, List<CreditCardModel> cards) {
    final alertCards = cards.where((c) => c.isHighUtilization || c.isDueSoon || c.isMinPaymentTrap).toList();
    
    return Container(
      margin: const EdgeInsets.all(GlassTheme.spaceL),
      child: GlassContainer(
        blur: 20,
        opacity: 0.15,
        borderRadius: GlassTheme.radiusL,
        borderColor: GlassTheme.primaryOrange.withValues(alpha: 0.3),
        padding: const EdgeInsets.all(GlassTheme.spaceM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(GlassTheme.spaceXS),
                  decoration: BoxDecoration(color: GlassTheme.primaryOrange.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(GlassTheme.radiusS)),
                  child: Icon(CupertinoIcons.exclamationmark_triangle_fill, color: GlassTheme.primaryOrange, size: 18),
                ),
                const SizedBox(width: GlassTheme.spaceS),
                const Text('تنبيهات مهمة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF1C1C1E))),
              ],
            ),
            const SizedBox(height: GlassTheme.spaceM),
            ...alertCards.map((card) => _buildAlertItem(card)),
          ],
        ),
      ),
    );
  }
  
  Widget _buildAlertItem(CreditCardModel card) {
    String message;
    IconData icon;
    
    if (card.isMinPaymentTrap) {
      message = 'فخ الدفع الأدنى: ستدفع ${card.minPaymentTotalInterest.toStringAsFixed(0)} ريال فوائد!';
      icon = Icons.warning_rounded;
    } else if (card.isDueSoon) {
      message = 'فاتورة ${card.bankName} مستحقة خلال ${card.daysUntilDue} يوم';
      icon = CupertinoIcons.clock_fill;
    } else if (card.isHighUtilization) {
      message = 'استهلاك عالي في ${card.bankName}: ${card.utilizationPercent.toStringAsFixed(0)}%';
      icon = CupertinoIcons.chart_bar_fill;
    } else {
      return const SizedBox.shrink();
    }
    
    return Padding(
      padding: const EdgeInsets.only(bottom: GlassTheme.spaceXS),
      child: Row(
        children: [
          Icon(icon, color: GlassTheme.primaryOrange, size: 16),
          const SizedBox(width: GlassTheme.spaceS),
          Expanded(child: Text(message, style: const TextStyle(fontSize: 13, color: Color(0xFF1C1C1E)))),
        ],
      ),
    );
  }
  
  void _showCardDetails(CreditCardModel card) {}
  
  void _navigateToCompare() {
    Navigator.of(context).push(
      CupertinoPageRoute(
        builder: (_) => const AIComparisonScreen(),
      ),
    );
  }
  
  void _showAddCardSheet() {
    final cards = ref.read(userCardsProvider);
    final subscription = ref.read(subscriptionProvider);
    
    // Free users limited to 3 cards
    if (subscription == SubscriptionStatus.free && cards.length >= 3) {
      _showUpgradeScreen(context);
      return;
    }
    
    // Show add card screen
    Navigator.of(context).push(
      CupertinoPageRoute(
        fullscreenDialog: true,
        builder: (_) => const AddCardScreen(),
      ),
    );
  }
  
  void _showUpgradeScreen(BuildContext context) {
    Navigator.of(context).push(
      CupertinoPageRoute(
        fullscreenDialog: true,
        builder: (_) => const UpgradeScreen(),
      ),
    );
  }
}
