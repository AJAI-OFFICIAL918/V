package com.contextual.contextual_keyboard

import android.inputmethodservice.InputMethodService
import android.view.KeyEvent
import android.view.View
import android.view.inputmethod.EditorInfo
import io.flutter.embedding.android.FlutterView
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.MethodChannel

/**
 * Android InputMethodService that hosts the Flutter-rendered keyboard UI.
 *
 * Retrieves the pre-warmed FlutterEngine from cache and attaches a FlutterView
 * as the keyboard input view. Handles MethodChannel calls from Flutter to
 * commit text, delete characters, and send key events to the focused app.
 */
class KeyboardService : InputMethodService() {

    private lateinit var flutterEngine: FlutterEngine
    private var flutterView: FlutterView? = null
    private val channelName = "com.contextual.keyboard/input"

    override fun onCreate() {
        super.onCreate()

        // Retrieve the cached engine (pre-warmed in KeyboardApplication)
        flutterEngine = FlutterEngineCache.getInstance()
            .get(KeyboardApplication.ENGINE_ID)
            ?: throw IllegalStateException(
                "FlutterEngine not found in cache. Ensure KeyboardApplication initializes it."
            )

        // Set up the MethodChannel to receive commands from Flutter
        setupMethodChannel()
    }

    override fun onCreateInputView(): View {
        // Create a FlutterView and attach the cached engine
        flutterView = FlutterView(this).apply {
            attachToFlutterEngine(flutterEngine)
        }
        return flutterView!!
    }

    override fun onStartInputView(info: EditorInfo?, restarting: Boolean) {
        super.onStartInputView(info, restarting)
        // Notify Flutter about the input field type (for smart suggestions)
        val inputType = info?.inputType ?: 0
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .invokeMethod("onInputStarted", mapOf("inputType" to inputType))
    }

    /**
     * CRITICAL: Must override to properly set keyboard inset bounds.
     * Without this, the keyboard covers the entire screen as a white overlay.
     */
    override fun onComputeInsets(outInsets: Insets) {
        super.onComputeInsets(outInsets)
        val view = flutterView ?: return
        outInsets.contentTopInsets = view.top
        outInsets.visibleTopInsets = view.top
        outInsets.touchableInsets = Insets.TOUCHABLE_INSETS_CONTENT
    }

    override fun onDestroy() {
        flutterView?.detachFromFlutterEngine()
        flutterView = null
        super.onDestroy()
    }

    /**
     * Registers MethodChannel handlers for Flutter → Native keyboard actions.
     */
    private fun setupMethodChannel() {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "commitText" -> {
                        val text = call.argument<String>("text") ?: ""
                        currentInputConnection?.commitText(text, 1)
                        result.success(null)
                    }
                    "deleteText" -> {
                        val count = call.argument<Int>("count") ?: 1
                        currentInputConnection?.deleteSurroundingText(count, 0)
                        result.success(null)
                    }
                    "commitFullText" -> {
                        val text = call.argument<String>("text") ?: ""
                        currentInputConnection?.commitText(text, 1)
                        result.success(null)
                    }
                    "sendKeyEvent" -> {
                        val keyCode = call.argument<Int>("keyCode") ?: 0
                        currentInputConnection?.sendKeyEvent(
                            KeyEvent(KeyEvent.ACTION_DOWN, keyCode)
                        )
                        currentInputConnection?.sendKeyEvent(
                            KeyEvent(KeyEvent.ACTION_UP, keyCode)
                        )
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
