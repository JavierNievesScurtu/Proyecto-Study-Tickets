import 'dart:ui';

class Product {
  String id;
  String name;
  int price;
  Color color;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.color,
  });

  // factory para convetir un json de producto a un objeto producto
  factory Product.fromJson(Map<String, dynamic> jsonProduct) {
    return Product(
      id: jsonProduct["id"],
      name: jsonProduct["name"],
      price: jsonProduct["price"],
      color: Color(jsonProduct["color"]),
    );
  }

  // metodo encargado de convetir el producto seleccionado
  // a un Map para el Json de la base de datos
  Map<String, dynamic> toJson() {
    Map<String, dynamic> jsonProduct;

    jsonProduct = {
      "id": id,
      "name": name,
      "price": price,
      "color": color.value,
    };

    return jsonProduct;
  }
}
