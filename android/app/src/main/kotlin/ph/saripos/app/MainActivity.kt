package ph.saripos.app

import android.media.AudioManager
import android.media.ToneGenerator
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private var toneGenerator: ToneGenerator? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "ph.saripos.app/scan_sound",
        ).setMethodCallHandler { call, result ->
            try {
                val generator = toneGenerator ?: ToneGenerator(
                    AudioManager.STREAM_MUSIC,
                    90,
                ).also { toneGenerator = it }
                when (call.method) {
                    "beep" -> {
                        generator.startTone(ToneGenerator.TONE_PROP_BEEP, 120)
                        result.success(null)
                    }
                    "error" -> {
                        generator.startTone(ToneGenerator.TONE_PROP_NACK, 200)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (_: Throwable) {
                result.success(null)
            }
        }
    }

    override fun onDestroy() {
        toneGenerator?.release()
        toneGenerator = null
        super.onDestroy()
    }
}
