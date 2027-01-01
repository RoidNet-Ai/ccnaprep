package com.roidnet.ccnaprep

import android.content.Context
import android.view.LayoutInflater
import android.widget.Button
import android.widget.ImageView
import android.widget.TextView
import com.google.android.gms.ads.nativead.NativeAd
import com.google.android.gms.ads.nativead.NativeAdView
import io.flutter.plugins.googlemobileads.GoogleMobileAdsPlugin

/**
 * Medium native ad used inside app lists. The Dart side labels the card as an
 * ad, so this layout carries no label of its own.
 */
class NativeAdFactoryMedium(private val context: Context) :
    GoogleMobileAdsPlugin.NativeAdFactory {

    override fun createNativeAd(
        nativeAd: NativeAd,
        customOptions: MutableMap<String, Any>?
    ): NativeAdView {
        val adView = LayoutInflater.from(context)
            .inflate(R.layout.native_ad_medium, null) as NativeAdView

        val headline = adView.findViewById<TextView>(R.id.ad_headline)
        val body = adView.findViewById<TextView>(R.id.ad_body)
        val advertiser = adView.findViewById<TextView>(R.id.ad_advertiser)
        val callToAction = adView.findViewById<Button>(R.id.ad_call_to_action)
        val icon = adView.findViewById<ImageView>(R.id.ad_app_icon)

        headline.text = nativeAd.headline
        adView.headlineView = headline

        if (nativeAd.body.isNullOrEmpty()) {
            body.visibility = android.view.View.GONE
        } else {
            body.text = nativeAd.body
            adView.bodyView = body
        }

        if (nativeAd.advertiser.isNullOrEmpty()) {
            advertiser.visibility = android.view.View.GONE
        } else {
            advertiser.text = nativeAd.advertiser
            adView.advertiserView = advertiser
        }

        if (nativeAd.callToAction.isNullOrEmpty()) {
            callToAction.visibility = android.view.View.GONE
        } else {
            callToAction.text = nativeAd.callToAction
            adView.callToActionView = callToAction
        }

        if (nativeAd.icon != null) {
            icon.setImageDrawable(nativeAd.icon!!.drawable)
            adView.iconView = icon
        } else {
            icon.visibility = android.view.View.GONE
        }

        adView.setNativeAd(nativeAd)
        return adView
    }
}
