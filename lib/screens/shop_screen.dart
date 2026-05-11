import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:study_tickets/providers/ShopProvider.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:audioplayers/audioplayers.dart';

import '../models/Product.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  late TextEditingController _controllerProductName;

  final player = AudioPlayer();

  void soundBuy() async {
    await player.play(AssetSource("audios/buy.mp3"));
  }

  void soundCancelShop() async {
    await player.play(AssetSource("audios/cancel_shop.mp3"));
  }

  @override
  void initState() {
    super.initState();
    _controllerProductName = TextEditingController();

    // Cargamos los datos de Firebase al entrar en la pantalla
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ShopProvider>(context, listen: false).getUser();
    });
  }

  @override
  void dispose() {
    _controllerProductName.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Usamos un Scaffold interno para poder usar el floatingActionButton abajo a la derecha
    return Scaffold(
      backgroundColor: Colors.transparent, // Para que mantenga el fondo de tu app
      body: Consumer<ShopProvider>(
        builder: (context, shopProvider, child) {
          return Column(
            children: [
              // Banner superior de tickets
              Container(
                margin: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(width: 4, color: Colors.black),
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: const [BoxShadow(color: Colors.black, offset: Offset(4, 4))],
                ),
                width: double.infinity,
                height: 70,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Ahora se actualiza automáticamente gracias al Consumer
                    Text(
                      "¡Tienes ${shopProvider.currentUser?.totalTickets ?? 0} tickets!",
                      style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    Image.asset(giveImagenOfTickstes(shopProvider.currentUser?.totalTickets ?? 0), height: 40),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // mostramos los productos disponibles para comprar
              // importante el envolverlo en un consumer para enterarnos de los cambios
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: shopProvider.products.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, // 2 columnas
                    mainAxisSpacing: 20,
                    crossAxisSpacing: 16,
                    childAspectRatio: 2.0,
                  ),
                  itemBuilder: (context, index) {
                    Product currentProduct = shopProvider.products[index];

                    // TICKET DE cada PRODUCTO
                    return Stack(
                      // Usamos stack para añadir las muescas laterales del ticket
                      clipBehavior: Clip.none,
                      children: [
                        // Sombra sólida de abajo a la derecha
                        Positioned(top: 4, left: 4, right: -4, bottom: -4, child: Container(color: Colors.black)),
                        DottedBorder(
                          color: Colors.black,
                          strokeWidth: 3,
                          dashPattern: const [10, 4],
                          borderType: BorderType.Rect,
                          child: GestureDetector(
                            // al pulsar, damos la opcion de comprar el ticket
                            onTap: () {
                              buttonBuyTicket(currentProduct);
                            },
                            onLongPress: () {
                              Color selectedColor = currentProduct.color;
                              showDialog(
                                context: context,
                                builder: (context) {
                                  return AlertDialog(
                                    title: const Text("Cambiar color del ticket"),
                                    content: SingleChildScrollView(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          ColorPicker(
                                            pickerColor: selectedColor,
                                            onColorChanged: (color) => selectedColor = color,
                                            showLabel: false,
                                            pickerAreaHeightPercent: 0.7,
                                          ),
                                          const SizedBox(height: 28),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                            children: [
                                              ElevatedButton(
                                                onPressed: () {
                                                  shopProvider.updateProductColor(currentProduct, selectedColor);
                                                  Navigator.pop(context);
                                                },
                                                child: const Text("Guardar"),
                                              ),
                                              ElevatedButton.icon(
                                                onPressed: () {
                                                  shopProvider.deleteProduct(currentProduct);
                                                  Navigator.pop(context);
                                                },
                                                label: const Text("Eliminar"),
                                                icon: const Icon(Icons.delete, size: 16),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                            child: Card(
                              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                              // bordes rectos
                              margin: EdgeInsets.zero,
                              elevation: 0,
                              color: currentProduct.color,
                              child: Container(
                                decoration: BoxDecoration(border: Border.all(width: 2, color: Colors.black12)),
                                child: SizedBox.expand(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                        child: FittedBox(
                                          // Para que el texto se ajuste al ancho
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            currentProduct.name,
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontSize: 24,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: -0.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                      // Una línea divisoria interna le da mucha estética
                                      Container(
                                        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 20),
                                        height: 1,
                                        color: Colors.black26,
                                      ),
                                      Text(
                                        "${currentProduct.price} 🎟️",
                                        style: const TextStyle(
                                          color: Colors.black,
                                          fontSize: 22,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              // Botón inferior para añadir producto
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      buttonAddTicket();
                    },
                    label: const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        "Añadir producto",
                        style: TextStyle(fontSize: 30, color: Colors.black, fontWeight: FontWeight.bold),
                      ),
                    ),
                    icon: const Icon(Icons.add_box, color: Colors.black, size: 30),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.yellowAccent,
                      elevation: 0, // Quitamos la elevación nativa para que no choque con nuestro estilo
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(0), // Recto como los tickets
                        side: const BorderSide(width: 4, color: Colors.black),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),

      // botón de configuración de tickets
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 85.0),
        child: FloatingActionButton(
          backgroundColor: Colors.black,
          elevation: 5,
          child: const Icon(Icons.settings, color: Colors.white),
          onPressed: () => _showSettingsDialog(context),
        ),
      ),
    );
  }

  String giveImagenOfTickstes(int quantityOfTickets) {
    if (quantityOfTickets < 5) return "assets/images/few_tickets.png";
    if (quantityOfTickets < 10) return "assets/images/half_tickets.png";
    return "assets/images/many_tickets.png";
  }

  void _showSettingsDialog(BuildContext context) {
    final shopProvider = Provider.of<ShopProvider>(context, listen: false);
    int selectedMinutes = shopProvider.currentUser?.minutesToWinTickets ?? 60;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.yellow[100],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Colors.black, width: 4),
          ),
          title: const Row(
            children: [
              Icon(Icons.timer, color: Colors.black),
              SizedBox(width: 10),
              Text("Configurar tiempo", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "¿A cuántos minutos equivale 1 ticket?",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.black87),
              ),
              const SizedBox(height: 20),
              Container(
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.black, width: 2),
                ),
                child: CupertinoPicker(
                  itemExtent: 40,
                  scrollController: FixedExtentScrollController(initialItem: selectedMinutes - 1),
                  onSelectedItemChanged: (index) => selectedMinutes = index + 1,
                  children: List.generate(180, (index) => Center(child: Text("${index + 1} minutos"))),
                ),
              ),
            ],
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "CANCELAR",
                      style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      shopProvider.updateTargetMinutes(selectedMinutes);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white),
                    child: const Text("GUARDAR"),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void buttonAddTicket() {
    // usamos listen: false porque estamos dentro de una función, no en el build
    final shopProvider = Provider.of<ShopProvider>(context, listen: false);
    int quantityOfTickets = 1;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            return AlertDialog(
              backgroundColor: Colors.yellow[100],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Colors.black, width: 4),
              ),
              title: const Row(
                children: [
                  Icon(Icons.stars, color: Colors.orange, size: 30),
                  SizedBox(width: 10),
                  Text("NUEVO PREMIO", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // elegir el nombre
                    TextFormField(
                      controller: _controllerProductName,
                      style: const TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        hintText: "Escribe el premio...",
                        filled: true,
                        fillColor: Colors.white,
                        prefixIcon: const Icon(Icons.shopping_bag, color: Colors.black),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Colors.black, width: 2),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Colors.red, width: 3),
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),

                    const Text("¿CUÁNTO COSTARÁ?", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 10),

                    // elegir el precio
                    Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.black, width: 2),
                      ),
                      child: CupertinoPicker(
                        itemExtent: 40,
                        magnification: 1.2,
                        useMagnifier: true,
                        onSelectedItemChanged: (index) => updateDialog(() => quantityOfTickets = index + 1),
                        children: List.generate(
                          100,
                          (index) => Center(
                            child: Text("${index + 1} 🎟️", style: const TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Botón de confirmar la creación
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          shopProvider.addProductToDataBase(
                            _controllerProductName.text,
                            quantityOfTickets,
                            Colors.white,
                          );
                          _controllerProductName.clear();
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.check_circle, size: 28),
                        label: const Text("¡LISTO!", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                          elevation: 5,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(color: Colors.black, width: 3),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void buttonBuyTicket(Product currentProduct) {
    final shopProvider = Provider.of<ShopProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.yellow[100],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Colors.black, width: 4), // Borde grueso estilo cómic
          ),
          title: Column(
            children: [
              Icon(Icons.shopping_cart_checkout, size: 50, color: Colors.black),
              SizedBox(height: 10),
              Text("¿Confirmar compra?", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  currentProduct.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20, fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(10)),
                  child: Text(
                    "PRECIO: ${currentProduct.price} 🎟️",
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Botón de cancelar
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.cancel, color: Colors.red, size: 50),
                  ),
                  // Botón de confirmar compra
                  IconButton(
                    onPressed: () async {
                      if (await shopProvider.buyProduct(currentProduct)) {
                        soundBuy();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: Colors.green,
                            content: Text("¡DISFRUTA TU PREMIO! 🥳", style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        );
                        Navigator.pop(context);
                      } else {
                        soundCancelShop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: Colors.red,
                            content: Text("¡NECESITAS MÁS TICKETS! 🎟️", style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        );
                        Navigator.pop(context);
                      }
                    },
                    icon: const Icon(Icons.check_circle, color: Colors.green, size: 50),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
