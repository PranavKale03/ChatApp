package com.beyondzero.kinline

import android.app.Person
import android.content.Context
import android.content.Intent
import android.content.LocusId
import android.content.pm.ShortcutInfo
import android.content.pm.ShortcutManager
import android.graphics.BitmapFactory
import android.graphics.drawable.Icon
import android.os.Build
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Tells Android who the person talks to. Their notifications then show a large
 * picture, sit with other conversations, and can be silenced one by one. They
 * also appear when the app's icon is held down.
 */
class People(private val context: Context) : MethodChannel.MethodCallHandler {
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        // Conversations came with Android 11.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val shortcuts = context.getSystemService(ShortcutManager::class.java)
            when (call.method) {
                "remember" -> shortcuts.pushDynamicShortcut(shortcut(call))
                "forget" -> shortcuts.removeLongLivedShortcuts(listOf(call.arguments<String>()!!))
                "forgetAll" -> shortcuts.removeLongLivedShortcuts(
                    shortcuts.getShortcuts(
                        ShortcutManager.FLAG_MATCH_DYNAMIC or ShortcutManager.FLAG_MATCH_CACHED,
                    ).map { it.id },
                )
            }
        }
        result.success(null)
    }

    private fun shortcut(call: MethodCall): ShortcutInfo {
        val id = call.argument<String>("id")!!
        val name = call.argument<String>("name")!!
        val picture = call.argument<ByteArray>("picture")!!
        val icon = Icon.createWithBitmap(BitmapFactory.decodeByteArray(picture, 0, picture.size))
        // The same intent as tapping a notification, so the app handles both alike.
        val open = Intent(context, MainActivity::class.java)
            .setAction("SELECT_NOTIFICATION")
            .putExtra("payload", call.argument<String>("payload"))
        return ShortcutInfo.Builder(context, id)
            .setShortLabel(name)
            .setIcon(icon)
            .setIntent(open)
            .setLongLived(true)
            .setLocusId(LocusId(id))
            .setPerson(Person.Builder().setKey(id).setName(name).setIcon(icon).build())
            .setCategories(setOf(ShortcutInfo.SHORTCUT_CATEGORY_CONVERSATION))
            .build()
    }
}
