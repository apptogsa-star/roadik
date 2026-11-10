import 'package:dio/dio.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';

class FileHelper {
  static Future<void> downloadAndOpenFile({
    required String url,
    required String fileName,
    Function(bool)? onLoading,
    Function(String)? onError,
  }) async {
    try {
      onLoading?.call(true);

      // 1. Get storage directory
      final directory = await getTemporaryDirectory();
      final filePath = '${directory.path}/$fileName';

      final dio = Dio();
      
      // 2. Add authorization if available
      final token = AppPreferences().token;
      if (token != null && token.isNotEmpty) {
        dio.options.headers['Authorization'] = 'Bearer $token';
      }

      // 3. Download the file
      await dio.download(
        url,
        filePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            // Can implement progress if needed
          }
        },
      );

      onLoading?.call(false);

      // 4. Open the file
      final result = await OpenFilex.open(filePath);
      
      if (result.type != ResultType.done) {
        onError?.call('Could not open file: ${result.message}');
      }
    } catch (e) {
      onLoading?.call(false);
      onError?.call('Download failed: ${e.toString()}');
    }
  }
}
