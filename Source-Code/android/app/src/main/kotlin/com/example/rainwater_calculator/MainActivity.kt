package com.example.rainwater_calculator

import android.Manifest
import android.annotation.SuppressLint
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import android.location.Location
import android.location.LocationManager
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.atomic.AtomicBoolean
import kotlin.math.abs
import kotlin.math.log10
import kotlin.math.sqrt

class MainActivity : FlutterActivity(), SensorEventListener {
    companion object {
        private const val HARDWARE_CHANNEL = "com.safedeaf.alert/hardware"
        private const val AUDIO_EVENT_CHANNEL = "com.safedeaf.alert/audio"
        private const val GESTURE_EVENT_CHANNEL = "com.safedeaf.alert/gesture"
        private const val REQ_MIC = 1001
        private const val REQ_LOCATION = 1002
    }

    private val mainHandler = Handler(Looper.getMainLooper())
    private var audioEventSink: EventChannel.EventSink? = null
    private var gestureEventSink: EventChannel.EventSink? = null

    private var pendingMicResult: MethodChannel.Result? = null
    private val isRecording = AtomicBoolean(false)
    private var audioThread: Thread? = null
    private var sensitivity: Double = 0.65

    private var sensorManager: SensorManager? = null
    private var accelerometer: Sensor? = null
    private var shakeEnabled: Boolean = false
    private var lastShakeTimeMs: Long = 0L

