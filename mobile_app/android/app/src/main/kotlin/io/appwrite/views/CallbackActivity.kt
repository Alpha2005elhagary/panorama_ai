package io.appwrite.views

import android.app.Activity
import android.content.Intent
import android.os.Bundle
import com.panorama.app.panorama_mobile_app.MainActivity

/**
 * Callback activity for the Appwrite OAuth2 token / recovery flow.
 *
 * Receives the callback URI from the browser and hands it to [MainActivity].
 * MainActivity forwards it to Dart through DeepLinkBridge, either as a pending
 * URI on cold start or as a live method call when the app is already running.
 */
class CallbackActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val callbackData = intent?.data
        if (callbackData != null) {
            val launchIntent = Intent(this, MainActivity::class.java).apply {
                data = callbackData
                addFlags(
                    Intent.FLAG_ACTIVITY_NEW_TASK or
                        Intent.FLAG_ACTIVITY_CLEAR_TOP or
                        Intent.FLAG_ACTIVITY_SINGLE_TOP
                )
            }
            startActivity(launchIntent)
        }
        finish()
    }
}
