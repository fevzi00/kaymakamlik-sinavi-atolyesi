import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'membership_runtime.dart';
import 'membership_screen.dart';
import 'premium_space.dart';
import 'purchase_controller.dart';

/// Local presentation preference only; never an entitlement or purchase flag.
const premiumWelcomeSeenKey = 'kaymakam.premium-welcome.v1.seen';
const yearEndWelcomeSeenKey = 'kaymakam.year-end-2026.seen';
const premiumWelcomeDelay = Duration(seconds: 90);

final _openPremiumOffers = <NavigatorState>{};

bool _hasYearEndOffer(MembershipRuntime runtime) =>
    runtime.purchases.offers.firstOrNull?.originalPrice != null;

bool get _isForeground =>
    WidgetsBinding.instance.lifecycleState == null ||
    WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

bool _canOffer(MembershipRuntime runtime, {bool automatic = true}) =>
    !runtime.hasFullStudyAccess &&
    !runtime.hasVerifiedTestPurchase &&
    (!automatic ||
        (runtime.purchases.verifiedPurchase == null &&
            !runtime.purchases.busy &&
            runtime.purchases.phase != PurchasePhase.error &&
            runtime.purchases.phase != PurchasePhase.pending));

/// Presents an offer, never a purchase. Manual entry ignores the automatic
/// presentation preference; only the store can grant paid access.
Future<bool> showPremiumOffer(
  BuildContext context, {
  MembershipRuntime? runtime,
  bool automatic = false,
  bool campaignOnly = false,
}) async {
  if (!context.mounted || !_isForeground) return false;
  final membership = runtime ?? MembershipScope.maybeOf(context);
  if (membership == null) return false;
  final navigator = Navigator.of(context);
  if (!_openPremiumOffers.add(navigator)) return false;
  VoidCallback? stopObserving;
  try {
    try {
      await membership.refresh();
    } catch (_) {
      if (automatic) return false;
    }
    if (!context.mounted ||
        !_isForeground ||
        !_canOffer(membership, automatic: automatic) ||
        ModalRoute.of(context)?.isCurrent != true) {
      return false;
    }
    if (automatic) {
      final hasCampaign = _hasYearEndOffer(membership);
      if (campaignOnly && !hasCampaign) return false;
      final seenKey = hasCampaign
          ? yearEndWelcomeSeenKey
          : premiumWelcomeSeenKey;
      final preferences = await SharedPreferences.getInstance();
      if (!context.mounted ||
          !_isForeground ||
          preferences.getBool(seenKey) == true ||
          !_canOffer(membership) ||
          ModalRoute.of(context)?.isCurrent != true) {
        return false;
      }
      if (!await preferences.setBool(seenKey, true)) return false;
    }
    if (!context.mounted ||
        !_isForeground ||
        !_canOffer(membership, automatic: automatic) ||
        ModalRoute.of(context)?.isCurrent != true) {
      return false;
    }
    final route = DialogRoute<bool>(
      context: context,
      builder: (context) => PremiumWelcomeDialog(
        storePrice: membership.purchases.offers.firstOrNull?.price,
        originalStorePrice:
            membership.purchases.offers.firstOrNull?.originalPrice,
        discountPeriod: membership.purchases.offers.firstOrNull?.discountPeriod,
      ),
    );
    var closing = false;
    void closeIfAccessChanges() {
      if (closing ||
          (!membership.hasFullStudyAccess &&
              !membership.hasVerifiedTestPurchase &&
              membership.purchases.phase != PurchasePhase.pending) ||
          !navigator.mounted ||
          !route.isActive) {
        return;
      }
      closing = true;
      if (route.isCurrent) {
        navigator.pop(false);
      } else {
        navigator.removeRoute(route, false);
      }
    }

    membership.addListener(closeIfAccessChanges);
    stopObserving = () => membership.removeListener(closeIfAccessChanges);
    final openPremium = await navigator.push(route);
    stopObserving();
    stopObserving = null;
    if (context.mounted &&
        openPremium == true &&
        _canOffer(membership, automatic: automatic)) {
      await navigator.push<void>(
        MaterialPageRoute(builder: (_) => const MembershipScreen()),
      );
    }
    return true;
  } catch (_) {
    // Preference and store failures must never block studying.
    return false;
  } finally {
    stopObserving?.call();
    _openPremiumOffers.remove(navigator);
  }
}

class PremiumWelcome extends StatefulWidget {
  final Widget child;
  const PremiumWelcome({super.key, required this.child});

