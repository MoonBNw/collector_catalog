import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ImageService {
  final ImagePicker _picker = ImagePicker();

  Future<String?> pickAndSaveImage() async {
    final XFile? selected = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1600,
    );
    if (selected == null) return null;

    final directory = await getApplicationDocumentsDirectory();
    final imagesDirectory = Directory(p.join(directory.path, 'item_images'));
    if (!await imagesDirectory.exists()) {
      await imagesDirectory.create(recursive: true);
    }
    final extension = p.extension(selected.path).isEmpty
        ? '.jpg'
        : p.extension(selected.path);
    final fileName = 'item_${DateTime.now().microsecondsSinceEpoch}$extension';
    final saved = await File(selected.path).copy(p.join(imagesDirectory.path, fileName));
    return saved.path;
  }
}
