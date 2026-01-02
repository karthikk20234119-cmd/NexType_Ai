package com.mycompany.CounterApp

import android.inputmethodservice.InputMethodService
import android.view.View
import android.view.ViewGroup
import android.widget.FrameLayout
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterView
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel

class NexTypeInputMethodService : InputMethodService() {
    private var flutterEngine: FlutterEngine? = null
    private var flutterView: FlutterView? = null
    private val CHANNEL = "nextype/input"

    override fun onCreate() {
        super.onCreate()
        // Initialize Flutter Engine
        flutterEngine = FlutterEngine(this)
        
        // Execute the distinct entry point 'keyboardMain'
        val flutterLoader = FlutterInjector.instance().flutterLoader()
        // Ensure initialization (safe for repeated calls)
        flutterLoader.startInitialization(this) 
        flutterLoader.ensureInitializationComplete(this, null)
        
        val entrypoint = DartExecutor.DartEntrypoint(
            flutterLoader.findAppBundlePath(),
            "keyboardMain"
        )
        flutterEngine?.dartExecutor?.executeDartEntrypoint(entrypoint)
    }

    override fun onCreateInputView(): View {
        // Create the FlutterView managed by the engine
        flutterView = FlutterView(this)
        flutterView?.attachToFlutterEngine(flutterEngine!!)
        
        // Setup MethodChannel to receive commands from Dart
        MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result -> 
             when (call.method) {
                 "commitText" -> {
                     val text = call.argument<String>("text")
                     currentInputConnection.commitText(text, 1)
                     result.success(null)
                 }
                 "deleteBackwards" -> {
                     currentInputConnection.deleteSurroundingText(1, 0)
                     result.success(null)
                 }
                 "performEditorAction" -> {
                     val actionId = call.argument<Int>("actionId") ?: 0
                     currentInputConnection.performEditorAction(actionId)
                     result.success(null)
                 }
                 "hideKeyboard" -> {
                     requestHideSelf(0)
                     result.success(null)
                 }
                 else -> {
                     result.notImplemented()
                 }
             }
        }
        
        return flutterView!!
    }

    override fun onDestroy() {
        flutterEngine?.destroy()
        super.onDestroy()
    }
}
