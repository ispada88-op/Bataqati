import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:ui';
import '../models/credit_card_model.dart';
import '../../../core/theme/glass_theme.dart';

class GlassCreditCard extends StatefulWidget {
  final CreditCardModel card;
  final bool isSelected;
  final VoidCallback? onTap;
  final bool showDetails;
  final double rotationX;
  final double rotationY;
  
  const GlassCreditCard({
    super.key,
    required this.card,
    this.isSelected = false,
    this.onTap,
    this.showDetails = true,
    this.rotationX = 0,
    this.rotationY = 0,
  });
  
  @override
  State<GlassCreditCard> createState() => _GlassCreditCardState();
}

class _GlassCreditCardState extends State<GlassCreditCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;
  
  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
    _glowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }
  
  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animController,
      builder: (context, child) {
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(widget.rotationX * 0.1)
            ..rotateY(widget.rotationY * 0.1)
            ..scale(_scaleAnimation.value, _scaleAnimation.value, 1.0),
          child: GestureDetector(
            onTapDown: (_) => _animController.forward(),
            onTapUp: (_) {
              _animController.reverse();
              widget.onTap?.call();
            },
            onTapCancel: () => _animController.reverse(),
            child: AnimatedContainer(
              duration: GlassTheme.animFast,
              width: double.infinity,
              height: 220,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(GlassTheme.radiusXXL),
                boxShadow: [
                  BoxShadow(
                    color: widget.card.cardColor.withValues(alpha: 0.3),
                    blurRadius: 30,
                    offset: const Offset(0, 15),
                  ),
                  if (widget.isSelected)
                    BoxShadow(
                      color: GlassTheme.primaryBlue.withValues(alpha: _glowAnimation.value * 0.5),
                      blurRadius: 40,
                      spreadRadius: 2,
                    ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(GlassTheme.radiusXXL),
                child: Stack(
                  children: [
                    _buildGradientBackground(),
                    _buildGlassOverlay(),
                    _buildCardContent(),
                    _buildShineEffect(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildGradientBackground() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            widget.card.cardColor,
            widget.card.cardColor.withValues(alpha: 0.8),
            widget.card.cardColor.withValues(alpha: 0.6),
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
    );
  }
  
  Widget _buildGlassOverlay() {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 0.5, sigmaY: 0.5),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: 0.15),
              Colors.white.withValues(alpha: 0.05),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildCardContent() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(GlassTheme.spaceM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.card.bankName,
                      style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(widget.card.cardName,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 11),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(widget.card.network,
                  style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Card Number
          Text('•••• •••• •••• ${widget.card.cardLast4}',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 16, fontWeight: FontWeight.w500, letterSpacing: 2),
          ),
          const SizedBox(height: 8),
          // Balance Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Statement Balance',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 9),
                    ),
                    Text('${widget.card.statementBalance.toStringAsFixed(0)} SAR',
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              _buildUtilizationCircle(),
            ],
          ),
          const SizedBox(height: 8),
          // Info Chips
          if (widget.showDetails) _buildInfoChipsRow(),
          // Warning
          if (widget.card.isHighUtilization || widget.card.isMinPaymentTrap || widget.card.isDueSoon)
            Padding(padding: const EdgeInsets.only(top: 4), child: _buildNudgeWarning()),
        ],
      ),
    );
  }
  
  Widget _buildInfoChipsRow() {
    return Row(
      children: [
        Expanded(child: _buildInfoChip(
          'Min Payment',
          '${widget.card.minimumPayment.toStringAsFixed(0)} SAR',
          widget.card.isMinPaymentTrap ? GlassTheme.primaryRed : Colors.white.withValues(alpha: 0.7),
        )),
        const SizedBox(width: 8),
        Expanded(child: _buildInfoChip(
          'Due Date',
          _formatDueDate(widget.card.daysUntilDue),
          widget.card.isDueSoon ? GlassTheme.primaryOrange : Colors.white.withValues(alpha: 0.7),
        )),
      ],
    );
  }
  
  Widget _buildUtilizationCircle() {
    final percent = widget.card.utilizationPercent / 100;
    final color = widget.card.isHighUtilization ? GlassTheme.primaryOrange : GlassTheme.primaryGreen;
    
    return SizedBox(
      width: 44,
      height: 44,
      child: CustomPaint(
        painter: _CircleProgressPainter(
          progress: percent,
          backgroundColor: Colors.white.withValues(alpha: 0.2),
          progressColor: color,
          strokeWidth: 3,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${widget.card.utilizationPercent.toStringAsFixed(0)}%',
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
              ),
              Text('Used', style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 7)),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildInfoChip(String label, String value, Color valueColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 7)),
          Text(value, style: TextStyle(color: valueColor, fontSize: 10, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
  
  Widget _buildNudgeWarning() {
    String message;
    Color bgColor;
    IconData icon;
    
    if (widget.card.isMinPaymentTrap) {
      message = 'فخ الدفع الأدنى: ستدفع فوائد!';
      bgColor = GlassTheme.primaryRed.withValues(alpha: 0.9);
      icon = Icons.warning_rounded;
    } else if (widget.card.isDueSoon) {
      message = 'فاتورتك مستحقة قريباً!';
      bgColor = GlassTheme.primaryOrange.withValues(alpha: 0.9);
      icon = Icons.access_time_rounded;
    } else {
      message = 'استهلاك عالي!';
      bgColor = GlassTheme.primaryOrange.withValues(alpha: 0.9);
      icon = Icons.trending_up_rounded;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(4)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 12),
          const SizedBox(width: 4),
          Flexible(child: Text(message, style: const TextStyle(color: Colors.white, fontSize: 9), overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
  
  Widget _buildShineEffect() {
    return Positioned(
      top: -50,
      right: -50,
      child: Container(
        width: 150,
        height: 150,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [Colors.white.withValues(alpha: 0.3), Colors.white.withValues(alpha: 0.0)],
          ),
        ),
      ),
    );
  }
  
  String _formatDueDate(int days) {
    if (days < 0) return 'متأخر';
    if (days == 0) return 'اليوم';
    if (days == 1) return 'غداً';
    return '$days يوم';
  }
}

class _CircleProgressPainter extends CustomPainter {
  final double progress;
  final Color backgroundColor;
  final Color progressColor;
  final double strokeWidth;
  
  _CircleProgressPainter({
    required this.progress,
    required this.backgroundColor,
    required this.progressColor,
    this.strokeWidth = 4,
  });
  
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    
    canvas.drawCircle(center, radius, Paint()..color = backgroundColor..style = PaintingStyle.stroke..strokeWidth = strokeWidth..strokeCap = StrokeCap.round);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -math.pi / 2, 2 * math.pi * progress.clamp(0.0, 1.0), false,
      Paint()..color = progressColor..style = PaintingStyle.stroke..strokeWidth = strokeWidth..strokeCap = StrokeCap.round);
  }
  
  @override
  bool shouldRepaint(_CircleProgressPainter old) => old.progress != progress || old.progressColor != progressColor;
}
