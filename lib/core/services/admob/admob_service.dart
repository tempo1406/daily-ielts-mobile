import 'dart:io';

class AdmobService {
  static String get bannerAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/6300978111';
      // return 'ca-app-pub-9122469293416180/4362146369';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/2934735716';
      // return 'ca-app-pub-9122469293416180/8472781763';
    }
    throw UnsupportedError('Unsupported platform');
  }

  static String get rewardedAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/5224354917';
      // return 'ca-app-pub-9122469293416180/7777777777';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/1712485313';
      // return 'ca-app-pub-9122469293416180/8888888888';
    }
    throw UnsupportedError('Unsupported platform');
  }
}
