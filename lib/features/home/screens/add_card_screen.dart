import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui';
import '../models/credit_card_model.dart';
import '../../../core/theme/glass_theme.dart';

class AddCardScreen extends StatefulWidget {
  const AddCardScreen({super.key});

  @override
  State<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends State<AddCardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _last4Controller = TextEditingController();
  final _cardNameController = TextEditingController();
  final _creditLimitController = TextEditingController();
  final _currentBalanceController = TextEditingController();
  final _statementBalanceController = TextEditingController();
  final _minimumPaymentController = TextEditingController();
  
  String? _selectedCardType;
  DateTime? _dueDate;
  bool _isLoading = false;

  final List<Map<String, dynamic>> _cardTypes = [
    {'name': 'Visa Infinite', 'color': const Color(0xFF1A1F71), 'network': 'VISA'},
    {'name': 'Visa Platinum', 'color': const Color(0xFF1A1F71), 'network': 'VISA'},
    {'name': 'Visa Gold', 'color': const Color(0xFFD4AF37), 'network': 'VISA'},
    {'name': 'Mastercard World Elite', 'color': const Color(0xFFEB001B), 'network': 'MASTERCARD'},
    {'name': 'Mastercard Platinum', 'color': const Color(0xFF1A1A1A), 'network': 'MASTERCARD'},
    {'name': 'Mastercard Gold', 'color': const Color(0xFFD4AF37), 'network': 'MASTERCARD'},
    {'name': 'Amex Platinum', 'color': const Color(0xFF006FCF), 'network': 'AMEX'},
    {'name': 'Amex Gold', 'color': const Color(0xFFD4AF37), 'network': 'AMEX'},
    {'name': 'Saudi National Bank Platinum', 'color': const Color(0xFF006847), 'network': 'VISA'},
    {'name': 'Al Rajhi Platinum', 'color': const Color(0xFF00853F), 'network': 'VISA'},
  ];

  @override
  void dispose() {
    _last4Controller.dispose();
    _cardNameController.dispose();
    _creditLimitController.dispose();
    _currentBalanceController.dispose();
    _statementBalanceController.dispose();
    _minimumPaymentController.dispose();
    super.dispose();
  }

