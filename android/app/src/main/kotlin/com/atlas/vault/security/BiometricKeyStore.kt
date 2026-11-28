package com.atlas.vault.security

import android.content.Context
import android.os.Build
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyPermanentlyInvalidatedException
import android.security.keystore.KeyProperties
import java.io.File
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/**
 * 用 Android Keystore 中「必须生物识别」的 AES-256-GCM 密钥封装金库 DEK。
 *
 * 密钥规格：
 * - 别名 `atlas_dek_wrap_v1`，AES-256，GCM，无填充
 * - `setUserAuthenticationRequired(true)` + `AUTH_BIOMETRIC_STRONG`：每次加解密都必须通过指纹/面容
 * - `setInvalidatedByBiometricEnrollment(true)`：新增指纹即失效，强制回退主密码重新绑定
 *
 * 落盘格式（每个金库一个文件，位于应用私有目录）：
 * `[1B 版本=0x01][12B IV][密文 || 16B GCM Tag]`
 */
class BiometricKeyStore(context: Context) {

    private val appContext: Context = context.applicationContext
    private val keyStore: KeyStore = KeyStore.getInstance(KEYSTORE).apply { load(null) }

    /**
     * 生成一个已初始化为加密模式、但仍需生物识别授权的 Cipher。
     * 调用方需把它包进 `BiometricPrompt.CryptoObject`，授权成功后才能 `doFinal`。
     */
    fun newEncryptCipher(): Cipher {
        val cipher = Cipher.getInstance(TRANSFORMATION)
        cipher.init(Cipher.ENCRYPT_MODE, getOrCreateKey())
        return cipher
    }

    /** 生成已初始化为解密模式的 Cipher，同样需要生物识别授权。 */
    fun newDecryptCipher(iv: ByteArray): Cipher {
        val cipher = Cipher.getInstance(TRANSFORMATION)
        cipher.init(Cipher.DECRYPT_MODE, getOrCreateKey(), GCMParameterSpec(TAG_BITS, iv))
        return cipher
    }

    fun store(vaultId: String, iv: ByteArray, ciphertext: ByteArray) {
        val payload = ByteArray(1 + iv.size + ciphertext.size)
        payload[0] = FORMAT_VERSION
        iv.copyInto(payload, 1)
        ciphertext.copyInto(payload, 1 + iv.size)
        fileFor(vaultId).writeBytes(payload)
    }

    fun load(vaultId: String): Record? {
        val file = fileFor(vaultId)
        if (!file.exists()) return null
        val bytes = file.readBytes()
        if (bytes.size <= 1 + IV_SIZE || bytes[0] != FORMAT_VERSION) return null
        return Record(
            iv = bytes.copyOfRange(1, 1 + IV_SIZE),
            ciphertext = bytes.copyOfRange(1 + IV_SIZE, bytes.size),
        )
    }

    fun forget(vaultId: String) {
        fileFor(vaultId).delete()
    }

    fun forgetAll() {
        directory().listFiles()?.forEach { it.delete() }
    }

    private fun getOrCreateKey(): SecretKey {
        val existing = keyStore.getEntry(KEY_ALIAS, null) as? KeyStore.SecretKeyEntry
        if (existing != null) return existing.secretKey

        val generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, KEYSTORE)
        val builder = KeyGenParameterSpec.Builder(
            KEY_ALIAS,
            KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
        )
            .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setKeySize(256)
            .setUserAuthenticationRequired(true)
            .setInvalidatedByBiometricEnrollment(true)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            builder.setUserAuthenticationParameters(0, KeyProperties.AUTH_BIOMETRIC_STRONG)
        }

        generator.init(builder.build())
        return generator.generateKey()
    }

    private fun directory(): File = File(appContext.filesDir, DIRECTORY).apply { mkdirs() }

    private fun fileFor(vaultId: String): File = File(directory(), "$vaultId.dek")

    data class Record(val iv: ByteArray, val ciphertext: ByteArray)

    companion object {
        private const val KEYSTORE = "AndroidKeyStore"
        private const val KEY_ALIAS = "atlas_dek_wrap_v1"
        private const val TRANSFORMATION = "AES/GCM/NoPadding"
        private const val TAG_BITS = 128
        private const val IV_SIZE = 12
        private const val DIRECTORY = "biometric"
        private const val FORMAT_VERSION: Byte = 0x01
    }
}

/** 供 Bridge 区分「密钥因新增指纹失效」与其他错误。 */
internal fun Throwable.isKeyInvalidated(): Boolean = this is KeyPermanentlyInvalidatedException
