package com.atlas.vault.platform

import android.app.Activity
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel

/**
 * 把原生前后台生命周期转发给 Dart：`atlas/lifecycle`。
 *
 * 事件值只有两个：`backgrounded` / `foregrounded`。
 * 使用 onStart/onStop 而不是 onPause/onResume，避免系统弹窗（如权限框）误触发锁定。
 */
class LifecycleBridge(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : EventChannel.StreamHandler {

    private val channel = EventChannel(messenger, "atlas/lifecycle")
    private var sink: EventChannel.EventSink? = null

    init {
        channel.setStreamHandler(this)
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        sink = events
    }

    override fun onCancel(arguments: Any?) {
        sink = null
    }

    fun send(event: String) {
        activity.runOnUiThread { sink?.success(event) }
    }
}
