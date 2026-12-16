package com.example.lab_07

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "home.security/flashlight"
    private val cameraPermissionRequestCode = 701
    private var pendingFlashlightResult: MethodChannel.Result? = null
    private var pendingFlashlightState: Boolean? = null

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
            val enabled = call.argument<Boolean>("enabled")
            if (enabled == null) {
                result.error(
                    "INVALID_ARGUMENT",
                    "Expected a Boolean flashlight state.",
                    null,
                )
                return@setMethodCallHandler
            }
            if (pendingFlashlightResult != null) {
                result.error(
                    "REQUEST_IN_PROGRESS",
                    "A camera permission request is already in progress.",
                    null,
                )
                return@setMethodCallHandler
            }
            if (checkSelfPermission(Manifest.permission.CAMERA) !=
                PackageManager.PERMISSION_GRANTED
            ) {
                pendingFlashlightResult = result
                pendingFlashlightState = enabled
                requestPermissions(
                    arrayOf(Manifest.permission.CAMERA),
                    cameraPermissionRequestCode,
                )
                return@setMethodCallHandler
            }
            setFlashlight(enabled, result)
        }
    }
    @Deprecated("Deprecated in Android")
    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != cameraPermissionRequestCode) return

        val result = pendingFlashlightResult
        val enabled = pendingFlashlightState
        pendingFlashlightResult = null
        pendingFlashlightState = null
        if (result == null || enabled == null) return

        if (grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED) {
            setFlashlight(enabled, result)
        } else {
            result.error(
                "CAMERA_PERMISSION_DENIED",
                "Camera permission is required to use the flashlight.",
                null,
            )
        }
    }

    private fun setFlashlight(enabled: Boolean, result: MethodChannel.Result) {
        try {
            val cameraManager =
                getSystemService(Context.CAMERA_SERVICE) as CameraManager
            val cameraId = cameraManager.cameraIdList.firstOrNull { id ->
                cameraManager
                    .getCameraCharacteristics(id)
                    .get(CameraCharacteristics.FLASH_INFO_AVAILABLE) == true
            }
            if (cameraId == null) {
                result.error("NO_FLASH", "No flashlight is available.", null)
                return
            }
            cameraManager.setTorchMode(cameraId, enabled)
            result.success(enabled)
        } catch (error: Exception) {
            result.error("FLASHLIGHT_ERROR", error.message, null)
        }
    }
}
*** End of File
