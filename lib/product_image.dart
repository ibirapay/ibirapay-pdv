import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

/// `<documents>/product-images`, set once at start (tests point it at a temp dir).
/// products.image_path holds only the file NAME inside it.
Directory? productImagesDir;

Future<void> initProductImages() async {
  final docs = await getApplicationDocumentsDirectory();
  productImagesDir = await Directory('${docs.path}/product-images').create(recursive: true);
}

/// Copy a picked photo in under a fresh name and return that name.
Future<String> storeProductImage(String sourcePath) async {
  final name = '${DateTime.now().microsecondsSinceEpoch}.jpg';
  await File(sourcePath).copy('${productImagesDir!.path}/$name');
  return name;
}

void deleteProductImage(String? name) {
  final dir = productImagesDir;
  if (dir == null || name == null || name.contains('/')) return;
  try {
    File('${dir.path}/$name').deleteSync();
  } on FileSystemException {
    // already gone: nothing to clean
  }
}

/// The product photo, or a plain icon when there is none or the file went missing (never breaks a row).
class ProductThumb extends StatelessWidget {
  const ProductThumb(this.name, {super.key, this.size = 48});
  final String? name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final dir = productImagesDir, n = name;
    final file = dir == null || n == null || n.contains('/') ? null : File('${dir.path}/$n');
    final icon = Icon(Icons.inventory_2_outlined, size: size * 0.55, color: Theme.of(context).colorScheme.outline);
    return SizedBox.square(
      dimension: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child:
            file == null ||
                !file
                    .existsSync() // errorBuilder is only for a corrupt file
            ? Center(child: icon)
            : Image.file(
                file,
                fit: BoxFit.cover,
                cacheWidth: (size * 2).round(),
                errorBuilder: (_, _, _) => Center(child: icon),
              ),
      ),
    );
  }
}
