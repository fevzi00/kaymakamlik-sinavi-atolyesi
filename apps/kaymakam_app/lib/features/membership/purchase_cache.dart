import 'dart:convert';

import 'package:flutter/services.dart';

import 'purchase_controller.dart';
import 'play_purchase_gateway.dart';

abstract interface class PurchaseCache {
  Future<VerifiedPurchase?> read();
  Future<void> write(VerifiedPurchase? purchase);
}

/// Android Keystore authenticated encryption. Not in study backups or cloud.
/// No raw Play token, Google identity or payment details are persisted here.
class AndroidPurchaseCache implements PurchaseCache {
  static const channel = MethodChannel('kaymakam/purchase_cache');
  const AndroidPurchaseCache();
  @override
  Future<VerifiedPurchase?> read() async {
    final raw = await channel.invokeMapMethod<String, dynamic>('read');
    if (raw == null) return null;
    final data = jsonDecode(raw['value'] as String) as Map<String, dynamic>;
    final issued = DateTime.parse(data['verifiedAt'] as String);
    var expires = DateTime.parse(data['expiresAt'] as String);
    final now = DateTime.now();
    final remaining = raw['remainingMillis'] as int;
    if (remaining <= 0 ||
        remaining > const Duration(hours: 24).inMilliseconds) {
      return null;
    }
    final monotonicEnd = now.add(Duration(milliseconds: remaining));
    if (monotonicEnd.isBefore(expires)) expires = monotonicEnd;
    if (data['productId'] != fullAccessProductId ||
        data['owner'] != googlePlayOwner ||
        now.isBefore(issued) ||
        !expires.isAfter(now) ||
        expires.difference(issued) > const Duration(hours: 24)) {
      return null;
    }
    return VerifiedPurchase(
      owner: googlePlayOwner,
      productId: fullAccessProductId,
      transactionId: data['transactionId'] as String,
      verifiedAt: issued,
      expiresAt: expires,
    );
  }

  @override
  Future<void> write(VerifiedPurchase? purchase) async {
    final issued = purchase?.verifiedAt, expires = purchase?.expiresAt;
    final ttl = expires?.difference(DateTime.now()).inMilliseconds ?? 0;
    if (purchase == null ||
        issued == null ||
        expires == null ||
        ttl <= 0 ||
        ttl > const Duration(hours: 24).inMilliseconds) {
      await channel.invokeMethod<void>('clear');
      return;
    }
    await channel.invokeMethod<void>('write', {
      'ttlMillis': ttl,
      'value': jsonEncode({
        'owner': purchase.owner,
        'productId': purchase.productId,
        'transactionId': purchase.transactionId,
        'verifiedAt': issued.toIso8601String(),
        'expiresAt': expires.toIso8601String(),
      }),
    });
  }
}
