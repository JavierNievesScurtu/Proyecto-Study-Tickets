import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:study_tickets/providers/ShopProvider.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:audioplayers/audioplayers.dart';

import 'album_screen.dart';

class ArcadeScreen extends StatefulWidget {
  const ArcadeScreen({super.key});

  @override
  State<ArcadeScreen> createState() => _ArcadeScreenState();
}

class _ArcadeScreenState extends State<ArcadeScreen> {
  // Para bloquear el botón mientras "gira" la máquina
  bool _isRolling = false;
  final player = AudioPlayer();

  // Metodo encargado de mostrar el cromo obtenido en un dialogo
  void _showStickerDialog(Map<String, dynamic> stickerData) {
    player.play(AssetSource('audios/new_sticker.mp3'));
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A1A1A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: const BorderSide(color: Color(0xFFFFD700), width: 3),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("¡NUEVO CROMO!", style: GoogleFonts.pressStart2p(color: const Color(0xFFFFD700), fontSize: 16)),
              const SizedBox(height: 20),
              // Imagen del personaje desde la URL de la base de datos
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    stickerData['imageUrl'],
                    height: 250,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const SizedBox(
                        height: 250,
                        child: Center(child: CircularProgressIndicator(color: Color(0xFFFFD700))),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.broken_image, size: 100, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                stickerData['name'].toString().toUpperCase(),
                style: GoogleFonts.vt323(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFD700),
                  foregroundColor: Colors.black,
                  shape: const BeveledRectangleBorder(),
                ),
                child: Text("¡A MI COLECCIÓN!", style: GoogleFonts.vt323(fontSize: 22, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  // Metodo encargado de realizar una tirada a la maquina arcade
  Future<void> tryToPlay(ShopProvider provider) async {
    if (_isRolling) return;

    setState(() => _isRolling = true);

    try {
      final result = await FirebaseFunctions.instance.httpsCallable('rollSticker').call();
      _showStickerDialog(Map<String, dynamic>.from(result.data));
      await provider.refreshUser();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("¡No tienes suficientes tickets!")));
    } finally {
      setState(() => _isRolling = false);
    }
  }

  final TextStyle _retroStyle = GoogleFonts.vt323(fontSize: 26, color: Colors.white, fontWeight: FontWeight.bold);

  @override
  Widget build(BuildContext context) {
    final user = context.watch<ShopProvider>().currentUser;

    if (user == null) {
      return Center(child: CircularProgressIndicator(color: Color(0xFFFFD700)));
    }

    final shopProvider = Provider.of<ShopProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: Colors.grey[900],
      body: SafeArea(
        child: Column(
          children: [
            // título de la máquina
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                border: const Border(bottom: BorderSide(color: Colors.black, width: 5)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("MÁQUINA ARCADE", style: GoogleFonts.pressStart2p(fontSize: 18, color: Colors.black)),

                  Container(margin: EdgeInsets.symmetric(horizontal: 20), width: 4, height: 50, color: Colors.black),

                  GestureDetector(
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => AlbumScreen()));
                    },
                    child: Column(
                      children: [
                        const Text("📖", style: TextStyle(fontSize: 28)),
                        Text(
                          "ÁLBUM",
                          style: GoogleFonts.vt323(fontSize: 28, color: Colors.black, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Máquina arcade
            Expanded(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(10, 0, 10, 0),
                decoration: BoxDecoration(
                  color: Colors.red[700],
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  border: const Border(
                    left: BorderSide(color: Colors.black, width: 4),
                    right: BorderSide(color: Colors.black, width: 4),
                    top: BorderSide(color: Colors.black, width: 4),
                  ),
                ),

                child: Column(
                  children: [
                    // --- PANTALLA DE JUEGO ---
                    Expanded(
                      flex: 3,
                      child: Container(
                        width: double.infinity,
                        margin: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey[800]!, width: 3),
                        ),
                        child: Center(
                          child: _isRolling
                              ? CircularProgressIndicator(color: Color(0xFFFFD700))
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.help_outline, size: 80, color: Colors.white),
                                    SizedBox(height: 15),
                                    Text("¡GASTA TU TICKET DORADO!", style: _retroStyle.copyWith(fontSize: 32)),
                                    Text(
                                      "PREMIOS INCREÍBLES ESPERAN...",
                                      style: _retroStyle.copyWith(fontSize: 24, color: Color(0xFFFFD700)),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),

                    // --- PANEL DE CONTROL (BOTONES Y TICKETS) ---
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 25),
                      decoration: BoxDecoration(
                        color: Colors.red[800],
                        border: Border(top: BorderSide(color: Colors.black, width: 4)),
                      ),
                      child: Row(
                        children: [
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
                                      padding: EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.red[100],
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: Colors.black, width: 2),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                "TICKETS",
                                                style: _retroStyle.copyWith(fontSize: 26, color: Colors.red[900]),
                                              ),
                                              Text(
                                                totalTickets.toString().padLeft(5, '0'),
                                                style: _retroStyle.copyWith(fontSize: 32, color: Colors.black),
                                              ),
                                            ],
                                          ),
                                          Text("🎟️", style: TextStyle(fontSize: 30)),
                                        ],
                                      ),
                                    ),

                                    SizedBox(height: 12),

                                    // CONTADOR DE TICKETS DORADOS
                                    Container(
                                      padding: EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Color(0xFFFFF9C4),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: Color(0xFFFFD700), width: 3),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                "DORADOS",
                                                style: _retroStyle.copyWith(fontSize: 26, color: Colors.brown[900]),
                                              ),
                                              Text(
                                                totalGoldenTickets.toString().padLeft(5, '0'),
                                                style: _retroStyle.copyWith(fontSize: 32, color: Colors.black),
                                              ),
                                            ],
                                          ),
                                          Text("🎫✨", style: TextStyle(fontSize: 30)),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),

                          SizedBox(width: 15),

                          // DERECHA: RANURA Y BOTÓN
                          Expanded(
                            flex: 2,
                            child: Column(
                              children: [
                                Container(
                                  height: 10,
                                  width: 60,
                                  margin: EdgeInsets.only(bottom: 20),
                                  decoration: BoxDecoration(
                                    color: Colors.black,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),

                                SizedBox(
                                  width: double.infinity,
                                  height: 90,
                                  child: ElevatedButton(
                                    onPressed: _isRolling ? null : () => tryToPlay(shopProvider),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.black,
                                      foregroundColor: const Color(0xFFFFD700),
                                      shape: const BeveledRectangleBorder(),
                                      side: const BorderSide(color: Color(0xFFFFD700), width: 3),
                                      elevation: 8,
                                    ),
                                    child: Text(
                                      _isRolling ? "..." : "JUGAR",
                                      style: GoogleFonts.pressStart2p(fontSize: 16),
                                    ),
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
