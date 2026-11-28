package com.atlas.vault.tile

import android.app.PendingIntent
import android.content.Intent
import android.os.Build
import android.service.quicksettings.TileService

/**
 * 通知栏「Atlas 速查」磁贴。
 *
 * 点击后展开透明浮窗（QuickOverlayActivity）；浮窗内部先做生物识别，
 * 因此磁贴本身不直接暴露任何凭据。
 */
class AtlasQuickTileService : TileService() {

    override fun onClick() {
        val intent = Intent(this, QuickOverlayActivity::class.java).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            val pending = PendingIntent.getActivity(
                this,
                0,
                intent,
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            )
            startActivityAndCollapse(pending)
        } else {
            @Suppress("DEPRECATION")
            startActivityAndCollapse(intent)
        }
    }
}
