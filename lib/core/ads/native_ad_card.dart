import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../billing/billing.dart';
import '../l10n/strings.dart';
import 'ad_config.dart';

/// Native ad inside a list. It is labelled as an ad, and it collapses to
/// nothing while loading, on no fill, when the format has no unit id for this
/// build, or when the user is pro: no empty card is ever left behind.
class NativeAdCard extends ConsumerStatefulWidget {
  const NativeAdCard({super.key, this.height = 260});
  final double height;

  @override
  ConsumerState<NativeAdCard> createState() => _NativeAdCardState();
}

class _NativeAdCardState extends ConsumerState<NativeAdCard> {
  NativeAd? _ad;
  bool _loaded = false;
  bool _requested = false;
  int _retryDelay = 2;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requested) return;
    _requested = true;
    if (!AdConfig.hasNative || !AdConfig.adsReady.value) {
      AdConfig.adsReady.addListener(_onReady);
      return;
    }
    _load();
  }

  void _onReady() {
    if (AdConfig.adsReady.value) {
      AdConfig.adsReady.removeListener(_onReady);
      if (mounted) _load();
    }
  }

  void _load() {
    if (!mounted || ref.read(billingProvider).pro) return;
    if (!AdConfig.hasNative) return;
    final ad = NativeAd(
      adUnitId: AdConfig.nativeUnitId,
      factoryId: AdConfig.nativeFactoryId,
      request: AdRequest(nonPersonalizedAds: AdConfig.nonPersonalized),
      listener: NativeAdListener(
        onAdLoaded: (_) {
          _retryDelay = 2;
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          _ad = null;
          debugPrint('Native ad failed: $error');
          Future<void>.delayed(Duration(seconds: _retryDelay), () {
            if (mounted) _load();
          });
          _retryDelay = (_retryDelay * 2).clamp(2, 64);
        },
      ),
    );
    _ad = ad;
    ad.load();
  }

  @override
  void dispose() {
    AdConfig.adsReady.removeListener(_onReady);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(billingProvider).pro) return const SizedBox.shrink();
    final ad = _ad;
    if (!_loaded || ad == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('adLabel'),
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 4),
          Card(
            clipBehavior: Clip.antiAlias,
            child: SizedBox(
              height: widget.height,
              width: double.infinity,
              child: AdWidget(ad: ad),
            ),
          ),
        ],
      ),
    );
  }
}
