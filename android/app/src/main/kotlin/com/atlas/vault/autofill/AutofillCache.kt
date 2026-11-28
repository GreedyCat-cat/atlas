package com.atlas.vault.autofill

import java.util.concurrent.CopyOnWriteArrayList

/**
 * 进程内、仅内存的自动填充缓存。
 *
 * 不在磁盘保留任何明文凭据：金库解锁时由 Dart 侧推送，锁定时立即清空。
 * 进程被杀后缓存自然消失，自动填充退化为「需要先解锁」。
 */
object AutofillCache {

    data class Entry(
        val packageName: String,
        val alias: String,
        val username: String?,
        val password: String?,
    )

    @Volatile
    var isUnlocked: Boolean = false
        private set

    private val entries = CopyOnWriteArrayList<Entry>()

    fun replace(newEntries: List<Entry>) {
        entries.clear()
        entries.addAll(newEntries)
        isUnlocked = true
    }

    fun clear() {
        entries.clear()
        isUnlocked = false
    }

    fun forPackage(packageName: String): List<Entry> =
        entries.filter { it.packageName == packageName }

    fun snapshot(limit: Int): List<Entry> = entries.take(limit)
}