  Future<void> _selectDueDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: GlassTheme.primaryBlue,
              surface: Color(0xFF1C1C1E),
            ),
          ),
          child: child!,
        );
      },
    );
    if (date != null) {
      setState(() => _dueDate = date);
    }
  }

  Future<void> _saveCard() async {
    if (!_formKey.currentState!.validate()) return;
    if (_dueDate == null) {
      _showError('الرجاء اختيار تاريخ الاستحقاق');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final cardType = _cardTypes.firstWhere((c) => c['name'] == _selectedCardType);
      final creditLimit = double.tryParse(_creditLimitController.text) ?? 0;
      final currentBalance = double.tryParse(_currentBalanceController.text) ?? 0;
      final statementBalance = double.tryParse(_statementBalanceController.text) ?? 0;
      final minimumPayment = double.tryParse(_minimumPaymentController.text) ?? 0;

      final newCard = CreditCardModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        bankName: _selectedCardType!.split(' ').first,
        cardName: _cardNameController.text.isNotEmpty 
          ? _cardNameController.text 
          : _selectedCardType!,
        cardLast4: _last4Controller.text,
        network: cardType['network'],
        cardColorValue: (cardType['color'] as Color).toARGB32(),
        creditLimit: creditLimit,
        currentBalance: currentBalance,
        statementBalance: statementBalance,
        minimumPayment: minimumPayment,
        dueDate: _dueDate!,
        cardType: _selectedCardType!,
      );

      // Add card to provider (you'll need to implement this method)
      // cardProviders.addCard(newCard);

      if (mounted) {
        Navigator.of(context).pop(newCard);
      }
    } catch (e) {
      _showError('حدث خطأ أثناء حفظ البطاقة');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: GlassTheme.primaryRed,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GlassTheme.scaffoldDark,
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: CustomScrollView(
              slivers: [
                _buildAppBar(),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(GlassTheme.spaceM),
                    child: _buildForm(),
                  ),
                ),
              ],
            ),
          ),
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

  Widget _buildAppBar() {
    return SliverAppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      floating: true,
      leading: _buildGlassButton(
        icon: Icons.arrow_forward_rounded,
        onTap: () => Navigator.of(context).pop(),
      ),
      title: const Text(
        'إضافة بطاقة جديدة',
        style: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildGlassButton({required IconData icon, required VoidCallback onTap}) {
    return Padding(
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
              icon: Icon(icon, color: Colors.white),
              onPressed: onTap,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildCardPreview(),
          const SizedBox(height: GlassTheme.spaceL),
          _buildGlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle('معلومات البطاقة'),
                const SizedBox(height: GlassTheme.spaceM),
                _buildLast4Field(),
                const SizedBox(height: GlassTheme.spaceM),
                _buildCardTypeDropdown(),
                const SizedBox(height: GlassTheme.spaceM),
                _buildTextField(
                  controller: _cardNameController,
                  label: 'اسم البطاقة (اختياري)',
                  hint: 'مثال: بطاقة السفر',
                  icon: Icons.label_outline_rounded,
                ),
              ],
            ),
          ),
          const SizedBox(height: GlassTheme.spaceM),
          _buildGlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle('الحد والرصيد'),
                const SizedBox(height: GlassTheme.spaceM),
                _buildTextField(
                  controller: _creditLimitController,
                  label: 'الحد الائتماني',
                  hint: '50000',
                  icon: Icons.credit_score_rounded,
                  suffix: 'SAR',
                  keyboardType: TextInputType.number,
                  validator: (v) => v?.isEmpty == true ? 'مطلوب' : null,
                ),
                const SizedBox(height: GlassTheme.spaceM),
                _buildTextField(
                  controller: _currentBalanceController,
                  label: 'الرصيد الحالي',
                  hint: '0',
                  icon: Icons.account_balance_wallet_rounded,
                  suffix: 'SAR',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: GlassTheme.spaceM),
                _buildTextField(
                  controller: _statementBalanceController,
                  label: 'Statement Balance',
                  hint: '0',
                  icon: Icons.receipt_long_rounded,
                  suffix: 'SAR',
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
          const SizedBox(height: GlassTheme.spaceM),
          _buildGlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle('معلومات الدفع'),
                const SizedBox(height: GlassTheme.spaceM),
                _buildTextField(
                  controller: _minimumPaymentController,
                  label: 'الدفع الأدنى',
                  hint: '500',
                  icon: Icons.payment_rounded,
                  suffix: 'SAR',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: GlassTheme.spaceM),
                _buildDueDatePicker(),
              ],
            ),
          ),
          const SizedBox(height: GlassTheme.spaceL),
          _buildSaveButton(),
          const SizedBox(height: GlassTheme.spaceXL),
        ],
      ),
    );
  }

  Widget _buildCardPreview() {
    return Container(
      height: 180,
      margin: const EdgeInsets.symmetric(horizontal: GlassTheme.spaceS),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(GlassTheme.radiusXXL),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  _cardTypes.isNotEmpty && _selectedCardType != null
                    ? (_cardTypes.firstWhere((c) => c['name'] == _selectedCardType, orElse: () => _cardTypes[0])['color'] as Color)
                    : GlassTheme.primaryBlue,
                  (_cardTypes.isNotEmpty && _selectedCardType != null
                    ? (_cardTypes.firstWhere((c) => c['name'] == _selectedCardType, orElse: () => _cardTypes[0])['color'] as Color)
                    : GlassTheme.primaryBlue).withValues(alpha: 0.7),
                ],
              ),
              borderRadius: BorderRadius.circular(GlassTheme.radiusXXL),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            padding: const EdgeInsets.all(GlassTheme.spaceL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _selectedCardType ?? 'اختر نوع البطاقة',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (_selectedCardType != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          _cardTypes.firstWhere((c) => c['name'] == _selectedCardType, orElse: () => _cardTypes[0])['network'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                const Spacer(),
                Text(
                  _last4Controller.text.isNotEmpty 
                    ? '•••• •••• •••• ${_last4Controller.text}'
                    : '•••• •••• •••• ••••',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 20,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _cardNameController.text.isNotEmpty 
                        ? _cardNameController.text 
                        : _selectedCardType ?? 'البطاقة',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      _creditLimitController.text.isNotEmpty
                        ? '${_creditLimitController.text} SAR'
                        : '0 SAR',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(GlassTheme.radiusXL),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(GlassTheme.radiusXL),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          padding: const EdgeInsets.all(GlassTheme.spaceL),
          child: child,
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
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
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildLast4Field() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'آخر 4 أرقام من البطاقة',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(GlassTheme.radiusM),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: TextFormField(
            controller: _last4Controller,
            keyboardType: TextInputType.number,
            maxLength: 4,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: 8,
            ),
            textAlign: TextAlign.center,
            decoration: const InputDecoration(
              hintText: '••••',
              hintStyle: TextStyle(color: Colors.white30, fontSize: 24, letterSpacing: 8),
              counterText: '',
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(4),
            ],
            validator: (v) {
              if (v == null || v.length != 4) {
                return 'أدخل آخر 4 أرقام';
              }
              return null;
            },
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(Icons.lock_outline_rounded, size: 12, color: Colors.white.withValues(alpha: 0.5)),
            const SizedBox(width: 4),
            Text(
              'لأمانك، نطلب آخر 4 أرقام فقط',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCardTypeDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'نوع البطاقة',
          style: TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(GlassTheme.radiusM),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: DropdownButtonFormField<String>(
            dropdownColor: const Color(0xFF1C1C1E),
            icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white54),
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            hint: const Text('اختر نوع البطاقة', style: TextStyle(color: Colors.white38)),
            style: const TextStyle(color: Colors.white, fontSize: 14),
            validator: (v) => v == null ? 'اختر نوع البطاقة' : null,
            items: _cardTypes.map((type) {
              return DropdownMenuItem<String>(
                value: type['name'] as String,
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: type['color'],
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Center(
                        child: Text(
                          type['network'].toString().substring(0, 1),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(type['name'] as String),
                  ],
                ),
              );
            }).toList(),
            onChanged: (v) => setState(() {
              _selectedCardType = v;
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? suffix,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(GlassTheme.radiusM),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.white38),
              prefixIcon: Icon(icon, color: Colors.white38, size: 20),
              suffix: suffix != null 
                ? Text(suffix, style: const TextStyle(color: Colors.white54, fontSize: 12))
                : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            validator: validator,
            onChanged: (_) => setState(() {}),
          ),
        ),
      ],
    );
  }

  Widget _buildDueDatePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'تاريخ الاستحقاق',
          style: TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _selectDueDate,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(GlassTheme.radiusM),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_rounded, color: Colors.white38, size: 20),
                const SizedBox(width: 12),
                Text(
                  _dueDate != null
                    ? '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}'
                    : 'اختر التاريخ',
                  style: TextStyle(
                    color: _dueDate != null ? Colors.white : Colors.white38,
                    fontSize: 16,
                  ),
                ),
                const Spacer(),
                Icon(Icons.arrow_forward_ios_rounded, color: Colors.white.withValues(alpha: 0.3), size: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(GlassTheme.radiusM),
        gradient: const LinearGradient(
          colors: [GlassTheme.primaryBlue, Color(0xFF5E5CE6)],
        ),
        boxShadow: [
          BoxShadow(
            color: GlassTheme.primaryBlue.withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : _saveCard,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(GlassTheme.radiusM),
          ),
        ),
        child: _isLoading
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation(Colors.white),
              ),
            )
          : const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_rounded, color: Colors.white, size: 24),
                SizedBox(width: 8),
                Text(
                  'إضافة البطاقة',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
      ),
    );
  }
}
