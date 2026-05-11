import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:study_tickets/providers/ShopProvider.dart';

class ArcadeScreen extends StatefulWidget {
  const ArcadeScreen({super.key});

  @override
  State<ArcadeScreen> createState() => _ArcadeScreenState();
}

class _ArcadeScreenState extends State<ArcadeScreen> {
  // estilo retro del texto, lo definimos aquí para no repetir código abajo.
  final TextStyle _retroStyle = GoogleFonts.vt323(fontSize: 22, color: Colors.white, fontWeight: FontWeight.bold);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      body: SafeArea(
        // El Column principal organiza la pantalla arriba y el mueble abajo
        child: Column(
          children: [
            // título de la máquina
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                border: const Border(bottom: BorderSide(color: Colors.black, width: 5)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("MÁQUINA ARCADE", style: GoogleFonts.pressStart2p(fontSize: 18, color: Colors.black)),
                  const Text("🕹️", style: TextStyle(fontSize: 24)),
                ],
              ),
            ),

            // Máquina arcade
            Expanded(
              // Forma de la máquina y borde (Exterior)
              child: Container(
                width: double.infinity, // Forzamos a que se extienda a los lados
                margin: const EdgeInsets.fromLTRB(10, 0, 10, 0), // Un pequeño espacio lateral
                decoration: BoxDecoration(
                  color: Colors.red[700],
                  // redondeamos solo arriba
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  border: const Border(
                    left: BorderSide(color: Colors.black, width: 4),
                    right: BorderSide(color: Colors.black, width: 4),
                    top: BorderSide(color: Colors.black, width: 4),
                  ),
                ),

                // Interior
                child: Column(
                  children: [
                    // --- CAJA DE LA PANTALLA DE JUEGO (Proporción 3 de 5) ---
                    Expanded(
                      flex: 3,
                      child: Container(
                        width: double.infinity,
                        // le metemos margen para que parezca una pantalla
                        margin: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey[800]!, width: 3),
                        ),

                        // PANTALLA DE JUEGO
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.help_outline, size: 80, color: Colors.white),
                              const SizedBox(height: 15),
                              Text("¡GASTA TU TICKET DORADO!", style: _retroStyle),
                              Text("PREMIOS INCREÍBLES ESPERAN...", style: _retroStyle.copyWith(fontSize: 18)),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // --- CAJA DE BOTONES PARA USAR LA MÁQUINA ---
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 25),
                      decoration: BoxDecoration(
                        color: Colors.red[800],
                        // Línea negra que separa la pantalla de los botones de la máquina
                        border: const Border(top: BorderSide(color: Colors.black, width: 4)),
                      ),
                      // BOTONES DE LA MÁQUINA
                      child: Row(
                        children: [
                          // IZQUIERDA: Información de tickets (Usamos Expanded para que no se peguen)
                          Expanded(
                            flex: 3,
                            child: Consumer<ShopProvider>(
                              builder: (context, shopProviderUpdated, child) {
                                final totalTickets = shopProviderUpdated.currentUser?.totalTickets ?? 0;
                                final totalGoldenTickets = shopProviderUpdated.currentUser?.goldenTickets ?? 0;

                                return Column(
                                  children: [
                                    // CONTADOR DE TICKETS NORMALES
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: Colors.black,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: Colors.grey[800]!, width: 2),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                "TICKETS",
                                                style: _retroStyle.copyWith(fontSize: 14, color: Colors.red[100]!),
                                              ),
                                              Text(
                                                totalTickets.toString().padLeft(5, '0'),
                                                style: _retroStyle.copyWith(fontSize: 24),
                                              ),
                                            ],
                                          ),
                                          const Text("🎟️", style: TextStyle(fontSize: 25)),
                                        ],
                                      ),
                                    ),

                                    // separación
                                    const SizedBox(height: 12),

                                    // CONTADOR DE TICKETS DORADOS
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: Colors.black,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: const Color(0xFFFFD700), width: 2), // Borde dorado
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                "DORADOS",
                                                style: _retroStyle.copyWith(
                                                  fontSize: 14,
                                                  color: const Color(0xFFFFD700),
                                                ),
                                              ),
                                              Text(
                                                totalGoldenTickets.toString().padLeft(5, '0'),
                                                style: _retroStyle.copyWith(fontSize: 24),
                                              ),
                                            ],
                                          ),
                                          const Text("🎫✨", style: TextStyle(fontSize: 25)),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),

                          // separamos los indicadores de tickets de la ranura para jugar
                          const SizedBox(width: 15),

                          // DERECHA: RANURA Y BOTÓN
                          Expanded(
                            flex: 2,
                            child: Column(
                              children: [
                                // RANURA DE MONEDAS
                                Container(
                                  height: 8,
                                  width: 60,
                                  margin: const EdgeInsets.only(bottom: 20),
                                  decoration: BoxDecoration(
                                    color: Colors.black,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),

                                // BOTÓN PARA JUGAR
                                SizedBox(
                                  width: double.infinity,
                                  height: 80,
                                  child: ElevatedButton(
                                    onPressed: () => print("Lógica de gastar ticket"),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.black,
                                      foregroundColor: const Color(0xFFFFD700),
                                      shape: const BeveledRectangleBorder(),
                                      side: const BorderSide(color: Color(0xFFFFD700), width: 2),
                                      elevation: 8,
                                    ),
                                    child: Text("JUGAR", style: GoogleFonts.pressStart2p(fontSize: 12)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
