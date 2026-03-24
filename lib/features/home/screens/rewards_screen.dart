import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/reward_model.dart';
import '../../../core/theme/glass_theme.dart';
import '../providers/card_providers.dart';
import 'upgrade_screen.dart';

/// Rewards Marketplace - سوق المكافآت
class RewardsScreen extends ConsumerStatefulWidget {
  const RewardsScreen({super.key});

  @override
  ConsumerState<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends ConsumerState<RewardsScreen>
    with TickerProviderStateMixin {
  String _selectedCategory = 'all';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _headerAnimController;
  late Animation<double> _headerFade;
  late Animation<double> _headerSlide;

  final List<Map<String, dynamic>> _categories = [
    {'id': 'all', 'icon': CupertinoIcons.square_grid_2x2_fill, 'label': 'الكل'},
    {'id': 'travel', 'icon': CupertinoIcons.airplane, 'label': 'سفر'},
    {'id': 'shopping', 'icon': CupertinoIcons.bag_fill, 'label': 'تسوق'},
    {'id': 'dining', 'icon': CupertinoIcons.flame_fill, 'label': 'مطاعم'},
    {'id': 'fuel', 'icon': CupertinoIcons.drop_fill, 'label': 'وقود'},
    {'id': 'entertainment', 'icon': CupertinoIcons.game_controller_solid, 'label': 'ترفيه'},
    {'id': 'other', 'icon': CupertinoIcons.ellipsis_circle_fill, 'label': 'أخرى'},
  ];

  final List<RewardModel> _allRewards = [
    RewardModel(id: 'r1', title: 'ترقية درجة رجال الأعمال', titleEn: 'Business Class Upgrade', category: 'travel', pointsPrice: 15000, milesPrice: 3000, description: 'ترقية مجانية لرحلات رجال الأعمال', imageIcon: CupertinoIcons.airplane, cardNetworks: ['VISA', 'MASTERCARD', 'AMEX'], expiryDays: 90, isFeatured: true),
    RewardModel(id: 'r2', title: 'خصم 30% على الفنادق', titleEn: '30% Hotel Discount', category: 'travel', pointsPrice: 8000, milesPrice: 1500, description: 'خصم على حجز الفنادق', imageIcon: CupertinoIcons.building_2_fill, cardNetworks: ['VISA', 'MASTERCARD'], expiryDays: 60),
    RewardModel(id: 'r3', title: 'رحلات مجانية محلية', titleEn: 'Free Domestic Flight', category: 'travel', pointsPrice: 25000, milesPrice: 5000, description: 'رحلتك التالية مجانية', imageIcon: CupertinoIcons.globe, cardNetworks: ['VISA', 'AMEX'], expiryDays: 120, isFeatured: true),
    RewardModel(id: 'r4', title: 'قسيمة 200 ر.س', titleEn: '200 SAR Voucher', category: 'shopping', pointsPrice: 5000, milesPrice: 0, description: 'قسيمة شراء من متاجرنا', imageIcon: CupertinoIcons.gift_fill, cardNetworks: ['VISA', 'MASTERCARD', 'AMEX'], expiryDays: 30),
    RewardModel(id: 'r5', title: 'خصم 50% من أمازون', titleEn: '50% Amazon Discount', category: 'shopping', pointsPrice: 12000, milesPrice: 2000, description: 'خصم على مشتريات أمازون', imageIcon: CupertinoIcons.cart_fill, cardNetworks: ['VISA'], expiryDays: 45),
    RewardModel(id: 'r6', title: 'ملابس فاخرة مجانية', titleEn: 'Free Luxury Fashion', category: 'shopping', pointsPrice: 30000, milesPrice: 6000, description: 'اختر من أفضل الماركات', imageIcon: CupertinoIcons.sparkles, cardNetworks: ['AMEX'], expiryDays: 90, isFeatured: true),
    RewardModel(id: 'r7', title: 'عشاء مجاني للمطار', titleEn: 'Free Airport Dinner', category: 'dining', pointsPrice: 3500, milesPrice: 700, description: 'وجبة مجانية في مطاعم المطار', imageIcon: CupertinoIcons.flame_fill, cardNetworks: ['VISA', 'MASTERCARD', 'AMEX'], expiryDays: 14),
    RewardModel(id: 'r8', title: 'اشتراك توصيل سنوي', titleEn: 'Annual Delivery Subscription', category: 'dining', pointsPrice: 6000, milesPrice: 0, description: 'توصيل مجاني لمدة عام', imageIcon: CupertinoIcons.car_fill, cardNetworks: ['VISA', 'MASTERCARD'], expiryDays: 365),
    RewardModel(id: 'r9', title: 'كوبون مطاعم 100 ر.س', titleEn: '100 SAR Restaurant Coupon', category: 'dining', pointsPrice: 2500, milesPrice: 0, description: 'كوبون لدى أكثر من 500 مطعم', imageIcon: CupertinoIcons.creditcard_fill, cardNetworks: ['VISA', 'MASTERCARD', 'AMEX'], expiryDays: 30, isFeatured: true),
    RewardModel(id: 'r10', title: 'تعبئة مجانية', titleEn: 'Free Fuel Fill', category: 'fuel', pointsPrice: 2000, milesPrice: 0, description: 'تعبئة وقود مجانية', imageIcon: CupertinoIcons.drop_fill, cardNetworks: ['VISA', 'MASTERCARD'], expiryDays: 7),
    RewardModel(id: 'r11', title: 'خصم 20% وقود', titleEn: '20% Fuel Discount', category: 'fuel', pointsPrice: 1500, milesPrice: 0, description: 'خصم على جميع مشتريات الوقود', imageIcon: CupertinoIcons.bolt_fill, cardNetworks: ['VISA', 'MASTERCARD', 'AMEX'], expiryDays: 14),
    RewardModel(id: 'r12', title: 'تذكرة سينما مجانية', titleEn: 'Free Cinema Ticket', category: 'entertainment', pointsPrice: 1800, milesPrice: 350, description: 'أي فيلم في صالاتنا', imageIcon: CupertinoIcons.film_fill, cardNetworks: ['VISA', 'MASTERCARD', 'AMEX'], expiryDays: 30),
    RewardModel(id: 'r13', title: 'اشتراك streaming', titleEn: 'Streaming Subscription', category: 'entertainment', pointsPrice: 4000, milesPrice: 0, description: 'اشتراك شهري مجاني', imageIcon: CupertinoIcons.play_rectangle_fill, cardNetworks: ['AMEX'], expiryDays: 30, isFeatured: true),
    RewardModel(id: 'r14', title: 'تبرع خيري', titleEn: 'Charity Donation', category: 'other', pointsPrice: 500, milesPrice: 0, description: 'تبرع لمؤسسات خيرية', imageIcon: CupertinoIcons.heart_fill, cardNetworks: ['VISA', 'MASTERCARD', 'AMEX'], expiryDays: 0),
    RewardModel(id: 'r15', title: 'خدمة VIP المطار', titleEn: 'VIP Airport Service', category: 'other', pointsPrice: 10000, milesPrice: 2000, description: 'خدمة الكونسيرج', imageIcon: CupertinoIcons.star_fill, cardNetworks: ['VISA', 'AMEX'], expiryDays: 60, isFeatured: true),
  ];

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _headerAnimController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _headerFade = CurvedAnimation(parent: _headerAnimController, curve: Curves.easeOut);
    _headerSlide = Tween<double>(begin: -20, end: 0).animate(CurvedAnimation(parent: _headerAnimController, curve: Curves.easeOutCubic));
    _headerAnimController.forward();
  }

