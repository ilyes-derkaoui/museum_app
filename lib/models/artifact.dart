class Artifact {
  final int id;
  final String name;
  final String description;
  final int categoryId;
  final String qrCode;
  final bool has3d;
  final List<String> images;
  final String? categoryName;
  final int? floor;
  final int scanCount;
  final Map<String, String> translations; // lang_code -> description

  Artifact({
    required this.id,
    required this.name,
    required this.description,
    required this.categoryId,
    required this.qrCode,
    required this.has3d,
    required this.images,
    this.categoryName,
    this.floor,
    this.scanCount = 0,
    this.translations = const {},
  });

  factory Artifact.fromJson(Map<String, dynamic> json) {
    // Images
    var imagesList = <String>[];
    if (json['images'] != null) {
      imagesList =
          List<String>.from(json['images'].map((img) => img['image_path'] ?? img));
    }

    // Category name
    String? catName;
    if (json['category'] != null) {
      catName = json['category']['name'];
    }

    // Translations
    Map<String, String> trans = {};
    if (json['translations'] != null && json['translations'] is Map) {
      json['translations'].forEach((k, v) {
        trans[k.toString()] = v.toString();
      });
    }

    return Artifact(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      categoryId: json['category_id'] ?? 0,
      qrCode: json['qr_code'] ?? '',
      has3d: json['has_3d'] == true || json['has_3d'] == 1,
      images: imagesList,
      categoryName: catName,
      floor: json['floor'],
      scanCount: json['scan_count'] ?? 0,
      translations: trans,
    );
  }

  String translatedDescription(String langCode) {
    return translations[langCode] ?? description;
  }
}
