package com.roidnet.ccnaprep

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugins.googlemobileads.GoogleMobileAdsPlugin

class MainActivity : FlutterActivity() {

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Factory id must match AdConfig.nativeFactoryId on the Flutter side.
        GoogleMobileAdsPlugin.registerNativeAdFactory(
            flutterEngine,
            "mediumTemplate",
            NativeAdFactoryMedium(this)
        )
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        GoogleMobileAdsPlugin.unregisterNativeAdFactory(flutterEngine, "mediumTemplate")
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