  @override
  State<PremiumWelcome> createState() => _PremiumWelcomeState();
}

class _PremiumWelcomeState extends State<PremiumWelcome>
    with WidgetsBindingObserver {
  bool _scheduled = false;
  bool _ready = false, _finished = false, _attempting = false;
  late bool _active;
  int _activeSeconds = 0;
  Timer? _timer;
  MembershipRuntime? _runtime;

  @override
  void initState() {
    super.initState();
    _active = _isForeground;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _active = state == AppLifecycleState.resumed;
    _timer?.cancel();
    if (_active) _startTimer();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_scheduled) return;
    final runtime = MembershipScope.maybeOf(context);
    if (runtime == null) return;
    _scheduled = true;
    _runtime = runtime;
    WidgetsBinding.instance.addPostFrameCallback((_) => _initialize(runtime));
  }

  Future<void> _initialize(MembershipRuntime runtime) async {
    if (!mounted) return;
    _startTimer();
    try {
      // Ownership restoration starts immediately, not after the offer delay.
      await runtime.refresh();
      final preferences = await SharedPreferences.getInstance();
      if (!mounted) return;
      _ready = true;
      final hasCampaign = _hasYearEndOffer(runtime);
      _finished =
          preferences.getBool(
                hasCampaign ? yearEndWelcomeSeenKey : premiumWelcomeSeenKey,
              ) ==
              true ||
          runtime.hasFullStudyAccess ||
          runtime.purchases.verifiedPurchase != null;
      if (_finished) {
        _timer?.cancel();
      } else if (hasCampaign) {
        await _maybeShow(campaignOnly: true);
      }
    } catch (_) {
      _finished = true;
      _timer?.cancel();
    }
  }

  void _startTimer() {
    if (!mounted || !_active || _finished || _attempting) return;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_activeSeconds < premiumWelcomeDelay.inSeconds) _activeSeconds++;
      final isBeforeWelcome = _activeSeconds < premiumWelcomeDelay.inSeconds;
      final runtime = _runtime;
      if (!isBeforeWelcome || (runtime != null && _hasYearEndOffer(runtime))) {
        unawaited(_maybeShow(campaignOnly: isBeforeWelcome));
      }
    });
  }

  Future<void> _maybeShow({required bool campaignOnly}) async {
    final runtime = _runtime;
    if (!mounted ||
        !_ready ||
        !_active ||
        _finished ||
        _attempting ||
        runtime == null ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    if (runtime.hasFullStudyAccess ||
        runtime.purchases.verifiedPurchase != null) {
      _finished = true;
      _timer?.cancel();
      return;
    }
    if (!_canOffer(runtime)) return;
    _attempting = true;
    _timer?.cancel();
    _finished = await showPremiumOffer(
      context,
      runtime: runtime,
      automatic: true,
      campaignOnly: campaignOnly,
    );
    _attempting = false;
    if (mounted && !_finished) _startTimer();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class PremiumWelcomeDialog extends StatelessWidget {
  final String? storePrice;
  final String? originalStorePrice;
  final String? discountPeriod;
  const PremiumWelcomeDialog({
    super.key,
    this.storePrice,
    this.originalStorePrice,
    this.discountPeriod,
  });

  @override
  Widget build(BuildContext context) => Theme(
    data: premiumTheme(Theme.of(context)),
    child: Dialog(
      backgroundColor: premiumBackground,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 6, 0),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Sana daha geniş bir çalışma alanı',
                      style: TextStyle(color: premiumMuted, fontSize: 12),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Teklifi kapat',
                    onPressed: () => Navigator.pop(context, false),
                    icon: const Icon(Icons.close_rounded, size: 21),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                  child: PremiumOfferCard(
                    storePrice: storePrice,
                    originalStorePrice: originalStorePrice,
                    discountPeriod: discountPeriod,
                    action: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FilledButton.icon(
                          onPressed: () => Navigator.pop(context, true),
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 20,
                          ),
                          label: Text(
                            originalStorePrice == null
                                ? 'Tam Erişime geç'
                                : 'İndirimi gör',
                          ),
                        ),
                        const SizedBox(height: 4),
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Ücretsiz devam et'),
                        ),
                        if (originalStorePrice == null) ...[
                          const SizedBox(height: 6),
                          const Text(
                            'Bu sürümde ücretsiz kullanımda da reklam gösterilmiyor.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: premiumMuted,
                              fontSize: 11,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
