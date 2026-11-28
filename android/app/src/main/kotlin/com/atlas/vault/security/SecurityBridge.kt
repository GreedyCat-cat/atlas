package com.atlas.vault.security

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.os.Build
import android.os.PersistableBundle
import android.view.WindowManager
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricPrompt
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import javax.crypto.Cipher

/**
 * `atlas/security` 通道。
 *
 * 方法：
 * - `setFlagSecure(enabled)`            全局防截屏开关（持久化，默认 true）
 * - `isFlagSecureEnabled`               读取当前设置
 * - `copySensitive(text)`              写入剪贴板并打上 IS_SENSITIVE 标记
 * - `clearClipboard`                   立即清空剪贴板
 * - `isBiometricAvailable`             是否存在 Class 3（Strong）生物识别
 * - `authenticate(reason)`             纯身份校验（不做密钥操作）
 * - `wrapDekForBiometric(vaultId, dekHex)`   通过生物识别把 DEK 封装进 Keystore
 * - `unwrapDekWithBiometric(vaultId, reason)` 生物识别解封 DEK，返回 hex
 * - `forgetBiometricDek(vaultId)`      失效时清除
 * - `moveToBackground`                 回到桌面（用于“立即锁定”）
 */
class SecurityBridge(
    private val activity: FlutterFragmentActivity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(messenger, "atlas/security")
    private val prefs = activity.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
    private val biometricKeyStore = BiometricKeyStore(activity)
    private var activePrompt: BiometricPrompt? = null

    init {
        channel.setMethodCallHandler(this)
    }

    fun isFlagSecureEnabled(): Boolean = prefs.getBoolean(PREF_FLAG_SECURE, true)

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "setFlagSecure" -> {
                val enabled = call.argument<Boolean>("enabled") ?: true
                prefs.edit().putBoolean(PREF_FLAG_SECURE, enabled).apply()
                applyFlagSecure(enabled)
                result.success(true)
            }

            "isFlagSecureEnabled" -> result.success(isFlagSecureEnabled())

            "copySensitive" -> {
                val text = call.argument<String>("text").orEmpty()
                result.success(copySensitive(text))
            }

            "clearClipboard" -> {
                clearClipboard()
                result.success(true)
            }

            "clearClipboardIfMatches" -> {
                val text = call.argument<String>("text").orEmpty()
                result.success(clearClipboardIfMatches(text))
            }

            "isBiometricAvailable" -> result.success(hasStrongBiometric())

            "authenticate" -> authenticate(call.argument<String>("reason").orEmpty(), result)

            "wrapDekForBiometric" -> {
                val vaultId = call.argument<String>("vaultId").orEmpty()
                val dek = call.argument<ByteArray>("dek")
                wrapDek(vaultId, dek, result)
            }

            "unwrapDekWithBiometric" -> {
                val vaultId = call.argument<String>("vaultId").orEmpty()
                val reason = call.argument<String>("reason").orEmpty()
                unwrapDek(vaultId, reason, result)
            }

            "hasBiometricDek" -> {
                val vaultId = call.argument<String>("vaultId").orEmpty()
                result.success(biometricKeyStore.load(vaultId) != null)
            }

            "forgetBiometricDek" -> {
                biometricKeyStore.forget(call.argument<String>("vaultId").orEmpty())
                result.success(true)
            }

            "moveToBackground" -> {
                activity.moveTaskToBack(true)
                result.success(true)
            }

            else -> result.notImplemented()
        }
    }

    private fun applyFlagSecure(enabled: Boolean) {
        activity.runOnUiThread {
            if (enabled) {
                activity.window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
            } else {
                activity.window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                activity.setRecentsScreenshotEnabled(!enabled)
            }
        }
    }

    private fun hasStrongBiometric(): Boolean =
        BiometricManager.from(activity)
            .canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_STRONG) ==
            BiometricManager.BIOMETRIC_SUCCESS

    private fun copySensitive(text: String): Boolean {
        val manager = activity.getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager
            ?: return false
        val clip = ClipData.newPlainText(CLIP_LABEL, text)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            clip.description.extras = PersistableBundle().apply {
                putBoolean(EXTRA_IS_SENSITIVE, true)
            }
        }
        manager.setPrimaryClip(clip)
        return true
    }

    private fun clearClipboard() {
        val manager = activity.getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager
            ?: return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            manager.clearPrimaryClip()
        } else {
            manager.setPrimaryClip(ClipData.newPlainText("", ""))
        }
    }

    /** 仅当剪贴板内容仍是 Atlas 写入的那一份时才清空，避免误删用户后来复制的内容。 */
    private fun clearClipboardIfMatches(expected: String): Boolean {
        val manager = activity.getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager
            ?: return false
        val clip = manager.primaryClip ?: return false
        if (clip.itemCount == 0) return false
        val current = clip.getItemAt(0).coerceToText(activity)?.toString() ?: return false
        if (current != expected) return false
        clearClipboard()
        return true
    }

    private fun authenticate(reason: String, result: MethodChannel.Result) {
        if (!hasStrongBiometric()) {
            result.success(false)
            return
        }
        var replied = false
        val prompt = BiometricPrompt(
            activity,
            activity.mainExecutor,
            object : BiometricPrompt.AuthenticationCallback() {
                override fun onAuthenticationSucceeded(
                    authResult: BiometricPrompt.AuthenticationResult,
                ) {
                    if (replied) return
                    replied = true
                    result.success(true)
                }

                override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
                    if (replied) return
                    replied = true
                    result.success(false)
                }

                override fun onAuthenticationFailed() {
                    // 单次指纹不匹配，系统会允许重试，这里不结束调用。
                }
            },
        )
        activePrompt = prompt
        prompt.authenticate(promptInfo(reason))
    }

    private fun wrapDek(vaultId: String, dek: ByteArray?, result: MethodChannel.Result) {
        if (!hasStrongBiometric()) {
            result.error("BIOMETRIC_UNAVAILABLE", "设备不支持 Class 3 生物识别", null)
            return
        }
        if (dek == null || dek.size != 32) {
            result.error("INVALID_DEK", "DEK 必须为 32 字节", null)
            return
        }
        try {
            val cipher = biometricKeyStore.newEncryptCipher()
            promptForCipher(cipher, "启用生物识别快捷解锁", result) { authorized ->
                val ciphertext = authorized.doFinal(dek)
                biometricKeyStore.store(vaultId, authorized.iv, ciphertext)
                result.success(true)
            }
        } catch (error: Exception) {
            if (error.isKeyInvalidated()) {
                biometricKeyStore.forget(vaultId)
                result.error("BIOMETRIC_INVALIDATED", "生物识别凭据已变更，请用主密码重新绑定", null)
            } else {
                result.error("BIOMETRIC_ERROR", error.message.orEmpty(), null)
            }
        } finally {
            dek.fill(0)
        }
    }

    private fun unwrapDek(vaultId: String, reason: String, result: MethodChannel.Result) {
        if (!hasStrongBiometric()) {
            result.error("BIOMETRIC_UNAVAILABLE", "设备不支持 Class 3 生物识别", null)
            return
        }
        val record = biometricKeyStore.load(vaultId)
        if (record == null) {
            result.error("BIOMETRIC_NOT_ENROLLED", "该金库尚未绑定生物识别", null)
            return
        }
        try {
            val cipher = biometricKeyStore.newDecryptCipher(record.iv)
            promptForCipher(cipher, reason, result) { authorized ->
                val plain = authorized.doFinal(record.ciphertext)
                result.success(plain)
                plain.fill(0)
            }
        } catch (error: Exception) {
            if (error.isKeyInvalidated()) {
                biometricKeyStore.forget(vaultId)
                result.error("BIOMETRIC_INVALIDATED", "生物识别凭据已变更，请用主密码解锁", null)
            } else {
                result.error("BIOMETRIC_ERROR", error.message.orEmpty(), null)
            }
        }
    }

    private fun promptForCipher(
        cipher: Cipher,
        reason: String,
        result: MethodChannel.Result,
        onAuthorized: (Cipher) -> Unit,
    ) {
        var replied = false
        val prompt = BiometricPrompt(
            activity,
            activity.mainExecutor,
            object : BiometricPrompt.AuthenticationCallback() {
                override fun onAuthenticationSucceeded(
                    authResult: BiometricPrompt.AuthenticationResult,
                ) {
                    if (replied) return
                    val authorized = authResult.cryptoObject?.cipher
                    if (authorized == null) {
                        replied = true
                        result.error("BIOMETRIC_ERROR", "系统未返回已授权的 Cipher", null)
                        return
                    }
                    replied = true
                    try {
                        onAuthorized(authorized)
                    } catch (error: Exception) {
                        result.error("BIOMETRIC_CRYPTO_ERROR", error.message.orEmpty(), null)
                    }
                }

                override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
                    if (replied) return
                    replied = true
                    result.error("BIOMETRIC_CANCELLED", errString.toString(), errorCode)
                }

                override fun onAuthenticationFailed() {
                    // 允许重试。
                }
            },
        )
        activePrompt = prompt
        prompt.authenticate(promptInfo(reason), BiometricPrompt.CryptoObject(cipher))
    }

    private fun promptInfo(reason: String): BiometricPrompt.PromptInfo =
        BiometricPrompt.PromptInfo.Builder()
            .setTitle("Atlas 金库")
            .setSubtitle(reason)
            .setAllowedAuthenticators(BiometricManager.Authenticators.BIOMETRIC_STRONG)
            .setNegativeButtonText("使用主密码")
            .setConfirmationRequired(false)
            .build()

    companion object {
        private const val PREFS = "atlas_security"
        private const val PREF_FLAG_SECURE = "flag_secure"
        private const val CLIP_LABEL = "Atlas"
        private const val EXTRA_IS_SENSITIVE = "android.content.extra.IS_SENSITIVE"
    }
}
