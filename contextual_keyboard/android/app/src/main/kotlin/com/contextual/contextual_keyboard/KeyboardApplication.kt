package com.contextual.contextual_keyboard

import android.app.Application
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.dart.DartExecutor

/**
 * Application class that pre-warms a FlutterEngine for the keyboard service.
 *
 * By initializing the engine at application startup, the keyboard appears
 * instantly when the user taps a text field — no cold-start delay.
 */
class KeyboardApplication : Application() {
    companion object {
        const val ENGINE_ID = "keyboard_engine"
    }

    lateinit var flutterEngine: FlutterEngine

    override fun onCreate() {
        super.onCreate()

        // Pre-warm the Flutter engine so the keyboard UI loads instantly
        flutterEngine = FlutterEngine(this).apply {
            dartExecutor.executeDartEntrypoint(
                DartExecutor.DartEntrypoint.createDefault()
            )
        }

        // Cache it globally so KeyboardService can retrieve it
        FlutterEngineCache.getInstance().put(ENGINE_ID, flutterEngine)
    }
}
