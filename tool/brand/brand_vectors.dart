import 'package:habloom/app/theme/app_colors.dart';

import 'android_vectors.dart';

/// Where the generated Android vector drawables live.
const String drawableDir = 'android/app/src/main/res/drawable';

/// Every generated vector drawable: file name → content, built from
/// `FlowerGeometry` and the theme colours. Written by
/// `tool/brand/brand_assets_test.dart`, checked by
/// `test/android/brand_vectors_test.dart`.
Map<String, String> brandVectors() {
  final petal = AppColors.logoPetal.toARGB32();
  final centre = AppColors.logoCenter.toARGB32();
  return {
    'ic_launcher_foreground.xml': AndroidVectors.launcherForeground(
      petalColor: petal,
      centerColor: centre,
    ),
    'ic_launcher_monochrome.xml': AndroidVectors.launcherMonochrome(),
    'launch_flower.xml': AndroidVectors.launchFlower(
      petalColor: petal,
      centerColor: centre,
      backgroundColor: AppColors.primary.toARGB32(),
    ),
    'ic_stat_habloom.xml': AndroidVectors.notificationIcon(),
  };
}
