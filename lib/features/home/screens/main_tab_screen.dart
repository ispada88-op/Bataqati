import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/glass_theme.dart';
import '../../../core/l10n/app_localizations.dart';
import 'home_screen.dart';
import 'ai_comparison_screen.dart';
import 'rewards_screen.dart';
import 'upgrade_screen.dart';

/// Main Tab Navigation Screen with Apple-style Tab Bar
class MainTabScreen extends StatefulWidget {
  final VoidCallback toggleLocale;
  final bool isArabic;
  
  const MainTabScreen({
    super.key,
    required this.toggleLocale,
    required this.isArabic,
  });
  
  @override
  State<MainTabScreen> createState() => _MainTabScreenState();
}

class _MainTabScreenState extends State<MainTabScreen> {
  int _currentIndex = 0;
  
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        backgroundColor: Colors.white.withValues(alpha: 0.9),
        border: Border(
          top: BorderSide(color: Colors.grey.shade200, width: 0.5),
        ),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(CupertinoIcons.house_fill),
            label: l10n.tabHome,
          ),
          BottomNavigationBarItem(
            icon: const Icon(CupertinoIcons.creditcard_fill),
            label: l10n.tabCards,
          ),
          BottomNavigationBarItem(
            icon: const Icon(CupertinoIcons.gift_fill),
            label: 'المكافآت',
          ),
          BottomNavigationBarItem(
            icon: const Icon(CupertinoIcons.sparkles),
            label: l10n.tabCompare,
          ),
          BottomNavigationBarItem(
            icon: const Icon(CupertinoIcons.person_fill),
            label: l10n.tabSettings,
          ),
        ],
      ),
      tabBuilder: (context, index) {
        return CupertinoTabView(
          builder: (context) {
            switch (index) {
              case 0:
                return const HomeScreenContent();
            case 1:
                return _buildCardsTab(l10n);
              case 2:
                return const RewardsScreen();
              case 3:
                return const AIComparisonScreen();
              case 4:
                return _buildSettingsTab(l10n);
              default:
                return const HomeScreenContent();
            }
          },
        );
      },
    );
  }
  
  Widget _buildCardsTab(AppLocalizations l10n) {
    return CupertinoPageScaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      child: SafeArea(
        child: Stack(
          children: [
            _buildBackground(),
            CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _buildHeader(l10n)),
                SliverToBoxAdapter(child: _buildCardsList(l10n)),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSettingsTab(AppLocalizations l10n) {
    return CupertinoPageScaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      child: SafeArea(
        child: Stack(
          children: [
            _buildBackground(),
            CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _buildSettingsHeader(l10n)),
                SliverToBoxAdapter(child: _buildSettingsList(l10n)),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          ],
        ),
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
            colors: [
              const Color(0xFFF5F5F7),
              Theme.of(context).scaffoldBackgroundColor,
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildHeader(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.all(GlassTheme.spaceL),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(l10n.tabCards, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1C1C1E))),
          Row(
            children: [
              GestureDetector(
                onTap: widget.toggleLocale,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: GlassTheme.spaceM, vertical: GlassTheme.spaceXS),
                  decoration: BoxDecoration(
                    color: GlassTheme.primaryBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(GlassTheme.radiusL),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(CupertinoIcons.globe, color: GlassTheme.primaryBlue, size: 16),
                      const SizedBox(width: 6),
                      Text(widget.isArabic ? 'EN' : 'عربي', style: const TextStyle(color: GlassTheme.primaryBlue, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: GlassTheme.spaceS),
              GestureDetector(
                onTap: () => _showUpgradeScreen(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: GlassTheme.spaceM, vertical: GlassTheme.spaceXS),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [GlassTheme.primaryBlue, Color(0xFF5856D6)]),
                    borderRadius: BorderRadius.circular(GlassTheme.radiusL),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(CupertinoIcons.sparkles, color: Colors.white, size: 16),
                      SizedBox(width: 6),
                      Text('Pro', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildCardsList(AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: GlassTheme.spaceL),
      child: GlassContainer(
        blur: 20,
        opacity: 0.1,
        borderRadius: GlassTheme.radiusXL,
        padding: const EdgeInsets.all(GlassTheme.spaceL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(GlassTheme.spaceXS),
                  decoration: BoxDecoration(color: GlassTheme.primaryGreen.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(GlassTheme.radiusS)),
                  child: const Icon(CupertinoIcons.checkmark_seal_fill, color: GlassTheme.primaryGreen, size: 20),
                ),
                const SizedBox(width: GlassTheme.spaceS),
                Text(l10n.cardsRemaining, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF1C1C1E))),
              ],
            ),
            const SizedBox(height: GlassTheme.spaceL),
            _buildCardPreviewItem('الراجحي', 'توقيع', '•••• 4521', GlassTheme.primaryBlue),
            const SizedBox(height: GlassTheme.spaceM),
            _buildCardPreviewItem('البنك الأهلي', 'بلاتينيوم', '•••• 8892', GlassTheme.primaryGreen),
            const SizedBox(height: GlassTheme.spaceM),
            _buildCardPreviewItem('البنك السعودي الأول', 'ذهبي', '•••• 1234', GlassTheme.primaryPurple),
          ],
        ),
      ),
    );
  }
  
  Widget _buildCardPreviewItem(String bank, String card, String number, Color color) {
    return Container(
      padding: const EdgeInsets.all(GlassTheme.spaceM),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(GlassTheme.radiusL),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
            child: const Icon(CupertinoIcons.creditcard_fill, color: Colors.white, size: 22),
          ),
          const SizedBox(width: GlassTheme.spaceM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(bank, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1C1C1E))),
                Text('$card • $number', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              ],
            ),
          ),
          Icon(CupertinoIcons.chevron_left, color: Colors.grey.shade400, size: 18),
        ],
      ),
    );
  }
  
  Widget _buildSettingsHeader(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.all(GlassTheme.spaceL),
      child: Text(l10n.tabSettings, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1C1C1E))),
    );
  }
  
  Widget _buildSettingsList(AppLocalizations l10n) {
    final settings = [
      _SettingsItem(icon: CupertinoIcons.globe, title: 'اللغة', subtitle: widget.isArabic ? 'العربية' : 'English', color: GlassTheme.primaryBlue),
      _SettingsItem(icon: CupertinoIcons.bell_fill, title: 'الإشعارات', subtitle: 'مفعلة', color: GlassTheme.primaryOrange),
      _SettingsItem(icon: CupertinoIcons.shield_fill, title: 'الخصوصية', subtitle: 'سياسة الخصوصية', color: GlassTheme.primaryGreen),
      _SettingsItem(icon: CupertinoIcons.question_circle_fill, title: 'المساعدة', subtitle: 'تواصل معنا', color: GlassTheme.primaryPurple),
      _SettingsItem(icon: CupertinoIcons.info_circle_fill, title: 'عن التطبيق', subtitle: 'الإصدار 1.0.0', color: GlassTheme.primaryPink),
    ];
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: GlassTheme.spaceL),
      child: Column(
        children: settings.map((item) => _buildSettingsCard(item)).toList(),
      ),
    );
  }
  
  Widget _buildSettingsCard(_SettingsItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: GlassTheme.spaceM),
      child: GlassContainer(
        blur: 15,
        opacity: 0.1,
        borderRadius: GlassTheme.radiusL,
        child: Padding(
          padding: const EdgeInsets.all(GlassTheme.spaceM),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: item.color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                child: Icon(item.icon, color: item.color, size: 22),
              ),
              const SizedBox(width: GlassTheme.spaceM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1C1C1E))),
                    Text(item.subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                  ],
                ),
              ),
              Icon(CupertinoIcons.chevron_left, color: Colors.grey.shade400, size: 18),
            ],
          ),
        ),
      ),
    );
  }
  
  void _showUpgradeScreen(BuildContext context) {
    Navigator.of(context).push(
      CupertinoPageRoute(fullscreenDialog: true, builder: (_) => const UpgradeScreen()),
    );
  }
}

class _SettingsItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  _SettingsItem({required this.icon, required this.title, required this.subtitle, required this.color});
}

/// Home Screen Content wrapper
class HomeScreenContent extends StatelessWidget {
  const HomeScreenContent({super.key});
  
  @override
  Widget build(BuildContext context) {
    return const HomeScreen();
  }
}
