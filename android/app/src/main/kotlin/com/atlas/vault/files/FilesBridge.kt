package com.atlas.vault.files

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.provider.OpenableColumns
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.IOException

/**
 * `atlas/files` 通道：通过 SAF 打开/保存文件，不申请任何存储权限。
 *
 * - `openDocument(mimeType)` → `{name, bytes}`
 * - `createDocument(fileName, mimeType, bytes)` → `uri`
 */
class FilesBridge(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(messenger, "atlas/files")
    private var pendingOpen: MethodChannel.Result? = null
    private var pendingSave: Pair<ByteArray, MethodChannel.Result>? = null

    init {
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "openDocument" -> {
                val mime = call.argument<String>("mimeType") ?: "*/*"
                pendingOpen = result
                val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                    addCategory(Intent.CATEGORY_OPENABLE)
                    type = mime
                }
                activity.startActivityForResult(intent, REQ_OPEN)
            }

            "createDocument" -> {
                val name = call.argument<String>("fileName") ?: "atlas_export.bin"
                val mime = call.argument<String>("mimeType") ?: "application/octet-stream"
                val bytes = call.argument<ByteArray>("bytes")
                if (bytes == null) {
                    result.error("NO_BYTES", "缺少文件内容", null)
                    return
                }
                pendingSave = bytes to result
                val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                    addCategory(Intent.CATEGORY_OPENABLE)
                    type = mime
                    putExtra(Intent.EXTRA_TITLE, name)
                }
                activity.startActivityForResult(intent, REQ_SAVE)
            }

            else -> result.notImplemented()
        }
    }

    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        when (requestCode) {
            REQ_OPEN -> {
                val result = pendingOpen ?: return true
                pendingOpen = null
                if (resultCode != Activity.RESULT_OK || data?.data == null) {
                    result.success(null)
                    return true
                }
                val uri = data.data!!
                try {
                    val bytes = activity.contentResolver.openInputStream(uri)?.use { readCapped(it) }
                    result.success(
                        mapOf(
                            "name" to displayName(uri),
                            "bytes" to bytes,
                        ),
                    )
                } catch (error: Exception) {
                    result.error("READ_FAILED", error.message.orEmpty(), null)
                }
                return true
            }

            REQ_SAVE -> {
                val pending = pendingSave ?: return true
                pendingSave = null
                val (bytes, result) = pending
                val uri = data?.data
                if (resultCode != Activity.RESULT_OK || uri == null) {
                    result.success(null)
                    return true
                }
                try {
                    activity.contentResolver.openOutputStream(uri)?.use { it.write(bytes) }
                    result.success(uri.toString())
                } catch (error: Exception) {
                    result.error("WRITE_FAILED", error.message.orEmpty(), null)
                }
                return true
            }
        }
        return false
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        pendingOpen = null
        pendingSave = null
    }

    private fun displayName(uri: Uri): String {
        return runCatching {
            activity.contentResolver.query(uri, null, null, null, null)?.use { cursor ->
                val index = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                if (index >= 0 && cursor.moveToFirst()) cursor.getString(index) else null
            }
        }.getOrNull() ?: "atlas_file"
    }

    /// 流式读取并限制大小，避免恶意/误选的大文件导致 OOM。
    private fun readCapped(stream: java.io.InputStream): ByteArray {
        val output = ByteArrayOutputStream()
        val buffer = ByteArray(64 * 1024)
        var total = 0
        while (true) {
            val read = stream.read(buffer)
            if (read < 0) break
            total += read
            if (total > MAX_FILE_BYTES) {
                throw IOException("文件超过 64 MiB 限制")
            }
            output.write(buffer, 0, read)
        }
        return output.toByteArray()
    }

    companion object {
        private const val REQ_OPEN = 4301
        private const val REQ_SAVE = 4302
        private const val MAX_FILE_BYTES = 64 * 1024 * 1024
    }
}
