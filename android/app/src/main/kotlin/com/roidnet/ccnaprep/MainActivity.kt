package com.roidnet.ccnaprep

import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugins.googlemobileads.GoogleMobileAdsPlugin

class MainActivity : FlutterActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Factory id must match AdConfig.nativeFactoryId in the Flutter side.
        GoogleMobileAdsPlugin.registerNativeAdFactory(
            this,
            "mediumTemplate",
            NativeAdFactoryMedium(this)
        )
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        GoogleMobileAdsPlugin.unregisterNativeAdFactory(flutterEngine, "mediumTemplate")
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
