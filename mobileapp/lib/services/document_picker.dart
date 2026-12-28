import 'package:file_picker/file_picker.dart';
import 'package:mobileapp/models/document_image.dart';

Future<DocumentImage?> pickDocument() async {
  final result = await FilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: ['jpg', 'jpeg', 'png'],
  );
  if (result.isEmpty) return null;
  final file = result.single;
  final size = await file.length();
  if (size != null && size > 5 * 1024 * 1024) {
    throw 'Choose an image up to 5 MB.';
  }
  final bytes = await file.readAsBytes();
  if (bytes.length > 5 * 1024 * 1024) {
    throw 'Choose an image up to 5 MB.';
  }
  return DocumentImage(file.name, bytes);
}
