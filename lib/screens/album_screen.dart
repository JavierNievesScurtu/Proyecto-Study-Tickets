import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:study_tickets/providers/ShopProvider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AlbumScreen extends StatefulWidget {
  const AlbumScreen({super.key});

  @override
  State<AlbumScreen> createState() => _AlbumScreenState();
}

class _AlbumScreenState extends State<AlbumScreen> {
  final PageController _pageController = PageController();

  void _showStickerDetails(Map<String, dynamic> data) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: const BorderSide(color: Color(0xFFFFD700), width: 3), // Borde amarillo claro
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              data['name'].toString().toUpperCase(),
              style: GoogleFonts.pressStart2p(color: const Color(0xFFFFD700), fontSize: 14),
            ),
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(data['image_url'], height: 250, fit: BoxFit.cover),
            ),
            const SizedBox(height: 15),
            Text(
              data['history'] ?? "Sin descripción.",
              style: GoogleFonts.vt323(color: Colors.white, fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red[700], shape: const BeveledRectangleBorder()),
              child: Text("CERRAR", style: GoogleFonts.vt323(color: Colors.white, fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<ShopProvider>().currentUser;
    final List<int> ownedIds = List<int>.from(user?.stickersCollection ?? []);

    return Scaffold(
      backgroundColor: Colors.red[900],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text("ÁLBUM", style: GoogleFonts.pressStart2p(fontSize: 24, color: Colors.black)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.red),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: Container(color: Colors.black, height: 4),
        ),
      ),

      // flujo con los docuemntos d ela coleccion stickers
      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection('stickers').orderBy('id').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator(color: Colors.red));

          // guardamos todos los documentos (todos los cromos)
          final stickers = snapshot.data!.docs;

          // PageView para deslizar entre páginas de 4 cromos
          return PageView.builder(
            controller: _pageController,
            itemCount: (24 / 4).ceil(), // 6 páginas para 24 cromos
            itemBuilder: (context, pageIndex) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 40),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.black, width: 4),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), offset: const Offset(8, 8))],
                ),
                child: Column(
                  children: [
                    Text("PÁGINA ${pageIndex + 1}", style: GoogleFonts.pressStart2p(color: Colors.black, fontSize: 14)),

                    SizedBox(height: 30),

                    Expanded(
                      child: GridView.builder(
                        physics: NeverScrollableScrollPhysics(), // El scroll lo hace el PageView
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2, // 2 cromos por fila
                          crossAxisSpacing: 20,
                          mainAxisSpacing: 40,
                          childAspectRatio: 0.75,
                        ),
                        itemCount: 4,

                        // con cada cromo...
                        itemBuilder: (context, index) {
                          // para mostra el numero del gridview (ej: cromo #12)
                          final int stickerId = (pageIndex * 4) + index + 1;

                          // guardamos si esta desbloqueado o no
                          final bool isUnlocked = ownedIds.contains(stickerId);

                          // sacamos los datos del cromo
                          Map<String, dynamic>? fieldsOfSticker;

                          try {
                            fieldsOfSticker = stickers.firstWhere((doc) => doc['id'] == stickerId).data();
                          } catch (_) {
                            fieldsOfSticker = null;
                          }

                          // una vez teneoms los datos del cormo lommostramos
                          return GestureDetector(
                            // si está desbloqueado se mostrarán sus detalles
                            onTap: isUnlocked && fieldsOfSticker != null
                                ? () => _showStickerDetails(fieldsOfSticker!)
                                : null,

                            child: Container(
                              decoration: BoxDecoration(
                                color: isUnlocked ? Colors.grey[200] : Colors.grey[300],
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(color: isUnlocked ? Colors.red[700]! : Colors.grey[400]!, width: 3),
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // si tiene el cromo lo mostramos
                                  if (isUnlocked && fieldsOfSticker != null)
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(2),
                                      child: Image.network(
                                        fieldsOfSticker['image_url'],
                                        fit: BoxFit.cover,
                                        height: double.infinity,
                                        width: double.infinity,
                                      ),
                                    )
                                  else
                                    // sino, mostramos un hueco gris con el símbolo "?"
                                    Center(
                                      child: Text(
                                        "?",
                                        style: GoogleFonts.pressStart2p(color: Colors.black12, fontSize: 40),
                                      ),
                                    ),

                                  // Número de cromo siempre visible
                                  Positioned(
                                    bottom: 5,
                                    right: 5,
                                    child: Text(
                                      "#$stickerId",
                                      style: GoogleFonts.vt323(color: Colors.black38, fontSize: 16),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
