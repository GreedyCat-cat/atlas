package com.atlas.vault.tile

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.PersistableBundle
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import android.widget.Toast
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricPrompt
import androidx.fragment.app.FragmentActivity
import com.atlas.vault.autofill.AutofillCache

/**
 * 「Atlas 速查」透明浮窗：鉴权 → 展示内存中的前若干条账号 → 点击复制。
 *
 * 安全约束：
 * - 窗口同样开启 FLAG_SECURE；
 * - 仅当金库处于解锁态（AutofillCache.isUnlocked）且生物识别通过才展示内容；
 * - 复制后 30 秒自动清空剪贴板。
 */
class QuickOverlayActivity : FragmentActivity() {

    private val handler = Handler(Looper.getMainLooper())
    private var clearRunnable: Runnable? = null
    private var contentContainer: LinearLayout? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(20), dp(28), dp(20), dp(20))
            setBackgroundColor(Color.parseColor("#CC0F172A"))
            gravity = Gravity.CENTER_HORIZONTAL
        }

        val title = TextView(this).apply {
            text = "Atlas 速查"
            setTextColor(Color.WHITE)
            textSize = 18f
            typeface = Typeface.DEFAULT_BOLD
        }
        root.addView(title)

        contentContainer = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(0, dp(16), 0, 0)
        }
        root.addView(
            ScrollView(this).apply {
                addView(contentContainer)
            },
        )

        setContentView(root)
        authenticateThenRender()
    }

    override fun onDestroy() {
        clearRunnable?.let { handler.removeCallbacks(it) }
        super.onDestroy()
    }

    private fun authenticateThenRender() {
        if (!AutofillCache.isUnlocked) {
            renderMessage("请先解锁 Atlas")
            return
        }
        val canAuth = BiometricManager.from(this)
            .canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_STRONG) ==
            BiometricManager.BIOMETRIC_SUCCESS
        if (!canAuth) {
            renderMessage("设备未配置生物识别，请打开 Atlas 查看")
            return
        }

        val prompt = BiometricPrompt(
            this,
            mainExecutor,
            object : BiometricPrompt.AuthenticationCallback() {
                override fun onAuthenticationSucceeded(
                    result: BiometricPrompt.AuthenticationResult,
                ) {
                    renderEntries()
                }

                override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
                    renderMessage("未通过验证")
                }
            },
        )
        prompt.authenticate(
            BiometricPrompt.PromptInfo.Builder()
                .setTitle("Atlas 速查")
                .setSubtitle("验证后显示最近账号")
                .setAllowedAuthenticators(BiometricManager.Authenticators.BIOMETRIC_STRONG)
                .setNegativeButtonText("取消")
                .build(),
        )
    }

    private fun renderEntries() {
        val container = contentContainer ?: return
        container.removeAllViews()
        val entries = AutofillCache.snapshot(6)
        if (entries.isEmpty()) {
            renderMessage("金库中还没有账号")
            return
        }
        for (entry in entries) {
            val label = entry.alias.ifBlank { "未命名" }
            val account = entry.username ?: ""
            val row = TextView(this).apply {
                text = if (account.isBlank()) label else "$label\n$account"
                setTextColor(Color.parseColor("#E2E8F0"))
                textSize = 15f
                setPadding(dp(16), dp(14), dp(16), dp(14))
                background = GradientDrawable().apply {
                    cornerRadius = dp(18).toFloat()
                    setColor(0xF2FFFFFF.toInt())
                    setStroke(dp(1), Color.parseColor("#66BAE6FD"))
                }
                setOnClickListener {
                    copySecret(entry.password.orEmpty(), entry.password != null)
                }
            }
            val params = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT,
            ).apply { bottomMargin = dp(10) }
            container.addView(row, params)
        }
    }

    private fun renderMessage(message: String) {
        val container = contentContainer ?: return
        container.removeAllViews()
        container.addView(
            TextView(this).apply {
                text = message
                setTextColor(Color.parseColor("#CBD5E1"))
                textSize = 15f
                gravity = Gravity.CENTER
                setPadding(dp(12), dp(28), dp(12), dp(28))
            },
        )
    }

    private fun copySecret(value: String, hasValue: Boolean) {
        if (!hasValue || value.isEmpty()) {
            Toast.makeText(this, "该账号没有保存密码", Toast.LENGTH_SHORT).show()
            return
        }
        val manager = getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
        val clip = ClipData.newPlainText("Atlas", value)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            clip.description.extras = PersistableBundle().apply {
                putBoolean("android.content.extra.IS_SENSITIVE", true)
            }
        }
        manager.setPrimaryClip(clip)
        Toast.makeText(this, "已复制，30 秒后清除", Toast.LENGTH_SHORT).show()

        clearRunnable?.let { handler.removeCallbacks(it) }
        clearRunnable = Runnable {
            val current = manager.primaryClip?.getItemAt(0)?.coerceToText(this)?.toString()
            if (current == value) {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                    manager.clearPrimaryClip()
                } else {
                    manager.setPrimaryClip(ClipData.newPlainText("", ""))
                }
            }
        }.also { handler.postDelayed(it, 30_000) }

        finish()
    }

    private fun dp(value: Int): Int =
        (value * resources.displayMetrics.density).toInt()

    private fun View.dp(value: Int): Int = (value * resources.displayMetrics.density).toInt()
}
