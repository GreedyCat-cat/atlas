package com.atlas.vault.autofill

import android.app.Activity
import com.atlas.vault.widget.AtlasWidgetRefresher
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * `atlas/autofill` 通道：金库解锁后把「包名 → 账号/密码」的内存副本推给原生，
 * 供 AutofillService 与速查浮窗使用；锁定时调用 `clearCache`。
 */
class AutofillBridge(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(messenger, "atlas/autofill")

    init {
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "updateCache" -> {
                val raw = call.argument<List<Map<String, Any?>>>("entries") ?: emptyList()
                AutofillCache.replace(
                    raw.mapNotNull { item ->
                        val pkg = item["packageName"] as? String
                        if (pkg.isNullOrBlank()) {
                            null
                        } else {
                            AutofillCache.Entry(
                                packageName = pkg,
                                alias = (item["alias"] as? String).orEmpty(),
                                username = item["username"] as? String,
                                password = item["password"] as? String,
                            )
                        }
                    },
                )
                AtlasWidgetRefresher.refresh(activity)
                result.success(true)
            }

            "clearCache" -> {
                AutofillCache.clear()
                AtlasWidgetRefresher.refresh(activity)
                result.success(true)
            }

            else -> result.notImplemented()
        }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        AutofillCache.clear()
        AtlasWidgetRefresher.refresh(activity)
    }
}
