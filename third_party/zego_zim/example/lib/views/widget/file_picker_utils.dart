import 'package:file_picker/file_picker.dart';

class FilePickerUtils {
  /// 通用文件选择器
  static Future<List<String>?> pickFiles({
    List<String>? allowedExtensions, // 例如 ['jpg', 'png'] 或 ['mp4']
    bool allowMultiple = false,
  }) async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: allowMultiple,
      type: allowedExtensions == null ? FileType.any : FileType.custom,
      allowedExtensions: allowedExtensions,
    );

    if (result != null && result.files.isNotEmpty) {
      return result.paths.whereType<String>().toList();
    }
    return null;
  }

  /// 选择图片
  static Future<List<String>?> pickImages({bool allowMultiple = false}) {
    return pickFiles(
      allowedExtensions: ['jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp'],
      allowMultiple: allowMultiple,
    );
  }

  /// 选择视频
  static Future<List<String>?> pickVideos({bool allowMultiple = false}) {
    return pickFiles(
      allowedExtensions: ['mp4', 'mov', 'avi', 'mkv', 'webm'],
      allowMultiple: allowMultiple,
    );
  }

  /// 选择音频
  static Future<List<String>?> pickAudios({bool allowMultiple = false}) {
    return pickFiles(
      allowedExtensions: ['mp3', 'wav', 'aac', 'flac', 'ogg'],
      allowMultiple: allowMultiple,
    );
  }
}
