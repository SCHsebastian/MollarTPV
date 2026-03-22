// test/core/core_data/services/image_service_test.dart
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_tpv/core/core_data/services/image_service.dart';

void main() {
  late ImageService imageService;
  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('image_service_test_');
    imageService = ImageService(baseDir: tempDir.path);
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('ImageService', () {
    test('resolveFullPath returns absolute path from relative', () {
      final result = imageService.resolveFullPath('catalog/products/p1.jpg');
      expect(result, '${tempDir.path}/catalog/products/p1.jpg');
    });

    test('saveImage writes file and returns relative path', () async {
      final sourceFile = File('${tempDir.path}/source.jpg')
        ..writeAsBytesSync([0xFF, 0xD8, 0xFF]); // fake JPEG header

      final relativePath = await imageService.saveProductImage(
        productId: 'prod-1',
        sourceFile: sourceFile,
      );

      expect(relativePath, 'catalog/products/prod-1.jpg');
      expect(
        File(imageService.resolveFullPath(relativePath)).existsSync(),
        isTrue,
      );
    });

    test('deleteImage removes file if it exists', () async {
      const relativePath = 'catalog/products/prod-1.jpg';
      final fullPath = imageService.resolveFullPath(relativePath);
      final file = File(fullPath);
      file.parent.createSync(recursive: true);
      file.writeAsBytesSync([0xFF]);

      await imageService.deleteImage(relativePath);

      expect(file.existsSync(), isFalse);
    });

    test('deleteImage does nothing if file does not exist', () async {
      // Should not throw
      await imageService.deleteImage('catalog/products/nonexistent.jpg');
    });
  });
}
