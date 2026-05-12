import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:study_tickets/models/Product.dart';
import 'package:study_tickets/models/UserModel.dart';

class ShopProvider extends ChangeNotifier {
  final List<Product> _products = [];
  UserModel? _currentUser;

  List<Product> get products => _products;

  UserModel? get currentUser => _currentUser;

  // convertimos el usuario actual de la base de datos a objeto usuario
  String? get idCurrentUser => FirebaseAuth.instance.currentUser?.uid;

  Future<void> getUser() async {
    if (idCurrentUser == null) return;

    // Cogemos el documento asociado al usuario actual
    var userDocument = await FirebaseFirestore.instance.collection("users").doc(idCurrentUser).get();

    if (userDocument.exists) {
      // convertimos ese documento del usuario actual a un objeto usuario
      Map<String, dynamic> data = userDocument.data()!;
      _currentUser = UserModel.fromJson(data);

      // Una vez tenemos al usuario, cargamos sus productos de la base de datos
      await getProductsFromDatabase();

      notifyListeners();
    }
  }

  // Metodo para cargar los productos desde Firebase
  Future<void> getProductsFromDatabase() async {
    if (idCurrentUser == null) return;

    var querySnapshot = await FirebaseFirestore.instance
        .collection("users")
        .doc(idCurrentUser)
        .collection("products")
        .get();

    _products.clear(); // Limpiamos la lista local para no duplicar
    for (var doc in querySnapshot.docs) {
      _products.add(Product.fromJson(doc.data()));
    }
    notifyListeners();
  }

  // METODO ENCARGADO DE CREAR Y GUARDAR UN NUEVO PRODUCTO EN LA BASE DE DATOS
  Future<void> addProductToDataBase(String productName, int productPrice, Color productColor) async {
    // guardamos el id del usuario actual
    String idUser = FirebaseAuth.instance.currentUser!.uid;

    // reservamos un espacio para el nuevo producto (.doc())
    // en los productos (.collection("products")) del usuario actual
    // además esté nos da la ID (el hueco) donde después meteremos el producto
    DocumentReference documentReference = FirebaseFirestore.instance
        .collection("users")
    // cogemos el usuario con el id del ususario actual
        .doc(idUser)
    // de ese usuario cogemos sus productos
        .collection("products")
    // creamos un nuevo producto
        .doc();

    // una vez tenemos su id (hueco), creamos el producto
    Product product = Product(id: documentReference.id, name: productName, price: productPrice, color: productColor);

    // al espacio en los productos (.collection("products")) que creamos
    // para el nuevo producto ahora si, le añadimos el producto
    // para ello debemos convertirlo al formato que acepta la base de datos
    // en nuestro caso Map<String, dynamic> que es literal un Json en la BD
    await documentReference.set(product.toJson());

    // añadimos tambien a la lista de productos en local y notificamos del cambio
    _products.add(product);
    notifyListeners();
  }

  // metodo encargado de cambiar el color de un producto
  // tanto en la base de datos como en local
  Future<void> updateProductColor(Product product, Color newColor) async {
    // guardamos el usuario actual para acceder a sus productos
    String idUser = FirebaseAuth.instance.currentUser!.uid;

    // accedemos al producto que queremos actualiza
    // usuario --> productos --> productoAActualizar
    await FirebaseFirestore.instance.collection("users").doc(idUser).collection("products").doc(product.id).update({
      "color": newColor.value,
    });

    // también cambiamos el valor en local y notificamos
    product.color = newColor;
    notifyListeners();
  }

  /// Metodo encargado de simular la compra del producto, revisando
  /// si el usuario iene los sufientes ticktes para devolver true si
  /// se ha podido comprar o false si no
  Future<bool> buyProduct(Product product) async {
    if (currentUser == null || currentUser!.totalTickets < product.price) {
      return false;
    }

    int newQuantityTickstes = currentUser!.totalTickets - product.price;

    await FirebaseFirestore.instance.collection("users").doc(idCurrentUser).update({
      "totalTickets": newQuantityTickstes,
    });

    // actualizamos los datos del usuario
    _currentUser = UserModel(
      id: currentUser!.id,
      email: currentUser!.email,
      totalTickets: newQuantityTickstes,
      minutesToWinTickets: currentUser!.minutesToWinTickets,
      goldenTickets: currentUser!.goldenTickets,
      stickersCollection: currentUser!.stickersCollection,
    );

    notifyListeners();
    return true;
  }

