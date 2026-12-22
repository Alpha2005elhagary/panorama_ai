package io.appwrite.views

import android.app.Activity
import android.content.Intent
import android.os.Bundle
import com.panorama.app.panorama_mobile_app.DeepLinkBridge
import com.panorama.app.panorama_mobile_app.MainActivity

/**
 * Callback activity required by the Appwrite OAuth2 token flow.
 *
 * Receives the callback URI from the browser and hands it directly to
 * [MainActivity] so the running Flutter engine handles it in Dart.
 */
class CallbackActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val callbackData = intent?.data
        if (callbackData != null) {
            DeepLinkBridge.handleUri(callbackData.toString())
            val launchIntent = Intent(this, MainActivity::class.java).apply {
                data = callbackData
                addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            }
            startActivity(launchIntent)
        }
        finish()
    }
}
