import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:study_tickets/providers/ShopProvider.dart';
import 'package:study_tickets/providers/FocusProvider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../main.dart';

class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  final player = AudioPlayer();

  // METODO PARA MOSTRAR EN SEGUNDO PLANO COMO VA EL CRONOMETRO
  Future<void> _showTimerNotification(int remainingSeconds, {bool inPause = false}) async {
    AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'cronometro_id',
      'Temporizador',
      importance: Importance.low,
      priority: Priority.low,
      ongoing: !inPause,
      onlyAlertOnce: true,
      showWhen: false,
      icon: '@mipmap/ic_launcher',
    );

    DarwinNotificationDetails iosDetails = const DarwinNotificationDetails(
      presentAlert: true,
      presentSound: false,
      badgeNumber: null,
    );

    NotificationDetails notifationDetails = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await flutterLocalNotificationsPlugin.show(
      10,
      inPause ? 'Sesión en pausa' : 'Sesión de enfoque activa',
      'Tiempo restante: ${_formatSeconds(remainingSeconds)}',
      notifationDetails,
    );
  }

  final List<String> _prasesList = [
    "> Iniciando enfoque...",
    "> ¡No te distraigas!",
    "> Los tickets te esperan...",
    "> ¿Listo para enfocarte?.",
  ];

  void _showSuccessDialog(int tickets, bool wonGolden) {
    player.play(AssetSource(wonGolden ? 'audios/golden_ticket_win.mp3' : 'audios/success.mp3'));

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: wonGolden ? Color(0xFFFFF9C4) : Colors.yellow[100],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: Colors.black, width: 4),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(wonGolden ? "🌟" : "🎯", style: const TextStyle(fontSize: 50)),
              SizedBox(height: 10),
              Text(
                wonGolden ? "¡TICKET DORADO!" : "¡OBJETIVO CUMPLIDO!",
                style: GoogleFonts.vt323(fontSize: 30, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 20),
              Text("Has conseguido:", style: TextStyle(fontSize: 18)),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "$tickets",
                    style: const TextStyle(fontSize: 60, fontWeight: FontWeight.bold, color: Colors.red),
                  ),
                  SizedBox(width: 10),
                  Text("🎟️", style: TextStyle(fontSize: 40)),
                ],
              ),
              if (wonGolden) ...[
                Divider(color: Colors.red, thickness: 2),
                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("1x ", style: GoogleFonts.vt323(fontSize: 25, fontWeight: FontWeight.bold)),
                    Text("🎫✨", style: TextStyle(fontSize: 35)),
                  ],
                ),
                Text("¡TICKET DORADO!", style: GoogleFonts.vt323(fontSize: 22, color: Colors.orange[900])),
              ],
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text("¡GENIAL!", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  void soundStart() async {
    await player.setVolume(1);
    await player.play(AssetSource('audios/start.mp3'));
  }

  void soundStop() async {
    await player.setVolume(1);
    await player.play(AssetSource('audios/stop.mp3'));
  }

  void soundReset() async {
    await player.setVolume(1);
    await player.play(AssetSource('audios/reset.mp3'));
  }

  Color _getColorByCurrentMinutes(int seconds) {
    double currentMinutesDifferenceOfTotal = (seconds / 60) / 180;
    return Color.lerp(Colors.red[400], Colors.red[900], currentMinutesDifferenceOfTotal)!;
  }

  @override
  Widget build(BuildContext context) {
    final focusProvider = context.watch<FocusProvider>();
    final shopProvider = context.read<ShopProvider>();

    // Escuchamos si hay que mostrar el mensaje de exito
    if (focusProvider.showingSuccess) {
      // WidgetsBinding --> se asegura de que el dialogo salga después de pintar la pantalla
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showSuccessDialog(focusProvider.lastWonTickets, false);
        focusProvider.resetSuccess();
      });
    }

    String currentPhrase = focusProvider.isRunning
        ? "> Ganando tickets..."
        : (focusProvider.totalSeconds > 0 ? "> Descansando..." : "> Selecciona tu tiempo de enfoque");

    return SingleChildScrollView(
      child: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Center(
              child: Container(
                color: Colors.red,
                width: double.infinity,
                height: 70,
                child: Center(
                  child: Text(
                    "Enfócate para ganar tickets",
                    style: GoogleFonts.vt323(fontSize: 44, color: Colors.black, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
            Divider(height: 1, color: Colors.black),
            Padding(
              padding: EdgeInsets.only(top: 15),
              child: Text(currentPhrase, style: GoogleFonts.vt323(fontSize: 20, color: Colors.black54)),
            ),
            SizedBox(height: 15),
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 260,
                    height: 260,
                    child: CircularProgressIndicator(
                      value: focusProvider.maxTime > 0 ? focusProvider.totalSeconds / focusProvider.maxTime : 0,
                      strokeWidth: 26,
                      backgroundColor: Colors.black,
                      valueColor: AlwaysStoppedAnimation(_getColorByCurrentMinutes(focusProvider.totalSeconds)),
                    ),
                  ),
                  AnimatedScale(
                    scale: focusProvider.isRunning ? 1.03 : 1.0,
                    duration: const Duration(seconds: 1),
                    curve: Curves.easeInOut,
                    child: Container(
                      width: 280,
                      height: 260,
                      padding: const EdgeInsets.all(20),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: Center(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          width: focusProvider.totalSeconds < 3600 ? 200 : 240,
                          child: FittedBox(
                            fit: BoxFit.contain,
                            child: Text(
                              _formatSeconds(focusProvider.totalSeconds),
                              style: GoogleFonts.vt323(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 120,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 50),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 196,
                  child: focusProvider.isRunning
                      ? GestureDetector(
                    onTap: () {
                      soundStop();
                      focusProvider.stopTimer();
                      _showTimerNotification(focusProvider.totalSeconds, inPause: true);
                    },
                    child: SizedBox(height: 82, child: Image.asset("assets/images/stop.png")),
                  )
                      : GestureDetector(
                    onTap: () {
                      if (focusProvider.totalSeconds > 0) {
                        soundStart();
                        focusProvider.startTimer(shopProvider, (secs) => _showTimerNotification(secs));
                      }
                    },
                    child: SizedBox(height: 82, child: Image.asset("assets/images/start.png")),
                  ),
                ),
                SizedBox(width: 20),
                GestureDetector(
                  onTap: () {
                    soundReset();
                    focusProvider.resetTimer();
                    flutterLocalNotificationsPlugin.cancel(10);
                  },
                  child: SizedBox(height: 81, child: Image.asset("assets/images/reset.png")),
                ),
              ],
            ),
            SizedBox(height: 70),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                children: [
                  Text(
                    "${(focusProvider.totalSeconds / 60).round()} MINUTOS",
                    style: GoogleFonts.vt323(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: _getColorByCurrentMinutes(focusProvider.totalSeconds),
                    ),
                  ),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 12,
                      thumbShape: RoundSliderThumbShape(enabledThumbRadius: 18, elevation: 10),
                      activeTrackColor: _getColorByCurrentMinutes(focusProvider.totalSeconds),
                      inactiveTrackColor: Colors.black12,
                      thumbColor: Colors.black,
                      disabledActiveTrackColor: _getColorByCurrentMinutes(focusProvider.totalSeconds).withOpacity(0.3),
                      disabledThumbColor: Colors.black.withOpacity(0.3),
                    ),
                    child: Slider(
                      value: (focusProvider.totalSeconds / 60).toDouble().clamp(0, 180),
                      min: 0,
                      max: 180,
                      divisions: 180,
                      // si está corriendo el timepo no se puede tocar el slider
                      onChanged: focusProvider.isRunning
                          ? null
                          : (double newMinutesOfFocus) {
                        HapticFeedback.selectionClick();
                        focusProvider.setSeconds(newMinutesOfFocus.round() * 60);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatSeconds(int totalSeconds) {
  int hours = totalSeconds ~/ 3600;
  int minutes = (totalSeconds % 3600) ~/ 60;
  int seconds = totalSeconds % 60;

  if (hours > 0) {
    String h = hours.toString().padLeft(2, "0");
    String m = minutes.toString().padLeft(2, "0");
    String s = seconds.toString().padLeft(2, "0");
    return "$h:$m:$s";
  }
  return "${minutes.toString().padLeft(2, "0")}:${seconds.toString().padLeft(2, "0")}";
}