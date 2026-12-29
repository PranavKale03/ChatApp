package com.beyondzero.kinline

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kinline/people")
            .setMethodCallHandler(People(applicationContext))
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            // Flutter draws the same logo in the same place, so swap without a fade.
            splashScreen.setOnExitAnimationListener { it.remove() }
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            // The id matches the default channel declared in AndroidManifest.xml.
            val channel = NotificationChannel(
                "chats",
                "Messages",
                NotificationManager.IMPORTANCE_HIGH,
            )
            getSystemService(NotificationManager::class.java)
                .createNotificationChannel(channel)
        }
    }
}
