package com.contextual.contextual_keyboard

import io.flutter.embedding.android.FlutterActivity

/**
 * Main activity that launches when the user opens the app.
 * Used for keyboard settings, enabling the IME, and configuration.
 *
 * Uses the same cached FlutterEngine as the keyboard service for
 * shared state consistency.
 */
class MainActivity : FlutterActivity() {
    override fun getCachedEngineId(): String {
        return KeyboardApplication.ENGINE_ID
    }
}
