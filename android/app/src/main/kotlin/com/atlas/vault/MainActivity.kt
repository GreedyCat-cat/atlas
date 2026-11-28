package com.atlas.vault

import android.content.Intent
import android.os.Build
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import com.atlas.vault.autofill.AutofillBridge
import com.atlas.vault.files.FilesBridge
import com.atlas.vault.packages.InstalledAppsBridge
import com.atlas.vault.platform.AppBridge
import com.atlas.vault.platform.LifecycleBridge
import com.atlas.vault.security.SecurityBridge

/**
 * Atlas 主 Activity。
 *
 * 选用 [FlutterFragmentActivity] 是因为 `androidx.biometric.BiometricPrompt` 需要一个
 * `FragmentActivity` 宿主；本类同时承载全局 FLAG_SECURE 与前后台事件转发。
 */
class MainActivity : FlutterFragmentActivity() {

    private lateinit var securityBridge: SecurityBridge
    private lateinit var lifecycleBridge: LifecycleBridge
    private lateinit var appBridge: AppBridge
    private lateinit var installedAppsBridge: InstalledAppsBridge
    private lateinit var autofillBridge: AutofillBridge
    private lateinit var filesBridge: FilesBridge

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        securityBridge = SecurityBridge(this, flutterEngine.dartExecutor.binaryMessenger)
        lifecycleBridge = LifecycleBridge(this, flutterEngine.dartExecutor.binaryMessenger)
        appBridge = AppBridge(this, flutterEngine.dartExecutor.binaryMessenger)
        installedAppsBridge = InstalledAppsBridge(
            this,
            flutterEngine.dartExecutor.binaryMessenger,
        )
        autofillBridge = AutofillBridge(this, flutterEngine.dartExecutor.binaryMessenger)
        filesBridge = FilesBridge(this, flutterEngine.dartExecutor.binaryMessenger)

        applyFlagSecure(securityBridge.isFlagSecureEnabled())
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            setRecentsScreenshotEnabled(false)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (::filesBridge.isInitialized && filesBridge.onActivityResult(requestCode, resultCode, data)) {
            return
        }
        super.onActivityResult(requestCode, resultCode, data)
    }

    override fun onDestroy() {
        if (::installedAppsBridge.isInitialized) {
            installedAppsBridge.dispose()
        }
        if (::autofillBridge.isInitialized) {
            autofillBridge.dispose()
        }
        if (::filesBridge.isInitialized) {
            filesBridge.dispose()
        }
        if (::appBridge.isInitialized) {
            appBridge.dispose()
        }
        super.onDestroy()
    }

    private fun applyFlagSecure(enabled: Boolean) {
        runOnUiThread {
            if (enabled) {
                window.addFlags(android.view.WindowManager.LayoutParams.FLAG_SECURE)
            } else {
                window.clearFlags(android.view.WindowManager.LayoutParams.FLAG_SECURE)
            }
        }
    }

    override fun onStart() {
        super.onStart()
        if (::lifecycleBridge.isInitialized) {
            lifecycleBridge.send("foregrounded")
        }
    }

    override fun onStop() {
        if (::lifecycleBridge.isInitialized) {
            lifecycleBridge.send("backgrounded")
        }
        super.onStop()
    }
}
