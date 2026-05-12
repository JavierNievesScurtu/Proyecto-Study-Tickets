class Sticker {
  final int id;
  final String name;
  final String rarity;
  final String imageUrl;
  final String history;

  Sticker({
    required this.id,
    required this.name,
    required this.rarity,
    required this.imageUrl,
    required this.history,
  });

  // Este metodo mapea el JSON de la API a Flutter
  factory Sticker.fromJson(Map<String, dynamic> json) {
    return Sticker(
      id: json['id'],
      name: json['name'],
      rarity: json['rarity'],
      imageUrl: json['image_url'],
      history: json['history'],
    );
  }
}