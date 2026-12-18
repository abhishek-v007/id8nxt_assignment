import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class ShopPhotos {
  static final _directory = getApplicationDocumentsDirectory();
  static Future<File> file(String name) async =>
      File('${(await _directory).path}/$name');
  static Future<File?> capture() async {
    final image = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 82,
        requestFullMetadata: false);
    return image == null ? null : File(image.path);
  }
}
