import 'dart:io';

import 'package:path/path.dart' as p;

/// Resolves relative image paths to absolute local paths.
///
/// Uses a convention-based directory structure:
/// - `catalog/categories/{id}.{ext}`
/// - `catalog/products/{id}.{ext}`
///
/// The `baseDir` is the app's documents directory at runtime,
/// or a temp directory for testing.
class ImageService {
  ImageService({required String baseDir}) : _baseDir = baseDir;

  final String _baseDir;

  /// Converts a relative path to an absolute local path.
  String resolveFullPath(String relativePath) {
    return p.join(_baseDir, relativePath);
  }

  /// Saves a product image. Returns the relative path.
  Future<String> saveProductImage({
    required String productId,
    required File sourceFile,
  }) async {
    final ext = p.extension(sourceFile.path).isEmpty
        ? '.jpg'
        : p.extension(sourceFile.path);
    final relativePath = 'catalog/products/$productId$ext';
    return _saveFile(sourceFile, relativePath);
  }

  /// Saves a category image. Returns the relative path.
  Future<String> saveCategoryImage({
    required String categoryId,
    required File sourceFile,
  }) async {
    final ext = p.extension(sourceFile.path).isEmpty
        ? '.jpg'
        : p.extension(sourceFile.path);
    final relativePath = 'catalog/categories/$categoryId$ext';
    return _saveFile(sourceFile, relativePath);
  }

  /// Deletes an image file at the given relative path if it exists.
  Future<void> deleteImage(String relativePath) async {
    final file = File(resolveFullPath(relativePath));
    if (file.existsSync()) {
      await file.delete();
    }
  }

  Future<String> _saveFile(File source, String relativePath) async {
    final destination = File(resolveFullPath(relativePath));
    await destination.parent.create(recursive: true);
    await source.copy(destination.path);
    return relativePath;
  }
}
