package org.aossie.letter_helper

import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    // One thread, so two scans can never use Tesseract at the same time.
    private val worker = Executors.newSingleThreadExecutor()
    private val mainThread = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method != "scan") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val request =
                    ScanRequest(
                        imagePath = call.argument<String>("imagePath")!!,
                        outputPath = call.argument<String>("outputPath")!!,
                        dataPath = call.argument<String>("dataPath")!!,
                        attempts = call.argument<List<String>>("attempts")!!,
                        goodConfidence = call.argument<Int>("goodConfidence")!!,
                        maxSide = call.argument<Int>("maxSide")!!,
                        jpegQuality = call.argument<Int>("jpegQuality")!!,
                    )
                worker.execute {
                    try {
                        val page = LetterScanner.scan(request)
                        mainThread.post { result.success(page) }
                    } catch (e: Exception) {
                        mainThread.post { result.error("scan_failed", e.message, null) }
                    } catch (e: OutOfMemoryError) {
                        mainThread.post { result.error("scan_failed", "The photo is too large", null) }
                    }
                }
            }
    }

    override fun onDestroy() {
        worker.shutdown()
        super.onDestroy()
    }

    private companion object {
        const val CHANNEL = "org.aossie.letter_helper/scanner"
    }
}
