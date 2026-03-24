import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/glass_theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../providers/card_providers.dart';

/// Pro Upgrade Screen with Apple Style
class UpgradeScreen extends ConsumerStatefulWidget {
  const UpgradeScreen({super.key});
  
  @override
  ConsumerState<UpgradeScreen> createState() => _UpgradeScreenState();
}

class _UpgradeScreenState extends ConsumerState<UpgradeScreen>
    with TickerProviderStateMixin {
  late AnimationController _heroAnimController;
  late AnimationController _featuresAnimController;
  late Animation<double> _heroScaleAnimation;
  late Animation<double> _heroGlowAnimation;
  late Animation<double> _featuresSlideAnimation;
  int _selectedPlan = 1;
  
  @override
  void initState() {
    super.initState();
    
    _heroAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    
    _heroScaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _heroAnimController, curve: Curves.easeInOut),
    );
    
    _heroGlowAnimation = Tween<double>(begin: 0.3, end: 0.6).animate(
      CurvedAnimation(parent: _heroAnimController, curve: Curves.easeInOut),
    );
    
    _featuresAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    
    _featuresSlideAnimation = Tween<double>(begin: 50, end: 0).animate(
      CurvedAnimation(parent: _featuresAnimController, curve: Curves.easeOut),
    );
  }
  
  @override
  void dispose() {
    _heroAnimController.dispose();
    _featuresAnimController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final subscription = ref.watch(subscriptionProvider);
    
    return CupertinoPageScaffold(
      backgroundColor: const Color(0xFF000000),
      child: Stack(
        children: [
          _buildAnimatedBackground(),
          SafeArea(
            child: subscription == SubscriptionStatus.pro
              ? _buildProActiveContent(l10n)
              : _buildUpgradeContent(l10n),
          ),
          Positioned(
            top: 60,
            right: GlassTheme.spaceL,
            child: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => Navigator.pop(context),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(CupertinoIcons.xmark, color: Colors.white, size: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildAnimatedBackground() {
    return AnimatedBuilder(
      animation: _heroAnimController,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 1.5,
              colors: [
                GlassTheme.primaryBlue.withValues(alpha: 0.3 * _heroGlowAnimation.value),
                GlassTheme.primaryPurple.withValues(alpha: 0.2 * _heroGlowAnimation.value),
                Colors.transparent,
              ],
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildProActiveContent(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [GlassTheme.primaryOrange, Color(0xFFFF9500)],
              ),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: GlassTheme.primaryOrange.withValues(alpha: 0.5),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: const Icon(CupertinoIcons.checkmark_seal_fill, color: Colors.white, size: 50),
          ),
          const SizedBox(height: GlassTheme.spaceXL),
          const Text(
            'Pro Active',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: GlassTheme.spaceS),
          Text(
            'استمتع بكل ميزات Pro',
            style: TextStyle(fontSize: 16, color: Colors.white.withValues(alpha: 0.7)),
          ),
          const SizedBox(height: GlassTheme.spaceXXL),
          CupertinoButton(
            color: GlassTheme.primaryOrange,
            borderRadius: BorderRadius.circular(GlassTheme.radiusXL),
            onPressed: () => Navigator.pop(context),
            child: const Text('العودة للتطبيق', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
  
  Widget _buildUpgradeContent(AppLocalizations l10n) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: _buildHeroSection(l10n)),
        SliverToBoxAdapter(child: _buildPlanSelector(l10n)),
        SliverToBoxAdapter(
          child: Transform.translate(offset: Offset(0, _featuresSlideAnimation.value), child: _buildFeaturesList(l10n)),
        ),
        SliverToBoxAdapter(child: _buildUpgradeButton(l10n)),
        const SliverToBoxAdapter(child: SizedBox(height: 50)),
      ],
    );
  }
  
  Widget _buildHeroSection(AppLocalizations l10n) {
    return AnimatedBuilder(
      animation: _heroAnimController,
      builder: (context, child) {
        return Transform.scale(
          scale: _heroScaleAnimation.value,
          child: Container(
            padding: const EdgeInsets.fromLTRB(GlassTheme.spaceL, GlassTheme.spaceXXL, GlassTheme.spaceL, GlassTheme.spaceXL),
            child: Column(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF5856D6), GlassTheme.primaryBlue, GlassTheme.primaryPurple],
                    ),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(color: GlassTheme.primaryBlue.withValues(alpha: 0.5), blurRadius: 30, offset: const Offset(0, 10)),
                    ],
                  ),
                  child: const Icon(CupertinoIcons.sparkles, color: Colors.white, size: 50),
                ),
                const SizedBox(height: GlassTheme.spaceL),
                const Text('ترقية إلى Pro', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: -0.5)),
                const SizedBox(height: GlassTheme.spaceS),
                Text(l10n.upgradeSubtitle, style: TextStyle(fontSize: 16, color: Colors.white.withValues(alpha: 0.7)), textAlign: TextAlign.center),
                Container(
                  margin: const EdgeInsets.only(top: GlassTheme.spaceM),
                  padding: const EdgeInsets.symmetric(horizontal: GlassTheme.spaceM, vertical: GlassTheme.spaceXS),
                  decoration: BoxDecoration(
                    color: GlassTheme.primaryGreen.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(GlassTheme.radiusXL),
                    border: Border.all(color: GlassTheme.primaryGreen.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(CupertinoIcons.tag_fill, color: GlassTheme.primaryGreen, size: 14),
                      const SizedBox(width: 6),
                      Text(l10n.yearlySave, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: GlassTheme.primaryGreen)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildPlanSelector(AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: GlassTheme.spaceL),
      child: Row(
        children: [
          Expanded(child: _buildPlanCard(0, 'شهري', '5.99', GlassTheme.primaryBlue)),
          const SizedBox(width: GlassTheme.spaceM),
          Expanded(child: _buildPlanCard(1, 'سنوي', '49', GlassTheme.primaryGreen)),
        ],
      ),
    );
  }
  
  Widget _buildPlanCard(int index, String label, String price, Color color) {
    final isSelected = _selectedPlan == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedPlan = index),
      child: AnimatedContainer(
        duration: GlassTheme.animFast,
        padding: const EdgeInsets.all(GlassTheme.spaceM),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(GlassTheme.radiusL),
          border: Border.all(color: isSelected ? color : Colors.white.withValues(alpha: 0.1), width: isSelected ? 2 : 1),
        ),
        child: Column(
          children: [
            if (index == 1) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: GlassTheme.spaceXS, vertical: 2),
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(GlassTheme.radiusS)),
                child: const Text('أفضل قيمة', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
              const SizedBox(height: GlassTheme.spaceXS),
            ],
            Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.7))),
            const SizedBox(height: GlassTheme.spaceXS),
            Text(price, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.9))),
            Text(index == 0 ? 'ر.س/شهر' : 'ر.س/سنة', style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.5))),
          ],
        ),
      ),
    );
  }
  
  Widget _buildFeaturesList(AppLocalizations l10n) {
    final features = [
      _FeatureItem(icon: CupertinoIcons.creditcard_fill, title: l10n.unlimitedCards, subtitle: 'أضف بطاقات لا محدودة', color: GlassTheme.primaryBlue),
      _FeatureItem(icon: CupertinoIcons.lightbulb_fill, title: l10n.smartInsights, subtitle: 'تحليلات متقدمة واستراتيجيات', color: GlassTheme.primaryPurple),
      _FeatureItem(icon: CupertinoIcons.sparkles, title: l10n.aiComparison, subtitle: 'مقارنة ذكية بين البطاقات', color: GlassTheme.primaryPink),
      _FeatureItem(icon: CupertinoIcons.wand_stars_inverse, title: 'ميزات حصرية', subtitle: 'قريباً: تذكيرات ذكية وأكثر', color: GlassTheme.primaryOrange),
    ];
    
    return Container(
      margin: const EdgeInsets.all(GlassTheme.spaceL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.proFeatures, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.9))),
          const SizedBox(height: GlassTheme.spaceM),
          ...features.asMap().entries.map((e) => _buildFeatureCard(e.value, e.key)),
        ],
      ),
    );
  }
  
  Widget _buildFeatureCard(_FeatureItem feature, int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 300 + (index * 100)),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 30 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: Container(
              margin: const EdgeInsets.only(bottom: GlassTheme.spaceM),
              padding: const EdgeInsets.all(GlassTheme.spaceM),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(GlassTheme.radiusL),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: feature.color.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
                    child: Icon(feature.icon, color: feature.color, size: 22),
                  ),
                  const SizedBox(width: GlassTheme.spaceM),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(feature.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
                        const SizedBox(height: 2),
                        Text(feature.subtitle, style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.5))),
                      ],
                    ),
                  ),
                  Icon(CupertinoIcons.checkmark_circle_fill, color: feature.color, size: 22),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildUpgradeButton(AppLocalizations l10n) {
    final price = _selectedPlan == 0 ? '5.99 ر.س/شهر' : '49 ر.س/سنة';
    return Container(
      margin: const EdgeInsets.all(GlassTheme.spaceL),
      child: Column(
        children: [
          GestureDetector(
            onTap: _handleUpgrade,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(GlassTheme.spaceM),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [GlassTheme.primaryBlue, GlassTheme.primaryPurple],
                ),
                borderRadius: BorderRadius.circular(GlassTheme.radiusXL),
                boxShadow: [BoxShadow(color: GlassTheme.primaryBlue.withValues(alpha: 0.5), blurRadius: 20, offset: const Offset(0, 8))],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(CupertinoIcons.sparkles, color: Colors.white, size: 20),
                  const SizedBox(width: GlassTheme.spaceS),
                  const Text('تفعيل Pro', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white)),
                ],
              ),
            ),
          ),
          const SizedBox(height: GlassTheme.spaceM),
          Text(price, style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.5))),
          const SizedBox(height: GlassTheme.spaceXS),
          Text('الدفع يتم عبر App Store\nيمكن إلغاء الاشتراك في أي وقت', style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.3)), textAlign: TextAlign.center),
          const SizedBox(height: GlassTheme.spaceL),
          CupertinoButton(onPressed: () => Navigator.pop(context), child: Text('ليس الآن', style: TextStyle(color: Colors.white.withValues(alpha: 0.5)))),
        ],
      ),
    );
  }
  
  void _handleUpgrade() {
    ref.read(subscriptionProvider.notifier).state = SubscriptionStatus.pro;
    Navigator.pop(context);
  }
}

class _FeatureItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  _FeatureItem({required this.icon, required this.title, required this.subtitle, required this.color});
}
