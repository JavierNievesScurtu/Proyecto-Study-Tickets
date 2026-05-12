import 'package:flutter/material.dart';
import 'package:study_tickets/screens/arcade_screen.dart';
import 'package:study_tickets/screens/shop_screen.dart';

import 'focus_screen.dart';

class NavigationScreen extends StatefulWidget {
  const NavigationScreen({super.key});

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  // pantalla en la que estamos (empezamos en la de focus)
  var indiceActual = 1;

  // lista de pantallas
  List<Widget> listaPantallas = [ArcadeScreen(), FocusScreen(), ShopScreen()];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.yellow[100],

        // el cuerpo irá cambiando según el indice de la lista de pantallas
        body: listaPantallas[indiceActual],

        // botón de navegación abajo
        bottomNavigationBar: NavigationBar(
          labelTextStyle: WidgetStatePropertyAll(
            TextStyle(color: Colors.black, fontSize: 12),
          ),

          // botón (pantalla) seleccionada
          selectedIndex: indiceActual,
          indicatorColor: Colors.grey[800],
          // cuando pulsemos en un botón, el selectedIndex se actualiza y
          // con ello la pantalla mostrada en el body
          onDestinationSelected: (nuevoIndice) {
            setState(() {
              indiceActual = nuevoIndice;
            });
          },

          // destinos de los botones del bottomNavigationBar
          destinations: [
            NavigationDestination(
                icon: Icon(Icons.videogame_asset_sharp, color: Colors.white,),
                label: "Arcade"),

            // pantalla focus
            NavigationDestination(
              icon: Icon(Icons.access_alarms_sharp, color: Colors.white),
              label: "Focus",
            ),

            // pantalla shop
            NavigationDestination(
              icon: Icon(Icons.shopping_cart, color: Colors.white),
              label: "Shop",
            ),
          ],
          // color de fondo de los icononos de navegación
          backgroundColor: Colors.black,
        ),
      ),
    );
  }
}