  Future<void> deleteProduct(Product product) async {
    // eliminamos el prodcuto de la base de datos y del provider
    await FirebaseFirestore.instance
        .collection("users")
        .doc(idCurrentUser)
        .collection("products")
        .doc(product.id)
        .delete();

    _products.removeWhere((p) => p.id == product.id);

    notifyListeners();
  }

  // Metodo para actualizar los minutos que equivalen a un ticket en Firebase
  Future<void> updateTargetMinutes(int newMinutes) async {
    if (idCurrentUser == null) return;

    await FirebaseFirestore.instance.collection("users").doc(idCurrentUser).update({
      "minutes_to_win_ticket": newMinutes,
    });

    // Actualizamos el usuario en local para que la UI se entere
    _currentUser = UserModel(
      id: currentUser!.id,
      email: currentUser!.email,
      totalTickets: currentUser!.totalTickets,
      minutesToWinTickets: newMinutes,
      goldenTickets: currentUser!.goldenTickets,
      stickersCollection: currentUser!.stickersCollection,
    );

    notifyListeners();
  }

  // metodo para añadir tickets al usuario
  Future<void> addTickets(int cantidad) async {
    if (idCurrentUser == null || _currentUser == null || cantidad <= 0) return;

    int newTotal = _currentUser!.totalTickets + cantidad;

    // Actualizamos en Firebase
    await FirebaseFirestore.instance.collection("users").doc(idCurrentUser).update({"totalTickets": newTotal});

    // Actualizamos el usuario en local para que todas las pantallas se refresquen
    _currentUser = UserModel(
      id: _currentUser!.id,
      email: _currentUser!.email,
      totalTickets: newTotal,
      minutesToWinTickets: _currentUser!.minutesToWinTickets,
      goldenTickets: _currentUser!.goldenTickets,
      stickersCollection: _currentUser!.stickersCollection,
    );

    notifyListeners();
  }

  // TICKETS DORADOS -------------------------------------------------------

  // Metodo para añadir tickets dorados al usuario (probabilidad del 1%)
  Future<void> addGoldenTicket() async {
    if (idCurrentUser == null || _currentUser == null) return;

    int newTotalGoldenTickets = (_currentUser!.goldenTickets) + 1;

    // Actualizamos en Firebase
    await FirebaseFirestore.instance
        .collection("users")
        .doc(idCurrentUser)
        .update({"goldenTickets": newTotalGoldenTickets});

    // Actualizamos el objeto local
    _currentUser = UserModel(
      id: _currentUser!.id,
      email: _currentUser!.email,
      totalTickets: _currentUser!.totalTickets,
      minutesToWinTickets: _currentUser!.minutesToWinTickets,
      goldenTickets: newTotalGoldenTickets,
      stickersCollection: _currentUser!.stickersCollection,
    );

    notifyListeners();
  }

  // metodo encargado de simular el uso de un ticket dorado
  Future<bool> useGoldenTicket() async {
    if (idCurrentUser == null || _currentUser == null || _currentUser!.goldenTickets <= 0) {
      return false;
    }
    int newGoldenTicketsTotal = _currentUser!.goldenTickets - 1;

    // Actualizamos Firebase
    await FirebaseFirestore.instance
        .collection("users")
        .doc(idCurrentUser)
        .update({"goldenTickets": newGoldenTicketsTotal});

    // Actualizamos localmente

    _currentUser = UserModel(
      id: _currentUser!.id,
      email: _currentUser!.email,
      totalTickets: _currentUser!.totalTickets,
      minutesToWinTickets: _currentUser!.minutesToWinTickets,
      goldenTickets: newGoldenTicketsTotal,
      stickersCollection: _currentUser!.stickersCollection,
    );

    notifyListeners();
    return true;
  }

  Future<void> refreshUser() async {
    if (idCurrentUser == null) return;

    try {
      // Buscamos los datos actualizados a Firestore
      var userDocument = await FirebaseFirestore.instance
          .collection("users")
          .doc(idCurrentUser)
          .get();

      if (userDocument.exists) {
        // Actualizamos los datos del usuario actual por sus datos ya actualzados en la abse de datos
        Map<String, dynamic> data = userDocument.data()!;
        _currentUser = UserModel.fromJson(data);

        // Avisamos a la pantalla Arcade de que los tickets han cambiado
        notifyListeners();
      }
    } catch (e) {
      print("Error al refrescar usuario: $e");
    }
  }
}