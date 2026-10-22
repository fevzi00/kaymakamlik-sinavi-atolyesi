import 'package:flutter/material.dart';

import 'purchase_controller.dart';
import 'membership_runtime.dart';
import 'play_purchase_gateway.dart';
import '../../core/demo_catalog.dart';

class MembershipScreen extends StatefulWidget {
  const MembershipScreen({super.key});
  @override
  State<MembershipScreen> createState() => _MembershipScreenState();
}

class _MembershipScreenState extends State<MembershipScreen> {
  bool _requestedStoreAction = false;
  late final fallbackController = PurchaseController(
    gateway: const UnavailablePurchaseGateway(),
    owner: googlePlayOwner,
    productIds: const {},
  );
  MembershipRuntime? get runtime => MembershipScope.maybeOf(context);
  PurchaseController get controller => runtime?.purchases ?? fallbackController;
  @override
  void initState() {
    super.initState();
    fallbackController.load();
  }

  @override
  void dispose() {
    fallbackController.dispose();
    super.dispose();
  }

  Future<void> startCheckout(String productId) async {
    if (runtime?.billingAvailable != true) return;
    final confirmed =
        runtime?.isAppleStore == true ||
        runtime?.isLiveBilling == true ||
        await showLicenseTestConfirmation(context);
    if (!mounted || !confirmed) return;
    setState(() => _requestedStoreAction = true);
    await controller.buy(productId);
  }

