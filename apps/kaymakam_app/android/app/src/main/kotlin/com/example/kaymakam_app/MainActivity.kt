package com.example.kaymakam_app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.app.Activity
import android.content.Intent

class MainActivity : FlutterActivity() {
    private var pendingSave: MethodChannel.Result? = null
    private var pendingText: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        PurchaseCache(this).attach(MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kaymakam/purchase_cache"))
        PlayDiscountLookup(applicationContext).attach(
            MethodChannel(
                flutterEngine.dartExecutor.binaryMessenger,
                "com.serenaedtech.kaymakam/play_offers",
            ),
        )
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kaymakam/app_info")
            .setMethodCallHandler { call, result ->
                if (call.method != "read") {
                    result.notImplemented()
                } else {
                    try {
                        val info = packageManager.getPackageInfo(packageName, 0)
                        val code = if (android.os.Build.VERSION.SDK_INT >= 28) info.longVersionCode else {
                            @Suppress("DEPRECATION")
                            info.versionCode.toLong()
                        }
                        result.success(mapOf("version" to info.versionName, "build" to code.toString()))
                    } catch (_: Exception) {
                        result.error("unavailable", "Version information unavailable", null)
                    }
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kaymakam/study_backup")
            .setMethodCallHandler { call, result ->
                if (call.method != "save") {
                    result.notImplemented()
                } else if (pendingSave != null) {
                    result.error("busy", "A save is already pending", null)
                } else {
                    val text = call.argument<String>("text")
                    if (text == null || text.toByteArray(Charsets.UTF_8).size > 20 * 1024 * 1024) {
                        result.error("invalid", "Invalid backup size", null)
                    } else {
                        pendingSave = result
                        pendingText = text
                        try {
                            startActivityForResult(Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                                addCategory(Intent.CATEGORY_OPENABLE)
                                type = "application/json"
                                putExtra(Intent.EXTRA_TITLE, "kaymakam-calisma-${System.currentTimeMillis()}.json")
                            }, 7104)
                        } catch (_: Exception) {
                            pendingSave = null
                            pendingText = null
                            result.error("save_unavailable", "Cannot open document picker", null)
                        }
                    }
                }
            }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != 7104) return
        val result = pendingSave ?: return
        val text = pendingText
        pendingSave = null
        pendingText = null
        if (resultCode != Activity.RESULT_OK) {
            result.success(false)
            return
        }
        try {
            val uri = requireNotNull(data?.data)
            requireNotNull(contentResolver.openOutputStream(uri, "wt")).use {
                it.write(requireNotNull(text).toByteArray(Charsets.UTF_8))
            }
            result.success(true)
        } catch (_: Exception) {
            result.error("save_failed", "Backup could not be written", null)
        }
    }
}
