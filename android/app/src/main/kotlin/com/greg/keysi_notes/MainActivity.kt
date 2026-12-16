package com.greg.keysi_notes

import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors
import javax.crypto.SecretKeyFactory
import javax.crypto.spec.PBEKeySpec

class MainActivity : FlutterActivity() {
    private val cryptoExecutor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        AppUpdateHandler(this).register(flutterEngine.dartExecutor.binaryMessenger)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            PIN_CRYPTO_CHANNEL
        ).setMethodCallHandler { call, result ->
            if (call.method != PBKDF2_METHOD) {
                result.notImplemented()
                return@setMethodCallHandler
            }

            val password = call.argument<String>("password")
            val salt = call.argument<ByteArray>("salt")
            val iterations = call.argument<Int>("iterations")
            val bits = call.argument<Int>("bits")

            if (password == null || salt == null || iterations == null || bits == null) {
                result.error("INVALID_ARGS", "Missing PBKDF2 arguments.", null)
                return@setMethodCallHandler
            }

            cryptoExecutor.execute {
                try {
                    val factory = SecretKeyFactory.getInstance(PBKDF2_ALGORITHM)
                    val spec = PBEKeySpec(password.toCharArray(), salt, iterations, bits)
                    val derived = factory.generateSecret(spec).encoded
                    spec.clearPassword()
                    mainHandler.post { result.success(derived) }
                } catch (e: Throwable) {
                    mainHandler.post {
                        result.error("PBKDF2_ERROR", e.message, null)
                    }
                }
            }
        }
    }

    override fun onDestroy() {
        cryptoExecutor.shutdown()
        super.onDestroy()
    }

    companion object {
        private const val PIN_CRYPTO_CHANNEL = "com.greg.keysi_notes/pin_crypto"
        private const val PBKDF2_METHOD = "pbkdf2"
        private const val PBKDF2_ALGORITHM = "PBKDF2WithHmacSHA256"
    }
}
