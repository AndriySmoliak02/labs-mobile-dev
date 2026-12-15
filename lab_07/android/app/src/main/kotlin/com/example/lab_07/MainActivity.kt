package com.example.lab_07

import android.content.Context
import android.hardware.camera2.CameraManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "home.security/flashlight"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            channelName,
        ).setMethodCallHandler { call, result ->
            if (call.method != "setFlashlight") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val enabled = call.argument<Boolean>("enabled") ?: false
            try {
                val cameraManager =
                    getSystemService(Context.CAMERA_SERVICE) as CameraManager
                val cameraId = cameraManager.cameraIdList.firstOrNull()
                if (cameraId == null) {
                    result.error("NO_CAMERA", "Flashlight is unavailable.", null)
                } else {
                    cameraManager.setTorchMode(cameraId, enabled)
                    result.success(enabled)
                }
            } catch (error: Exception) {
                result.error("FLASHLIGHT_ERROR", error.message, null)
            }
        }
    }
}

