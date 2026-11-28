package com.atlas.vault.packages

import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.util.concurrent.Executors

/**
 * `atlas/packages` 通道：读取本机已安装应用与高清图标，并缓存到应用私有目录。
 *
 * 隐私约束：
 * - 仅通过 `<queries>` 声明的 LAUNCHER intent 枚举，不申请 QUERY_ALL_PACKAGES；
 * - 图标缓存位于 filesDir/app_icons，属于金库资产，生命周期由金库控制；
 * - 列表与图标解码都在单线程池执行，避免阻塞 UI。
 */
class InstalledAppsBridge(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(messenger, "atlas/packages")
    private val executor = Executors.newSingleThreadExecutor()
    private val iconDir: File = File(activity.filesDir, ICON_DIR).apply { mkdirs() }

    init {
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "listInstalledApps" -> {
                val includeSystem = call.argument<Boolean>("includeSystem") ?: false
                executor.execute {
                    val apps = runCatching { queryApps(includeSystem) }.getOrElse { emptyList() }
                    activity.runOnUiThread { result.success(apps) }
                }
            }

            "loadIcon" -> {
                val packageName = call.argument<String>("packageName").orEmpty()
                val sizePx = (call.argument<Int>("sizePx") ?: DEFAULT_ICON_SIZE).coerceIn(48, 512)
                executor.execute {
                    val bytes = runCatching { loadIconBytes(packageName, sizePx) }.getOrNull()
                    activity.runOnUiThread {
                        if (bytes == null) {
                            result.success(null)
                        } else {
                            result.success(bytes)
                        }
                    }
                }
            }

            "currentForegroundPackage" -> result.success(currentForegroundPackage())

            else -> result.notImplemented()
        }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        executor.shutdownNow()
    }

    /** 清理图标缓存（金库销毁或换库时调用）。 */
    fun clearIconCache() {
        iconDir.listFiles()?.forEach { it.delete() }
    }

    private fun queryApps(includeSystem: Boolean): List<Map<String, Any?>> {
        val pm = activity.packageManager
        val intent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        val resolved = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.queryIntentActivities(intent, PackageManager.ResolveInfoFlags.of(0))
        } else {
            @Suppress("DEPRECATION")
            pm.queryIntentActivities(intent, 0)
        }
        val selfPackage = activity.packageName
        return resolved.asSequence()
            .mapNotNull { info ->
                val pkg = info.activityInfo?.packageName ?: return@mapNotNull null
                if (pkg == selfPackage) return@mapNotNull null
                val appInfo = info.activityInfo.applicationInfo ?: return@mapNotNull null
                val isSystem = (appInfo.flags and android.content.pm.ApplicationInfo.FLAG_SYSTEM) != 0
                if (isSystem && !includeSystem) return@mapNotNull null
                mapOf<String, Any?>(
                    "packageName" to pkg,
                    "label" to info.loadLabel(pm).toString(),
                    "isSystem" to isSystem,
                )
            }
            .distinctBy { it["packageName"] as String }
            .sortedBy { (it["label"] as String).lowercase() }
            .toList()
    }

    private fun loadIconBytes(packageName: String, sizePx: Int): ByteArray? {
        val cached = File(iconDir, "${packageName.replace('/', '_')}_$sizePx.png")
        if (cached.exists()) return cached.readBytes()

        val drawable = activity.packageManager.getApplicationIcon(packageName)
        val bitmap = drawable.toBitmap(sizePx)
        val output = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.PNG, 100, output)
        bitmap.recycle()
        val bytes = output.toByteArray()
        cached.writeBytes(bytes)
        return bytes
    }

    private fun Drawable.toBitmap(sizePx: Int): Bitmap {
        if (this is BitmapDrawable && bitmap != null) {
            return Bitmap.createScaledBitmap(bitmap, sizePx, sizePx, true)
        }
        val bitmap = Bitmap.createBitmap(sizePx, sizePx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        setBounds(0, 0, sizePx, sizePx)
        draw(canvas)
        return bitmap
    }

    /**
     * 前台包名。Android 10+ 需要 PACKAGE_USAGE_STATS 才能读取，未授权时返回 null，
     * 调用方（速查浮窗）退回展示置顶卡片。
     */
    private fun currentForegroundPackage(): String? {
        return runCatching {
            val usage = activity.getSystemService(android.content.Context.USAGE_STATS_SERVICE)
                as? android.app.usage.UsageStatsManager ?: return null
            val now = System.currentTimeMillis()
            val stats = usage.queryUsageStats(
                android.app.usage.UsageStatsManager.INTERVAL_DAILY,
                now - 60_000,
                now,
            ) ?: return null
            stats.maxByOrNull { it.lastTimeUsed }?.packageName
        }.getOrNull()
    }

    companion object {
        private const val ICON_DIR = "app_icons"
        private const val DEFAULT_ICON_SIZE = 144
    }
}
