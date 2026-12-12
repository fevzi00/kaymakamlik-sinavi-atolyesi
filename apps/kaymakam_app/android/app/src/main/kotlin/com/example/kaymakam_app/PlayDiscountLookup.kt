package com.example.kaymakam_app

import android.content.Context
import android.os.Handler
import android.os.Looper
import com.android.billingclient.api.BillingClient
import com.android.billingclient.api.BillingClientStateListener
import com.android.billingclient.api.BillingResult
import com.android.billingclient.api.PendingPurchasesParams
import com.android.billingclient.api.ProductDetails
import com.android.billingclient.api.QueryProductDetailsParams
import io.flutter.plugin.common.MethodChannel

private const val FULL_ACCESS_PRODUCT = "ksatolye_full_access"
private const val STANDARD_OPTION = "standard"
private const val YEAR_END_OFFER = "yilsonu-2026"
private const val QUERY_TIMEOUT_MS = 5_000L

internal class PlayDiscountLookup(private val context: Context) {
    fun attach(channel: MethodChannel) {
        channel.setMethodCallHandler { call, result ->
            val productId = (call.arguments as? Map<*, *>)?.get("productId")
            when {
                call.method != "getOneTimeDiscount" -> result.notImplemented()
                productId != FULL_ACCESS_PRODUCT -> result.success(null)
                else -> query(result)
            }
        }
    }

    private fun query(result: MethodChannel.Result) {
        // The Flutter plugin continues to handle all purchases with its existing client.
        val client = try {
            BillingClient.newBuilder(context)
                .setListener { _, _ -> }
                .enablePendingPurchases(
                    PendingPurchasesParams.newBuilder().enableOneTimeProducts().build(),
                )
                .build()
        } catch (_: RuntimeException) {
            result.success(null)
            return
        }

        val main = Handler(Looper.getMainLooper())
        var finished = false
        fun finish(offer: Map<String, Any>?) {
            if (finished) return
            finished = true
            main.removeCallbacksAndMessages(null)
            try {
                client.endConnection()
            } catch (_: RuntimeException) {
                // Leave the existing Flutter checkout available if the lookup client is lost.
            }
            result.success(offer)
        }

        val product = QueryProductDetailsParams.Product.newBuilder()
            .setProductId(FULL_ACCESS_PRODUCT)
            .setProductType(BillingClient.ProductType.INAPP)
            .build()
        val query = QueryProductDetailsParams.newBuilder().setProductList(listOf(product)).build()

        main.postDelayed({ finish(null) }, QUERY_TIMEOUT_MS)
        try {
            client.startConnection(
                object : BillingClientStateListener {
                    override fun onBillingSetupFinished(setup: BillingResult) {
                        main.post {
                            if (finished) return@post
                            if (setup.responseCode != BillingClient.BillingResponseCode.OK) {
                                finish(null)
                                return@post
                            }
                            try {
                                client.queryProductDetailsAsync(query) { status, products ->
                                    main.post {
                                        finish(
                                            if (status.responseCode == BillingClient.BillingResponseCode.OK) {
                                                products.productDetailsList
                                                    .firstOrNull { it.productId == FULL_ACCESS_PRODUCT }
                                                    ?.let(::discount)
                                            } else {
                                                null
                                            },
                                        )
                                    }
                                }
                            } catch (_: RuntimeException) {
                                finish(null)
                            }
                        }
                    }

                    override fun onBillingServiceDisconnected() {
                        main.post { finish(null) }
                    }
                },
            )
        } catch (_: RuntimeException) {
            finish(null)
        }
    }

    private fun discount(product: ProductDetails): Map<String, Any>? {
        val standardOffers = product.oneTimePurchaseOfferDetailsList.orEmpty().filter {
            it.purchaseOptionId == STANDARD_OPTION && it.rentalDetails == null
        }
        val offer = standardOffers.firstOrNull { it.offerId == YEAR_END_OFFER } ?: return null
        val offerToken = offer.offerToken
        val formattedPrice = offer.formattedPrice
        val currencyCode = offer.priceCurrencyCode
        val priceMicros = offer.priceAmountMicros
        if (offerToken.isNullOrBlank() || formattedPrice.isNullOrBlank() ||
            currencyCode.isNullOrBlank() || priceMicros <= 0
        ) {
            return null
        }

        val regular = standardOffers.firstOrNull {
            it.offerId.isNullOrEmpty() && it.priceCurrencyCode == currencyCode
        }
        if (regular != null && priceMicros >= regular.priceAmountMicros) return null

        return buildMap {
            put("offerToken", offerToken)
            put("formattedPrice", formattedPrice)
            put("priceMicros", priceMicros)
            put("currencyCode", currencyCode)
            if (regular != null) {
                put("regularFormattedPrice", regular.formattedPrice)
                put("regularPriceMicros", regular.priceAmountMicros)
            }
            offer.validTimeWindow?.let { window ->
                window.startTimeMillis?.let { put("startTimeMillis", it) }
                window.endTimeMillis?.let { put("endTimeMillis", it) }
            }
        }
    }
}