  Future<void> openReviewAccess() async {
    final current = runtime;
    if (current == null) return;
    var reviewCode = '';
    String? error;
    var busy = false;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, update) => AlertDialog(
          title: const Text('İnceleme erişimi'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Yalnız mağaza inceleme ekibine verilen kod içindir. Satın alma oluşturmaz.',
              ),
              const SizedBox(height: 16),
              TextField(
                onChanged: (value) => reviewCode = value,
                obscureText: true,
                autocorrect: false,
                enableSuggestions: false,
                maxLength: 128,
                enabled: !busy,
                decoration: InputDecoration(
                  labelText: 'İnceleme kodu',
                  errorText: error,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: busy ? null : () => Navigator.pop(dialogContext),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: busy
                  ? null
                  : () async {
                      update(() {
                        busy = true;
                        error = null;
                      });
                      try {
                        final accepted = await current.activateReviewAccess(
                          reviewCode,
                        );
                        if (!dialogContext.mounted) return;
                        if (accepted) {
                          Navigator.pop(dialogContext);
                          return;
                        }
                        update(() => error = 'Kod geçerli değil.');
                      } catch (_) {
                        if (!dialogContext.mounted) return;
                        update(
                          () =>
                              error = 'Erişim kaydedilemedi. Yeniden deneyin.',
                        );
                      }
                      if (dialogContext.mounted) update(() => busy = false);
                    },
              child: Text(busy ? 'Kontrol ediliyor…' : 'Erişimi aç'),
            ),
          ],
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Tam Erişim')),
    body: ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    'PREMIUM',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Hedefine odaklan.\nSınırları kaldır.',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              const Text('Tek paket. Tek seferlik ödeme. Abonelik yok.'),
              const SizedBox(height: 24),
              const _AccessBenefit(
                icon: Icons.layers_outlined,
                title: 'Tüm konular, altı öğrenme modu',
                subtitle: 'Ücretsiz seçkinin ötesindeki tüm sorular.',
              ),
              const _AccessBenefit(
                icon: Icons.auto_awesome_mosaic_outlined,
                title: 'Mozaik ve denemeler',
                subtitle: 'Tüm derslerde atölyeler ve bölüm denemeleri.',
              ),
              const _AccessBenefit(
                icon: Icons.block_outlined,
                title: 'Reklamsız çalışma',
                subtitle: 'Dikkatini yalnızca öğrenmeye ver.',
              ),
              const SizedBox(height: 16),
              if (runtime?.reviewAccess.active == true)
                _AccessPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Mağaza inceleme erişimi etkin. Satın alma değildir.',
                      ),
                      TextButton(
                        onPressed: () async {
                          try {
                            await runtime!.deactivateReviewAccess();
                            if (mounted) setState(() {});
                          } catch (_) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Erişim kapatılamadı. Yeniden deneyin.',
                                  ),
                                ),
                              );
                            }
                          }
                        },
                        child: const Text('İnceleme erişimini kapat'),
                      ),
                    ],
                  ),
                ),
              if (runtime?.hasVerifiedTestPurchase == true)
                _AccessPanel(
                  child: Row(
                    children: [
                      const Icon(Icons.verified_outlined),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          runtime?.isAppleStore == true
                              ? 'Test satın alımın doğrulandı\nApp Store satın alımı doğrulandı.'
                              : runtime?.isLiveBilling == true
                              ? 'Tam Erişim etkin\nGoogle Play satın alımı doğrulandı.'
                              : 'Test satın alımın doğrulandı\nGoogle Play satın alımı doğrulandı.',
                        ),
                      ),
                    ],
                  ),
                ),
              if (!controller.configured) ...[
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tam Erişim henüz satışta değil',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Bu sürümde satış henüz açılmadı. Ücretsiz önizlemeyi kullanmaya devam edebilirsin. Satış açıldığında geçerli fiyat ${runtime?.storeName ?? 'Google Play'} satın alma ekranında gösterilecek.',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (controller.configured && controller.catalogMessage != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Satın alma paketi yüklenemedi',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        Text(controller.catalogMessage!),
                        if (runtime?.testBillingAvailable == true) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Beklenen ${runtime?.storeName ?? 'Google Play'} ürün kimliği: $fullAccessProductId',
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              for (final offer in controller.offers)
                _AccessPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tam Erişim',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        offer.price,
                        style: Theme.of(context).textTheme.displaySmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        offer.terms,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (runtime?.testBillingAvailable == true) ...[
                        const SizedBox(height: 16),
                        Text(
                          runtime?.isAppleStore == true
                              ? 'TestFlight satın almaları Apple sandbox ortamındadır.'
                              : 'Lisans testi · Google Play ekranında test kartı görünmüyorsa işlemi iptal et.',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed:
                              controller.canBuy &&
                                  runtime?.billingAvailable == true &&
                                  runtime?.hasVerifiedTestPurchase != true
                              ? () => startCheckout(offer.id)
                              : null,
                          child: Text(
                            runtime?.hasVerifiedTestPurchase == true
                                ? 'Tam Erişim doğrulandı'
                                : runtime?.testBillingAvailable == true
                                ? 'Test satın alımını başlat'
                                : 'Satın al',
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Ödeme ${runtime?.storeName ?? 'Google Play'} üzerinden yapılır.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              if (controller.busy)
                const Center(child: CircularProgressIndicator()),
              if (controller.message != null &&
                  (_requestedStoreAction ||
                      controller.phase == PurchasePhase.error ||
                      controller.phase == PurchasePhase.pending))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(controller.message!),
                  ),
                ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: controller.canRestore
                    ? () async {
                        setState(() => _requestedStoreAction = true);
                        await controller.restore();
                      }
                    : null,
                icon: const Icon(Icons.restore),
                label: const Text('Satın alımları geri yükle'),
              ),
              if (!controller.configured)
                const Text(
                  'Geri yükleme, mağaza bağlantısı kullanıma açıldığında etkinleşir.',
                ),
              if (controller.configured &&
                  (controller.offers.isEmpty ||
                      controller.catalogMessage != null ||
                      controller.phase == PurchasePhase.error))
                TextButton(
                  onPressed: controller.busy ? null : controller.load,
                  child: const Text('Paketleri yeniden yükle'),
                ),
              const SizedBox(height: 12),
              Text(
                'Uygulama hesabı gerekmez. Yeniden kurulumda satın aldığın ${runtime?.storeName ?? 'Google Play'} hesabıyla geri yükleyebilirsin. Çalışma geçmişin cihazında saklanır.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              const Divider(),
              if (runtime?.reviewAccess.configured == true &&
                  runtime?.reviewAccess.active != true)
                TextButton(
                  onPressed: openReviewAccess,
                  child: const Text('İnceleme erişimi'),
                ),
              const ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text('Ücretsiz neler var?'),
                childrenPadding: EdgeInsets.only(bottom: 16),
                children: [
                  Text(demoDescription),
                  SizedBox(height: 12),
                  Text(freeWorkshopDescription),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Bu sürümde ücretsiz kullanımda da reklam gösterilmiyor.',
                  style: TextStyle(fontSize: 12),
                ),
              ),
              if (runtime?.demoLimitsEnabled == true)
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text(
                    runtime?.isLiveBilling == true
                        ? 'Erişim bilgileri'
                        : 'Test sürümü bilgileri',
                  ),
                  children: [
                    Text(
                      runtime?.isAppleStore == true
                          ? 'Tam Erişim her uygulama açılışında internetle yeniden doğrulanır. İade doğrulandığında erişim kaldırılır. Yerel geçmişin ve yedeklerin silinmez.'
                          : 'Doğrulanan Tam Erişim bu cihazda en fazla 24 saat çevrimdışı kullanılabilir. Süre dolduğunda veya telefon yeniden başlatıldığında internet gerekir. İade veya hesap değişikliği doğrulandığında erişim kaldırılır. Yerel geçmişin ve yedeklerin silinmez.',
                    ),
                    if (runtime?.testBillingAvailable == true)
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Demoyu önizle · test'),
                        subtitle: const Text(
                          'Satın alımın korunur. Kapatınca doğrulanmış Tam Erişim durumuna dönersin.',
                        ),
                        value: runtime!.demoPreview,
                        onChanged: runtime!.setDemoPreview,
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

class _AccessBenefit extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  const _AccessBenefit({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _AccessPanel extends StatelessWidget {
  final Widget child;
  const _AccessPanel({required this.child});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(vertical: 6),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.primaryContainer,
      border: Border.all(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: .3),
      ),
      borderRadius: BorderRadius.circular(20),
    ),
    child: child,
  );
}

/// Self-check only, not a guarantee of free billing. The Play purchase sheet
/// must show a Google test instrument; the app cannot identify license testers.
Future<bool> showLicenseTestConfirmation(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Yalnız Google Play lisans testi'),
        content: const Text(
          'Telefondaki satın alma hesabı Play Console lisans testine tanımlı olmalı. Sonraki Google Play ekranında yalnız test kartını seç. Gerçek kart, operatör ödemesi veya başka gerçek ödeme yöntemi görünürse işlemi iptal et. Bu test sürümü tek başına ücretsiz ödeme garantisi vermez.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Test kartını kontrol edeceğim'),
          ),
        ],
      ),
    ) ??
    false;
