import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tic_tac_toe/common/local_storage.dart';
import 'package:tic_tac_toe/constants/ad_config.dart';
import 'package:tic_tac_toe/core/app.dart';
import 'package:tic_tac_toe/core/services/sound_service.dart';
import 'package:tic_tac_toe/core/theme/colors.dart';

// Mobile-only packages — imported unconditionally so tree-shaking works, but
// every call site is wrapped in `!kIsWeb` guards below.
// ignore: depend_on_referenced_packages
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:unity_ads_plugin/unity_ads_plugin.dart';

void main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb) {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: AppColors.screenBackgroundGradient.last,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarDividerColor: Colors.transparent,
      ),
    );
  }

  await LocalStorage.init();
  SoundService.init();

  if (!kIsWeb) {
    // Mobile initialisation — Firebase, App Check, and ad SDKs are all
    // mobile-only. The web build skips every block below.
    await Firebase.initializeApp();
    await FirebaseAppCheck.instance.activate(
      providerAndroid:
          kDebugMode ? AndroidDebugProvider() : AndroidPlayIntegrityProvider(),
      providerApple:
          kDebugMode ? AppleDebugProvider() : AppleAppAttestProvider(),
    );

    if (AdConfig.bannerAdEnabled ||
        AdConfig.interstitialAdEnabled ||
        AdConfig.rewardedAdEnabled) {
      await AppTrackingTransparency.requestTrackingAuthorization();
      await MobileAds.instance.initialize();
      await UnityAds.init(
        gameId: AdConfig.unityGameId,
        testMode: kDebugMode,
        onComplete: () => debugPrint('Unity Ads initialized'),
        onFailed: (error, message) =>
            debugPrint('Unity Ads init failed: $error $message'),
      );
    }
  }

  runApp(App());
}