    private var vibrator: Vibrator? = null
    private var cameraManager: CameraManager? = null
    private var torchCameraId: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        vibrator = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val manager = getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager
            manager.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
        }

        cameraManager = getSystemService(Context.CAMERA_SERVICE) as? CameraManager
        torchCameraId = findTorchCameraId()

        sensorManager = getSystemService(Context.SENSOR_SERVICE) as? SensorManager
        accelerometer = sensorManager?.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, HARDWARE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasMicPermission" -> {
                        val granted = ContextCompat.checkSelfPermission(
                            this,
                            Manifest.permission.RECORD_AUDIO
                        ) == PackageManager.PERMISSION_GRANTED
                        result.success(granted)
                    }
                    "requestMicPermission" -> {
                        if (ContextCompat.checkSelfPermission(
                                this,
                                Manifest.permission.RECORD_AUDIO
                            ) == PackageManager.PERMISSION_GRANTED
                        ) {
                            result.success(true)
                        } else {
                            pendingMicResult = result
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.RECORD_AUDIO),
                                REQ_MIC
                            )
                        }
                    }
                    "vibratePattern" -> {
                        val raw = call.argument<List<Number>>("pattern") ?: listOf(0, 400, 150, 400)
                        val repeat = call.argument<Int>("repeat") ?: -1
                        val timings = raw.map { it.toLong() }.toLongArray()
                        vibrate(timings, repeat)
                        result.success(true)
                    }
                    "stopVibration" -> {
                        vibrator?.cancel()
                        result.success(true)
                    }
                    "setTorch" -> {
                        val enabled = call.argument<Boolean>("enabled") ?: false
                        val ok = setTorchEnabled(enabled)
                        result.success(ok)
                    }
                    "startListening" -> {
                        sensitivity = (call.argument<Double>("sensitivity") ?: 0.65).coerceIn(0.2, 0.95)
                        val started = startAudioMonitoring()
                        result.success(started)
                    }
                    "stopListening" -> {
                        stopAudioMonitoring()
                        result.success(true)
                    }
                    "updateSensitivity" -> {
                        sensitivity = (call.argument<Double>("sensitivity") ?: 0.65).coerceIn(0.2, 0.95)
                        result.success(true)
                    }
                    "setShakeDetection" -> {
                        val enabled = call.argument<Boolean>("enabled") ?: false
                        setShakeEnabled(enabled)
                        result.success(true)
                    }
                    "sendSosSms" -> {
                        val phone = call.argument<String>("phone") ?: ""
                        val message = call.argument<String>("message") ?: "EMERGENCY SOS"
                        val sent = launchSmsIntent(phone, message)
                        result.success(sent)
                    }
                    "getLastLocation" -> {
                        val loc = getLastKnownLocation()
                        if (loc != null) {
                            result.success(mapOf("lat" to loc.latitude, "lng" to loc.longitude))
                        } else {
                            result.success(null)
                        }
                    }
                    "requestLocationPermission" -> {
                        if (hasLocationPermission()) {
                            result.success(true)
                        } else {
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(
                                    Manifest.permission.ACCESS_FINE_LOCATION,
                                    Manifest.permission.ACCESS_COARSE_LOCATION
                                ),
                                REQ_LOCATION
                            )
                            result.success(false)
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, AUDIO_EVENT_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    audioEventSink = events
                }

                override fun onCancel(arguments: Any?) {
                    audioEventSink = null
                }
            })

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, GESTURE_EVENT_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    gestureEventSink = events
                }

                override fun onCancel(arguments: Any?) {
                    gestureEventSink = null
                }
            })
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQ_MIC) {
            val granted = grantResults.isNotEmpty() &&
                grantResults[0] == PackageManager.PERMISSION_GRANTED
            pendingMicResult?.success(granted)
            pendingMicResult = null
        }
    }

    private fun vibrate(pattern: LongArray, repeat: Int) {
        val vib = vibrator ?: return
        if (!vib.hasVibrator()) return
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val amplitudes = IntArray(pattern.size) { i ->
                    if (i % 2 == 0) 0 else VibrationEffect.DEFAULT_AMPLITUDE
                }
                val effect = VibrationEffect.createWaveform(pattern, amplitudes, repeat)
                vib.vibrate(effect)
            } else {
                @Suppress("DEPRECATION")
                vib.vibrate(pattern, repeat)
            }
        } catch (_: Exception) {
            // Ignore vibration failures on devices without haptic support.
        }
    }

    private fun findTorchCameraId(): String? {
        val manager = cameraManager ?: return null
        return try {
            manager.cameraIdList.firstOrNull { id ->
                val chars = manager.getCameraCharacteristics(id)
                val hasFlash = chars.get(CameraCharacteristics.FLASH_INFO_AVAILABLE) == true
                val facing = chars.get(CameraCharacteristics.LENS_FACING)
                hasFlash && facing == CameraCharacteristics.LENS_FACING_BACK
            }
        } catch (_: Exception) {
            null
        }
    }

    private fun setTorchEnabled(enabled: Boolean): Boolean {
        val manager = cameraManager ?: return false
        val id = torchCameraId ?: return false
        return try {
            manager.setTorchMode(id, enabled)
            true
        } catch (_: Exception) {
            false
        }
    }

    @SuppressLint("MissingPermission")
    private fun startAudioMonitoring(): Boolean {
        if (isRecording.get()) return true
        if (ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.RECORD_AUDIO
            ) != PackageManager.PERMISSION_GRANTED
        ) {
            return false
        }

        val sampleRate = 16000
        val minBuf = AudioRecord.getMinBufferSize(
            sampleRate,
            AudioFormat.CHANNEL_IN_MONO,
            AudioFormat.ENCODING_PCM_16BIT
        )
        if (minBuf <= 0) return false

        val bufferSize = maxOf(minBuf, 4096)
        val recorder = try {
            AudioRecord(
                MediaRecorder.AudioSource.MIC,
                sampleRate,
                AudioFormat.CHANNEL_IN_MONO,
                AudioFormat.ENCODING_PCM_16BIT,
                bufferSize
            )
        } catch (_: Exception) {
            return false
        }

        if (recorder.state != AudioRecord.STATE_INITIALIZED) {
            recorder.release()
            return false
        }

        isRecording.set(true)
        audioThread = Thread {
            val pcm = ShortArray(1024)
            var lastDetectMs = 0L
            var prevZcr = 0.0
            var sustainedLoudFrames = 0
            var sirenVariationScore = 0.0

            try {
                recorder.startRecording()
                while (isRecording.get()) {
                    val read = recorder.read(pcm, 0, pcm.size)
                    if (read <= 0) continue

                    var sumSq = 0.0
                    var zeroCrossings = 0
                    var prevSample = pcm[0].toInt()
                    for (i in 0 until read) {
                        val s = pcm[i].toInt()
                        sumSq += s.toDouble() * s.toDouble()
                        if ((s >= 0 && prevSample < 0) || (s < 0 && prevSample >= 0)) {
                            zeroCrossings++
                        }
                        prevSample = s
                    }

                    val rms = sqrt(sumSq / read)
                    val db = if (rms > 1.0) 20.0 * log10(rms / 32768.0) else -90.0
                    // Map -65 dB .. -10 dB to 0.0 .. 1.0
                    val level = ((db + 65.0) / 55.0).coerceIn(0.0, 1.0)

                    // Estimated dominant frequency via zero-crossing rate
                    val zcrHz = (zeroCrossings.toDouble() * sampleRate) / (2.0 * read)
                    val zcrDelta = abs(zcrHz - prevZcr)
                    prevZcr = zcrHz

                    // Sensitivity 0.2 (strict) -> threshold 0.80; 0.95 (sensitive) -> threshold 0.35
                    val threshold = 0.92 - (sensitivity * 0.58)
                    val now = System.currentTimeMillis()
                    var detectedType: String? = null

                    if (level >= threshold) {
                        sustainedLoudFrames++
                        if (zcrDelta > 160.0) {
                            sirenVariationScore += 1.0
                        } else {
                            sirenVariationScore = maxOf(0.0, sirenVariationScore - 0.35)
                        }

                        if (now - lastDetectMs > 4500L) {
                            detectedType = when {
                                // Siren: loud with noticeable frequency sweep
                                sustainedLoudFrames >= 6 && sirenVariationScore >= 2.5 && zcrHz in 600.0..2800.0 -> "siren"
                                // Alarm: loud sustained high-pitch steady tone
                                sustainedLoudFrames >= 6 && zcrHz >= 1800.0 -> "alarm"
                                // Baby cry: fluctuating mid-high vocal pitch
                                sustainedLoudFrames >= 5 && zcrHz in 420.0..1500.0 && zcrDelta > 80.0 -> "babyCry"
                                // Doorbell: clear mid-high chime pulse
                                sustainedLoudFrames in 2..5 && level >= (threshold + 0.06) && zcrHz in 500.0..2600.0 -> "doorbell"
                                else -> null
                            }
                            if (detectedType != null) {
                                lastDetectMs = now
                                sustainedLoudFrames = 0
                                sirenVariationScore = 0.0
                            }
                        }
                    } else {
                        sustainedLoudFrames = maxOf(0, sustainedLoudFrames - 1)
                        sirenVariationScore = maxOf(0.0, sirenVariationScore - 0.5)
                    }

                    val event = HashMap<String, Any>()
                    event["level"] = level
                    event["freqHz"] = zcrHz
                    if (detectedType != null) {
                        event["detected"] = detectedType
                    }

                    mainHandler.post {
                        audioEventSink?.success(event)
                    }
                }
            } catch (_: Exception) {
                // Stop quietly if audio track fails.
            } finally {
                try {
                    recorder.stop()
                } catch (_: Exception) {
                }
                recorder.release()
            }
        }.apply { isDaemon = true }
        audioThread?.start()
        return true
    }

    private fun stopAudioMonitoring() {
        isRecording.set(false)
        audioThread?.interrupt()
        audioThread = null
    }

    private fun setShakeEnabled(enabled: Boolean) {
        if (enabled == shakeEnabled) return
        shakeEnabled = enabled
        if (enabled && accelerometer != null) {
            sensorManager?.registerListener(this, accelerometer, SensorManager.SENSOR_DELAY_UI)
        } else {
            sensorManager?.unregisterListener(this)
        }
    }

    override fun onSensorChanged(event: SensorEvent?) {
        if (!shakeEnabled || event == null || event.sensor.type != Sensor.TYPE_ACCELEROMETER) return
        val x = event.values[0] / SensorManager.GRAVITY_EARTH
        val y = event.values[1] / SensorManager.GRAVITY_EARTH
        val z = event.values[2] / SensorManager.GRAVITY_EARTH
        val gForce = sqrt((x * x + y * y + z * z).toDouble())

        if (gForce > 2.45) {
            val now = System.currentTimeMillis()
            if (now - lastShakeTimeMs > 3000L) {
                lastShakeTimeMs = now
                mainHandler.post {
                    gestureEventSink?.success("shake")
                }
            }
        }
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit

    private fun hasLocationPermission(): Boolean {
        return ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.ACCESS_FINE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED ||
            ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.ACCESS_COARSE_LOCATION
            ) == PackageManager.PERMISSION_GRANTED
    }

    @SuppressLint("MissingPermission")
    private fun getLastKnownLocation(): Location? {
        if (!hasLocationPermission()) return null
        val manager = getSystemService(Context.LOCATION_SERVICE) as? LocationManager ?: return null
        val providers = listOf(LocationManager.GPS_PROVIDER, LocationManager.NETWORK_PROVIDER)
        var best: Location? = null
        for (provider in providers) {
            try {
                val loc = manager.getLastKnownLocation(provider) ?: continue
                if (best == null || loc.accuracy < best.accuracy) {
                    best = loc
                }
            } catch (_: Exception) {
            }
        }
        return best
    }

    private fun launchSmsIntent(phone: String, message: String): Boolean {
        return try {
            val uri = Uri.parse("smsto:${phone.trim()}")
            val intent = Intent(Intent.ACTION_SENDTO, uri).apply {
                putExtra("sms_body", message)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }

    override fun onDestroy() {
        stopAudioMonitoring()
        setShakeEnabled(false)
        vibrator?.cancel()
        setTorchEnabled(false)
        super.onDestroy()
    }
}
