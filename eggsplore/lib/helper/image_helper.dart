import 'package:eggsplore/constants/api_config.dart';
class ImageHelper {
  static const String _androidEmulatorUrl = ApiConfig.serverUrl;

  static String getImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return '';
    }

    final cleanedPath = imagePath.startsWith('/') 
        ? imagePath.substring(1) 
        : imagePath;

    return "$_androidEmulatorUrl/$cleanedPath";
  }
}