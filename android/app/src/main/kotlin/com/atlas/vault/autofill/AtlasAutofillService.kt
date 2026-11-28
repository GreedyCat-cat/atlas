package com.atlas.vault.autofill

import android.app.assist.AssistStructure
import android.os.CancellationSignal
import android.service.autofill.AutofillService
import android.service.autofill.Dataset
import android.service.autofill.FillCallback
import android.service.autofill.FillRequest
import android.service.autofill.FillResponse
import android.service.autofill.SaveCallback
import android.service.autofill.SaveRequest
import android.text.InputType
import android.view.autofill.AutofillId
import android.view.autofill.AutofillValue
import android.widget.RemoteViews

/**
 * 系统自动填充服务。
 *
 * 只从 [AutofillCache] 读取内存数据：
 * - 金库未解锁 → 不返回任何数据集（用户需先打开 Atlas）；
 * - 命中包名 → 为该账号生成一个数据集，展示「别名 · 脱敏账号」；
 * - 不实现保存请求，避免把系统捕获的密码回写。
 */
class AtlasAutofillService : AutofillService() {

    override fun onFillRequest(
        request: FillRequest,
        cancellationSignal: CancellationSignal,
        callback: FillCallback,
    ) {
        val structure = request.fillContexts.lastOrNull()?.structure
        if (structure == null || !AutofillCache.isUnlocked) {
            callback.onSuccess(null)
            return
        }

        val packageName = structure.activityComponent?.packageName
        if (packageName.isNullOrBlank()) {
            callback.onSuccess(null)
            return
        }

        val candidates = AutofillCache.forPackage(packageName)
        if (candidates.isEmpty()) {
            callback.onSuccess(null)
            return
        }

        val fields = mutableListOf<Field>()
        for (i in 0 until structure.windowNodeCount) {
            collectFields(structure.getWindowNodeAt(i).rootViewNode, fields)
        }
        if (fields.isEmpty()) {
            callback.onSuccess(null)
            return
        }

        val response = FillResponse.Builder()
        var datasets = 0
        for (entry in candidates.take(MAX_DATASETS)) {
            val presentation = RemoteViews(packageName, android.R.layout.simple_list_item_1).apply {
                setTextViewText(
                    android.R.id.text1,
                    buildLabel(entry),
                )
            }
            val builder = Dataset.Builder(presentation)
            var hasValue = false
            for (field in fields) {
                val value = when (field.kind) {
                    FieldKind.USERNAME -> entry.username
                    FieldKind.PASSWORD -> entry.password
                }
                if (!value.isNullOrEmpty()) {
                    builder.setValue(field.id, AutofillValue.forText(value), presentation)
                    hasValue = true
                }
            }
            if (hasValue) {
                response.addDataset(builder.build())
                datasets++
            }
        }

        callback.onSuccess(if (datasets > 0) response.build() else null)
    }

    override fun onSaveRequest(request: SaveRequest, callback: SaveCallback) {
        // 明确不接管保存：Atlas 不接受系统回写的明文凭据。
        callback.onSuccess()
    }

    private fun collectFields(node: AssistStructure.ViewNode, out: MutableList<Field>) {
        val autofillId = node.autofillId
        if (autofillId != null && out.none { it.id == autofillId }) {
            val hints = node.autofillHints?.map { it.lowercase() } ?: emptyList()
            val kind = when {
                hints.any { it.contains("password") } ->
                    FieldKind.PASSWORD

                hints.any { it.contains("username") || it.contains("email") || it.contains("phone") } ->
                    FieldKind.USERNAME

                isPasswordInput(node.inputType) -> FieldKind.PASSWORD
                isUsernameInput(node.inputType) -> FieldKind.USERNAME
                else -> null
            }
            if (kind != null) {
                out.add(Field(autofillId, kind))
            }
        }
        for (i in 0 until node.childCount) {
            collectFields(node.getChildAt(i), out)
        }
    }

    private fun isPasswordInput(inputType: Int): Boolean {
        val isText = (inputType and InputType.TYPE_MASK_CLASS) == InputType.TYPE_CLASS_TEXT
        if (!isText) return false
        val variation = inputType and InputType.TYPE_MASK_VARIATION
        return variation == InputType.TYPE_TEXT_VARIATION_PASSWORD ||
            variation == InputType.TYPE_TEXT_VARIATION_WEB_PASSWORD ||
            variation == InputType.TYPE_TEXT_VARIATION_VISIBLE_PASSWORD
    }

    private fun isUsernameInput(inputType: Int): Boolean {
        val isText = (inputType and InputType.TYPE_MASK_CLASS) == InputType.TYPE_CLASS_TEXT
        if (!isText) return false
        val variation = inputType and InputType.TYPE_MASK_VARIATION
        return variation == InputType.TYPE_TEXT_VARIATION_EMAIL_ADDRESS ||
            variation == InputType.TYPE_TEXT_VARIATION_WEB_EMAIL_ADDRESS ||
            variation == InputType.TYPE_TEXT_VARIATION_PERSON_NAME
    }

    private fun buildLabel(entry: AutofillCache.Entry): String {
        val alias = entry.alias.ifBlank { "Atlas" }
        val account = entry.username?.let { maskAccount(it) }
        return if (account.isNullOrBlank()) alias else "$alias · $account"
    }

    private fun maskAccount(value: String): String {
        if (value.length <= 4) return "****"
        if (value.contains('@')) {
            val parts = value.split('@', limit = 2)
            val name = parts[0]
            return if (name.length <= 2) "**@${parts[1]}" else "${name.take(2)}***@${parts[1]}"
        }
        if (value.length >= 7 && value.all { it.isDigit() }) {
            return value.take(3) + "****" + value.takeLast(4)
        }
        return value.take(2) + "****" + value.takeLast(2)
    }

    private enum class FieldKind { USERNAME, PASSWORD }

    private data class Field(val id: AutofillId, val kind: FieldKind)

    companion object {
        private const val MAX_DATASETS = 5
    }
}
