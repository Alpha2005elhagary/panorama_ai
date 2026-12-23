package com.panorama.app.panorama_mobile_app

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Shared bridge between Android activities receiving the Appwrite OAuth2
 * callback URI and the running Flutter engine.
 */
object DeepLinkBridge {
    const val CHANNEL = "panorama/deep_link"
    const val SCHEME = "appwrite-callback-6b29b8d20000318c7773"

    @Volatile
    var pendingUri: String? = null

    @Volatile
    var channel: MethodChannel? = null

    @Volatile
    private var lastUri: String? = null

    @Volatile
    private var lastUriAt: Long = 0L

    /**
     * Records [uri] and forwards it to Dart when an engine is attached.
     * Ignores URIs that do not belong to the OAuth2 callback scheme and
     * ignores duplicates delivered twice for the same redirect.
     */
    fun handleUri(uri: String?) {
        if (uri.isNullOrBlank()) return
        if (!uri.startsWith("$SCHEME://")) return
        val now = System.currentTimeMillis()
        if (uri == lastUri && now - lastUriAt < 5000L) return
        lastUri = uri
        lastUriAt = now
        pendingUri = uri
        channel?.invokeMethod("onDeepLink", uri)
    }

    /** Returns and clears any pending cold-start callback URI. */
    fun consumePendingUri(): String? {
        val current = pendingUri
        pendingUri = null
        return current
    }
}

/** Base class for activities that can receive the Appwrite OAuth2 callback. */
abstract class DeepLinkFlutterActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DeepLinkBridge.CHANNEL)
        DeepLinkBridge.channel = methodChannel

        methodChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "getPendingDeepLink" -> result.success(DeepLinkBridge.consumePendingUri())
                "onDeepLinkDisposed" -> result.success(null)
                else -> result.notImplemented()
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        DeepLinkBridge.handleUri(intent?.data?.toString())
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        DeepLinkBridge.handleUri(intent.data?.toString())
    }
}
