package com.example.kaymakam_app

import android.content.Context
import android.os.SystemClock
import android.provider.Settings
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/** An installation-local offline lease; never a transferable proof of ownership. */
class PurchaseCache(private val context: Context) {
    private val prefs get() = context.getSharedPreferences("purchase_lease", Context.MODE_PRIVATE)
    private val alias = "kaymakam_purchase_lease_v1"
    private fun key(): SecretKey {
        val store = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        (store.getKey(alias, null) as? SecretKey)?.let { return it }
        return KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore").apply {
            init(KeyGenParameterSpec.Builder(alias, KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM).setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE).build())
        }.generateKey()
    }
    private fun boot() = Settings.Global.getInt(context.contentResolver, Settings.Global.BOOT_COUNT, -1)
    fun attach(channel: MethodChannel) {
        channel.setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "clear" -> { check(prefs.edit().clear().commit()); result.success(null) }
                    "write" -> {
                        val value = requireNotNull(call.argument<String>("value"))
                        val ttl = requireNotNull(call.argument<Number>("ttlMillis")).toLong()
                        require(value.length <= 4096 && ttl in 1..86_400_000 && boot() >= 0)
                        val record = JSONObject().put("value", value).put("ttl", ttl).put("boot", boot())
                            .put("wall", System.currentTimeMillis()).put("elapsed", SystemClock.elapsedRealtime())
                        val cipher = Cipher.getInstance("AES/GCM/NoPadding").apply { init(Cipher.ENCRYPT_MODE, key()) }
                        val bytes = cipher.doFinal(record.toString().toByteArray(Charsets.UTF_8))
                        check(prefs.edit().putString("iv", Base64.encodeToString(cipher.iv, Base64.NO_WRAP))
                            .putString("data", Base64.encodeToString(bytes, Base64.NO_WRAP)).commit())
                        result.success(null)
                    }
                    "read" -> {
                        val data = prefs.getString("data", null)
                        if (data == null) { result.success(null) }
                        else {
                            val iv = Base64.decode(requireNotNull(prefs.getString("iv", null)), Base64.NO_WRAP)
                            val cipher = Cipher.getInstance("AES/GCM/NoPadding").apply { init(Cipher.DECRYPT_MODE, key(), GCMParameterSpec(128, iv)) }
                            val record = JSONObject(String(cipher.doFinal(Base64.decode(data, Base64.NO_WRAP)), Charsets.UTF_8))
                            val age = SystemClock.elapsedRealtime() - record.getLong("elapsed")
                            val wallAge = System.currentTimeMillis() - record.getLong("wall")
                            // Reboot or clock rollback requires online verification. No clock-based lease extension.
                            if (record.getInt("boot") != boot() || age < 0 || wallAge < 0 ||
                                age >= record.getLong("ttl") || wallAge >= record.getLong("ttl")) {
                                check(prefs.edit().clear().commit()); result.success(null)
                            } else result.success(mapOf("value" to record.getString("value"),
                                "remainingMillis" to minOf(record.getLong("ttl")-age, record.getLong("ttl")-wallAge)))
                        }
                    }
                    else -> result.notImplemented()
                }
            } catch (_: Exception) {
                prefs.edit().clear().commit()
                result.error("lease_unavailable", "Online verification required", null)
            }
        }
    }
}
