package com.atlas.vault.platform

import android.app.Activity
import android.content.Intent
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * 应用级原生操作：`atlas/app`。
 *
 * 目前只有 `restart`：恢复备份后旧进程仍持有被替换的数据库句柄，
 * 主动重启可释放所有文件句柄与内存密钥。
 */
class AppBridge(
    private val activity: Activity,
    messenger: BinaryMessenger,
) {

    private val channel = MethodChannel(messenger, "atlas/app")

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "restart" -> {
                    result.success(null)
                    restart()
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun restart() {
        val intent = Intent(activity, activity.javaClass).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK)
        }
        activity.startActivity(intent)
        activity.finish()
        Runtime.getRuntime().exit(0)
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
    }
}
