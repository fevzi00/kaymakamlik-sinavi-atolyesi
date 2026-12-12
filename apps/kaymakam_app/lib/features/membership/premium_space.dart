import 'dart:math' as math;

import 'package:flutter/material.dart';

const premiumBackground = Color(0xFF090E20);
const premiumGold = Color(0xFFF3D99B);
const premiumMuted = Color(0xFFBAC4DD);

/// One visual language for the welcome offer and the purchase screen.
ThemeData premiumTheme(ThemeData base) => base.copyWith(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: premiumBackground,
  colorScheme: const ColorScheme.dark(
    primary: premiumGold,
    onPrimary: premiumBackground,
    secondary: Color(0xFFC6B7F4),
    surface: Color(0xFF141C33),
    onSurface: Color(0xFFF6F4FC),
    onSurfaceVariant: premiumMuted,
    primaryContainer: Color(0xFF1C2741),
    onPrimaryContainer: Color(0xFFF6F4FC),
  ),
  textTheme: base.textTheme.apply(
    bodyColor: const Color(0xFFF6F4FC),
    displayColor: const Color(0xFFF6F4FC),
  ),
  appBarTheme: base.appBarTheme.copyWith(
    backgroundColor: premiumBackground,
    foregroundColor: const Color(0xFFF6F4FC),
    surfaceTintColor: Colors.transparent,
    titleTextStyle: base.textTheme.titleMedium?.copyWith(
      color: const Color(0xFFF6F4FC),
      fontWeight: FontWeight.w600,
    ),
  ),
  cardTheme: base.cardTheme.copyWith(
    color: const Color(0xFF141C33),
    surfaceTintColor: Colors.transparent,
  ),
  dividerTheme: base.dividerTheme.copyWith(color: const Color(0xFF3C435A)),
  iconTheme: const IconThemeData(color: premiumMuted),
  inputDecorationTheme: base.inputDecorationTheme.copyWith(
    fillColor: const Color(0xFF141C33),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: premiumGold, width: 1.5),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: base.outlinedButtonTheme.style?.copyWith(
      foregroundColor: const WidgetStatePropertyAll(premiumGold),
      side: const WidgetStatePropertyAll(BorderSide(color: Color(0xFF55546A))),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: base.filledButtonTheme.style?.copyWith(
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? const Color(0xFF323A50)
            : premiumGold,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? premiumMuted
            : premiumBackground,
      ),
      overlayColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? Colors.transparent
            : states.contains(WidgetState.pressed)
            ? const Color(0x336C46BD)
            : null,
      ),
    ),
  ),
);

class PremiumSpace extends StatelessWidget {
  final Widget child;
  final BorderRadius? borderRadius;
  const PremiumSpace({super.key, required this.child, this.borderRadius});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: borderRadius ?? BorderRadius.zero,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF242449), premiumBackground, Color(0xFF102B32)],
          stops: [0, .58, 1],
        ),
      ),
      child: CustomPaint(painter: const _StarsPainter(), child: child),
    ),
  );
}

class PremiumOfferCard extends StatelessWidget {
  final String? storePrice;
  final String? originalStorePrice;
  final String? discountPeriod;
  final Widget? action;
  const PremiumOfferCard({
    super.key,
    this.storePrice,
    this.originalStorePrice,
    this.discountPeriod,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final salePrice = storePrice;
    final previousPrice = originalStorePrice;
    final hasSale = salePrice != null && previousPrice != null;
    return PremiumSpace(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          border: Border.all(color: premiumGold.withValues(alpha: .28)),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasSale) ...[
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFD9AD62), Color(0xFFF7DFAB)],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.auto_awesome, color: premiumBackground),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Yıl sonu indirimi',
                            style: TextStyle(
                              color: premiumBackground,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      previousPrice,
                      style: const TextStyle(
                        color: Color(0xFF3C2B18),
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    Text(
                      salePrice,
                      style: Theme.of(context).textTheme.headlineLarge
                          ?.copyWith(
                            color: premiumBackground,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    if (discountPeriod != null)
                      Text(
                        discountPeriod!,
                        style: const TextStyle(color: Color(0xFF3C2B18)),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '20 denemeyle sınava hazırlan',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              const Text(
                'Tam Erişim’le tüm denemeleri, konuları ve öğrenme modlarını aç.',
                style: TextStyle(color: premiumMuted, height: 1.45),
              ),
              const SizedBox(height: 12),
            ] else ...[
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: premiumGold.withValues(alpha: .1),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: premiumGold.withValues(alpha: .3),
                      ),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_outlined,
                      size: 23,
                      color: premiumGold,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'PREMIUM · TAM ERİŞİM',
                      style: TextStyle(
                        color: premiumGold,
                        fontSize: 11,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Hedefin için\ntam erişim.',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  fontSize: MediaQuery.sizeOf(context).width < 360 ? 26 : 36,
                  height: 1.13,
                  letterSpacing: -.8,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Öğrenmeye odaklan. Sınırları geride bırak.',
                style: TextStyle(color: premiumMuted, height: 1.5),
              ),
              const SizedBox(height: 26),
              const _Benefit(
                icon: Icons.layers_outlined,
                title: 'Tüm konular ve öğrenme modları',
                subtitle: 'Konu ve mod sınırları kalkar.',
              ),
              const _Benefit(
                icon: Icons.auto_awesome_mosaic_outlined,
                title: 'Mozaik Atölye ve denemeler',
                subtitle: 'Tüm dersler ve Deneme 3–20 için tam erişim.',
              ),
              const _Benefit(
                icon: Icons.do_not_disturb_on_outlined,
                title: 'Reklamsız deneyim',
                subtitle: 'Premium erişimde reklam gösterilmez.',
              ),
              const SizedBox(height: 6),
              const Divider(color: Color(0xFF3C435A), height: 28),
              if (storePrice != null) ...[
                Text(
                  storePrice!,
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontSize: MediaQuery.sizeOf(context).width < 360 ? 28 : 36,
                    color: premiumGold,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.6,
                  ),
                ),
                const SizedBox(height: 6),
              ],
            ],
            const Text(
              'Tek seferlik ödeme · Abonelik yok',
              style: TextStyle(fontWeight: FontWeight.w600, height: 1.5),
            ),
            if (storePrice == null) ...[
              const SizedBox(height: 5),
              const Text(
                'Güncel fiyat mağazadan alınır.',
                style: TextStyle(
                  color: premiumMuted,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 22), action!],
          ],
        ),
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  const _Benefit({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 21, color: premiumGold),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  color: premiumMuted,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _StarsPainter extends CustomPainter {
  const _StarsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (var i = 0; i < 76; i++) {
      final x = ((i * 73 + 19) % 997) / 997 * size.width;
      final y = ((i * 137 + 43) % 991) / 991 * size.height;
      paint.color = Colors.white.withValues(alpha: i % 5 == 0 ? .5 : .17);
      canvas.drawCircle(Offset(x, y), i % 5 == 0 ? 1.3 : .7, paint);
    }
    // A quiet orbital arc, kept behind the content rather than animated.
    canvas.save();
    canvas.translate(size.width * .94, size.height * .12);
    canvas.rotate(-math.pi / 5);
    paint
      ..color = premiumGold.withValues(alpha: .09)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 250, height: 90),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StarsPainter oldDelegate) => false;
}