  @override
  void dispose() {
    _headerAnimController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<RewardModel> get _filteredRewards {
    return _allRewards.where((reward) {
      final matchesCategory = _selectedCategory == 'all' || reward.category == _selectedCategory;
      final matchesSearch = _searchQuery.isEmpty || reward.title.toLowerCase().contains(_searchQuery.toLowerCase()) || reward.titleEn.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  List<RewardModel> get _featuredRewards => _filteredRewards.where((r) => r.isFeatured).toList();

  void _redeemReward(RewardModel reward) {
    final isPro = ref.read(subscriptionProvider) == SubscriptionStatus.pro;
    if (!isPro) {
      _showProGateDialog();
      return;
    }
    _showRedeemConfirmation(reward);
  }

  void _showProGateDialog() {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(color: Color(0xFF1C1C1E), borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 20),
              Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: GlassTheme.primaryPurple.withValues(alpha: 0.2), shape: BoxShape.circle), child: const Icon(CupertinoIcons.sparkles, color: GlassTheme.primaryPurple, size: 36)),
              const SizedBox(height: 16),
              const Text('استبدل مكافآتك', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('احصل على نقاط غير محدودة واستبدل أي مكافأة تريدها', style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 14), textAlign: TextAlign.center),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () { Navigator.pop(context); Navigator.push(context, CupertinoPageRoute(fullscreenDialog: true, builder: (_) => const UpgradeScreen())); },
                  style: ElevatedButton.styleFrom(backgroundColor: GlassTheme.primaryPurple, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  child: const Text('ترقية إلى Pro الآن', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(onPressed: () => Navigator.pop(context), child: Text('ليس الآن', style: TextStyle(color: Colors.white.withValues(alpha: 0.5)))),
            ],
          ),
        ),
      ),
    );
  }

  void _showRedeemConfirmation(RewardModel reward) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(color: Color(0xFF1C1C1E), borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 20),
              Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: GlassTheme.primaryGreen.withValues(alpha: 0.2), shape: BoxShape.circle), child: Icon(reward.imageIcon, color: GlassTheme.primaryGreen, size: 36)),
              const SizedBox(height: 16),
              Text(reward.title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(reward.description, style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13), textAlign: TextAlign.center),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(12)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(CupertinoIcons.star_fill, color: GlassTheme.primaryOrange, size: 20),
                    const SizedBox(width: 8),
                    Text('${reward.pointsPrice} نقطة', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(side: BorderSide(color: Colors.white.withValues(alpha: 0.3)), padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      child: Text('إلغاء', style: TextStyle(color: Colors.white.withValues(alpha: 0.7))),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () { Navigator.pop(context); _showSuccessDialog(); },
                      style: ElevatedButton.styleFrom(backgroundColor: GlassTheme.primaryGreen, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      child: const Text('تأكيد الاستبدال', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSuccessDialog() {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: GlassTheme.primaryGreen.withValues(alpha: 0.2), shape: BoxShape.circle), child: const Icon(CupertinoIcons.checkmark, color: GlassTheme.primaryGreen, size: 20)),
            const SizedBox(width: 12),
            const Text('تم بنجاح!'),
          ],
        ),
        content: const Padding(padding: EdgeInsets.only(top: 12), child: Text('تمت إضافة المكافأة إلى حسابك\nستصلك التفاصيل عبر الرسائل')),
        actions: [CupertinoDialogAction(child: const Text('متابعة'), onPressed: () => Navigator.pop(context))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cards = ref.watch(userCardsProvider);
    final isPro = ref.watch(subscriptionProvider) == SubscriptionStatus.pro;
    final totalPoints = cards.fold<int>(0, (sum, card) => sum + card.loyaltyPoints);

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
                    padding: const EdgeInsets.symmetric(horizontal: GlassTheme.spaceM),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedBuilder(
                          animation: _headerAnimController,
                          builder: (context, child) => Transform.translate(offset: Offset(0, _headerSlide.value), child: Opacity(opacity: _headerFade.value, child: child)),
                          child: Column(children: [
                            _buildPointsCard(totalPoints),
                            const SizedBox(height: GlassTheme.spaceM),
                            _buildSearchBar(),
                            const SizedBox(height: GlassTheme.spaceM),
                            _buildCategoriesBar(),
                            const SizedBox(height: GlassTheme.spaceL),
                          ]),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_featuredRewards.isNotEmpty && _searchQuery.isEmpty && _selectedCategory == 'all')
                  SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.only(bottom: GlassTheme.spaceM, left: GlassTheme.spaceM), child: _buildFeaturedSection())),
                _buildRewardsGrid(),
                const SliverToBoxAdapter(child: SizedBox(height: GlassTheme.spaceXL)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() => Container(decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF0A0A0F), Color(0xFF1A1A2E), Color(0xFF16213E)])));

  Widget _buildAppBar(bool isPro) => SliverAppBar(
    backgroundColor: Colors.transparent,
    elevation: 0,
    floating: true,
    title: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(gradient: const LinearGradient(colors: [GlassTheme.primaryOrange, GlassTheme.primaryPurple]), borderRadius: BorderRadius.circular(10)), child: const Icon(CupertinoIcons.gift_fill, color: Colors.white, size: 18)),
        const SizedBox(width: 10),
        const Text('سوق المكافآت', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
      ],
    ),
    centerTitle: true,
    actions: [
      if (!isPro)
        Padding(
          padding: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
          child: GestureDetector(
            onTap: () => Navigator.push(context, CupertinoPageRoute(fullscreenDialog: true, builder: (_) => const UpgradeScreen())),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [GlassTheme.primaryPurple, GlassTheme.primaryOrange]), borderRadius: BorderRadius.circular(20)),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(CupertinoIcons.sparkles, color: Colors.white, size: 14), SizedBox(width: 4), Text('Pro', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))]),
            ),
          ),
        ),
    ],
  );

  Widget _buildPointsCard(int totalPoints) => Container(
    padding: const EdgeInsets.all(GlassTheme.spaceL),
    decoration: BoxDecoration(gradient: LinearGradient(colors: [GlassTheme.primaryOrange.withValues(alpha: 0.4), GlassTheme.primaryPurple.withValues(alpha: 0.3)]), borderRadius: BorderRadius.circular(GlassTheme.radiusXL), border: Border.all(color: GlassTheme.primaryOrange.withValues(alpha: 0.3))),
    child: Row(
      children: [
        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: GlassTheme.primaryOrange.withValues(alpha: 0.2), shape: BoxShape.circle), child: const Icon(CupertinoIcons.star_fill, color: GlassTheme.primaryOrange, size: 28)),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('نقاطك المتاحة', style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12)),
            const SizedBox(height: 4),
            Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
              Text(totalPoints.toString(), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
              const SizedBox(width: 6),
              Text('نقطة', style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 14)),
            ]),
          ]),
        ),
        Icon(CupertinoIcons.chevron_left, color: Colors.white.withValues(alpha: 0.3), size: 20),
      ],
    ),
  );

  Widget _buildSearchBar() => Container(
    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(GlassTheme.radiusM), border: Border.all(color: Colors.white.withValues(alpha: 0.1))),
    child: TextField(
      controller: _searchController,
      onChanged: (value) => setState(() => _searchQuery = value),
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: 'ابحث عن مكافأة...',
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
        prefixIcon: Icon(CupertinoIcons.search, color: Colors.white.withValues(alpha: 0.4)),
        suffixIcon: _searchQuery.isNotEmpty ? IconButton(icon: Icon(CupertinoIcons.xmark_circle_fill, color: Colors.white.withValues(alpha: 0.4)), onPressed: () { _searchController.clear(); setState(() => _searchQuery = ''); }) : null,
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    ),
  );

  Widget _buildCategoriesBar() => SizedBox(
    height: 40,
    child: ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: _categories.length,
      itemBuilder: (context, index) {
        final category = _categories[index];
        final isSelected = _selectedCategory == category['id'];
        return Padding(
          padding: EdgeInsets.only(right: index == 0 ? 0 : 8),
          child: GestureDetector(
            onTap: () => setState(() => _selectedCategory = category['id']),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? GlassTheme.primaryBlue : Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isSelected ? GlassTheme.primaryBlue : Colors.white.withValues(alpha: 0.1)),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(category['icon'], color: isSelected ? Colors.white : Colors.white60, size: 16),
                const SizedBox(width: 6),
                Text(category['label'], style: TextStyle(color: isSelected ? Colors.white : Colors.white60, fontSize: 12, fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal)),
              ]),
            ),
          ),
        );
      },
    ),
  );

  Widget _buildFeaturedSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(children: [
        Container(width: 4, height: 20, decoration: BoxDecoration(color: GlassTheme.primaryOrange, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        const Text('مميزة لك', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(width: 8),
        const Icon(CupertinoIcons.flame_fill, color: GlassTheme.primaryOrange, size: 16),
      ]),
      const SizedBox(height: 12),
      SizedBox(
        height: 180,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: _featuredRewards.length,
          itemBuilder: (context, index) => Padding(padding: EdgeInsets.only(right: index == 0 ? 0 : 12), child: _buildFeaturedCard(_featuredRewards[index])),
        ),
      ),
    ],
  );

  Widget _buildFeaturedCard(RewardModel reward) => GestureDetector(
    onTap: () => _redeemReward(reward),
    child: Container(
      width: 200,
      padding: const EdgeInsets.all(GlassTheme.spaceM),
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [GlassTheme.primaryPurple.withValues(alpha: 0.4), GlassTheme.primaryOrange.withValues(alpha: 0.3)]),
        borderRadius: BorderRadius.circular(GlassTheme.radiusL),
        border: Border.all(color: GlassTheme.primaryOrange.withValues(alpha: 0.3)),
        boxShadow: [BoxShadow(color: GlassTheme.primaryOrange.withValues(alpha: 0.2), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: GlassTheme.primaryOrange.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10)), child: Icon(reward.imageIcon, color: GlassTheme.primaryOrange, size: 22)),
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: GlassTheme.primaryOrange, borderRadius: BorderRadius.circular(12)), child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(CupertinoIcons.star_fill, color: Colors.white, size: 10), SizedBox(width: 3), Text('مميز', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold))])),
            ],
          ),
          const Spacer(),
          Text(reward.title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600), maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 8),
          Row(children: [
            Icon(CupertinoIcons.star_fill, color: GlassTheme.primaryOrange.withValues(alpha: 0.8), size: 14),
            const SizedBox(width: 4),
            Text('${reward.pointsPrice}', style: const TextStyle(color: GlassTheme.primaryOrange, fontSize: 16, fontWeight: FontWeight.bold)),
            Text(' نقطة', style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 11)),
          ]),
        ],
      ),
    ),
  );

  Widget _buildRewardsGrid() {
    final rewards = _filteredRewards;
    if (rewards.isEmpty) {
      return SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(GlassTheme.spaceXL), child: Center(child: Column(children: [Icon(CupertinoIcons.search, color: Colors.white.withValues(alpha: 0.3), size: 48), const SizedBox(height: 12), Text('لا توجد نتائج', style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 16))]))));
    }
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: GlassTheme.spaceM),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.85, crossAxisSpacing: 12, mainAxisSpacing: 12),
        delegate: SliverChildBuilderDelegate((context, index) => _buildRewardCard(rewards[index]), childCount: rewards.length),
      ),
    );
  }

  Widget _buildRewardCard(RewardModel reward) => GestureDetector(
    onTap: () => _redeemReward(reward),
    child: Container(
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(GlassTheme.radiusL), border: Border.all(color: Colors.white.withValues(alpha: 0.1))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: _getCategoryColor(reward.category).withValues(alpha: 0.15), borderRadius: const BorderRadius.vertical(top: Radius.circular(GlassTheme.radiusL))),
            child: Center(child: Icon(reward.imageIcon, color: _getCategoryColor(reward.category), size: 32)),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(reward.title, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600), maxLines: 2, overflow: TextOverflow.ellipsis),
                  const Spacer(),
                  if (reward.expiryDays > 0) ...[
                    Row(children: [
                      Icon(CupertinoIcons.clock, color: Colors.white.withValues(alpha: 0.4), size: 11),
                      const SizedBox(width: 3),
                      Text(reward.expiryDays <= 7 ? '${reward.expiryDays} يوم' : '${(reward.expiryDays / 30).round()} شهر', style: TextStyle(color: reward.expiryDays <= 7 ? GlassTheme.primaryOrange : Colors.white.withValues(alpha: 0.4), fontSize: 9)),
                    ]),
                    const SizedBox(height: 6),
                  ],
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: GlassTheme.primaryBlue.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(CupertinoIcons.star_fill, color: GlassTheme.primaryOrange, size: 10),
                      const SizedBox(width: 3),
                      Text('${reward.pointsPrice}', style: const TextStyle(color: GlassTheme.primaryOrange, fontSize: 11, fontWeight: FontWeight.bold)),
                    ]),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'travel': return GlassTheme.primaryBlue;
      case 'shopping': return GlassTheme.primaryPurple;
      case 'dining': return GlassTheme.primaryOrange;
      case 'fuel': return GlassTheme.primaryGreen;
      case 'entertainment': return GlassTheme.primaryRed;
      default: return Colors.white70;
    }
  }
}
