import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:study_tickets/providers/ShopProvider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../main.dart';

class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  // METODO PARA MOSTRAR EN SEGUNDO PLANO COMO VA EL CRONOMETRO
  Future<void> _showTimerNotification(int remainingSeconds, {bool inPause = false}) async {
    // Definimos cómo se verá la notificación en Android
    AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'cronometro_id', // ID del canal
      'Temporizador', // Nombre del canal
      importance: Importance.low,
      priority: Priority.low,
      ongoing: !inPause,
      // segun esté en pausa o no se puede eliminar la notificación
      // para que no pueda borrar la notificación
      onlyAlertOnce: true,
      // avisa solo la primera vez que aparece
      showWhen: false,
      // no mostrar la hora de envio
      icon: '@mipmap/ic_launcher',
    );

    // Definimos cómo se verá la notificación en IOS
    // DarwinNotificationDetails --> nombre del paquete de reglas de Ios
    DarwinNotificationDetails iosDetails = const DarwinNotificationDetails(
      presentAlert: true, // Muestra el mensaje
      presentSound: false, // No suena cada segundo para no molestar
      badgeNumber: null, // no mostramos ningun numero sobre el icono de la app
    );

    // Unimos ambas configuraciones (Android e Ios) en el objeto general
    NotificationDetails notifationDetails = NotificationDetails(android: androidDetails, iOS: iosDetails);

    // Lanzamos la notificiación según el sistema operativo detectado
    await flutterLocalNotificationsPlugin.show(
      10, // ponemos que el ID sea siempre 10 para que se actualice la notificación y no se envie otra nueva
      inPause ? 'Sesión en pausa' : 'Sesión de enfoque activa', // Título dinámico
      'Tiempo restante: ${_formatSeconds(remainingSeconds)}',
      notifationDetails,
    );
  }

  // ESTADO DEL CRONÓMETRO
  int _totalSeconds = 0;
  int _maxTime = 0; // total segundos
  bool addTimeActive = true;
  bool _isRunning = false;
  Timer? _timer; // Objeto que cuenta el tiempo
  bool bigTimer = true;

  // variable para saber cuánto tiempo se pretendía enfocar originalmente
  int _originalSeconds = 0;

  //  Frases para motivar al usuario (se muestran cuando el tiempo es 0)
  final List<String> _prasesList = [
    "> Iniciando enfoque...",
    "> ¡No te distraigas!",
    "> Los tickets te esperan...",
    "> ¿Listo para enfocarte?.",
  ];
  String _currentPhrase = "> Selecciona tu tiempo de enfoque";

  // METODOS PARA EL CRONÓMETRO
  // Metodo para iniciar el temporizador
  void _startTimer() {
    // si no está activo o quedan segundos...
    if (!_isRunning && _totalSeconds > 0) {
      setState(() {
        _isRunning = true;
        // Guardamos el tiempo original para el cálculo de tickets al final
        _originalSeconds = _totalSeconds;
        // Cuando está corriendo, mostramos frase fija
        _currentPhrase = "> Ganando tickets...";
      });

      // cada 1 segundo se actualiza el cronometro
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        // si aún quedan segundos, restamos 1
        if (_totalSeconds > 0) {
          setState(() {
            _totalSeconds--;
          });

          // cada vez que el cronometro baje un segundo, enviamos un mensaje al móvil para actualizar la notificación en 2º plano.
          // Al usar el ID 10, no se crean notificaciones nuevas, solo se cambia el texto de la que ya existe.
          _showTimerNotification(_totalSeconds);

          // si el temporizador ha llegado a 0, detenemos el temporizador
        } else {
          _handleFocusCompleted(); // Llamamos a la lógica de ganar tickets
        }
      });
    }
  }

  // Metodo para cuando se completa el tiempo establecido con éxito
  void _handleFocusCompleted() async {
    _stopTimer();

    // eliminamos la notificación al terminar el enfoque
    flutterLocalNotificationsPlugin.cancel(10);

    // emitimos una vibración larga de éxito al terminar
    HapticFeedback.vibrate();

    // LÓGICA DE TICKETS
    final shopProvider = Provider.of<ShopProvider>(context, listen: false);
    final user = shopProvider.currentUser;

    if (user != null && _originalSeconds > 0) {
      // Calculamos tickets normales según el tiempo real enfocado
      int focusedMinutes = _originalSeconds ~/ 60;
      int requiredMinutes = user.minutesToWinTickets;
      int wonTickets = focusedMinutes ~/ requiredMinutes;

      // al terminar tiene la probabilidad del 1% de conseguir ticket dorado
      bool wonGolden = false;

      // Generamos un número entre 0 y 99. El "0" será nuestro ganador.
      if (_totalSeconds == 0) {
        // TODO: Eliminar la linea de abajo para siempre tener ticket dorado
        if (Random().nextInt(100) == 0) {
          wonGolden = true;
          await shopProvider.addGoldenTicket(); // Guardamos en Firebase y Provider
        }
      }

      if (wonTickets > 0 || wonGolden) {
        await shopProvider.addTickets(wonTickets);
        // Lanzamos el diálogo de éxito
        _showSuccessDialog(wonTickets, wonGolden);
      }

      // Al terminar (tiempo 0), ponemos frase aleatoria de la lista
      setState(() {
        _currentPhrase = wonTickets > 0 || wonGolden
            ? "> ¡Éxito! Has ganado $wonTickets tickets"
            : "> Tiempo completado. ¡Sigue así!";
        _originalSeconds = 0;
      });
    }
  }

  // Diálogo al haber completado el enfoque
  void _showSuccessDialog(int tickets, bool wonGolden) {
    // al terminar mostramos audio de victorio o si has ganado el billete de oro
    player.play(AssetSource(wonGolden ? 'audios/golden_ticket_win.mp3' : 'audios/success.mp3'));

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: wonGolden ? Color(0xFFFFF9C4) : Colors.yellow[100],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Colors.black, width: 4),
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

              // mostramos los tickets normales
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "$tickets",
                    style: TextStyle(fontSize: 60, fontWeight: FontWeight.bold, color: Colors.red),
                  ),
                  SizedBox(width: 10),
                  Text("🎟️", style: TextStyle(fontSize: 40)),
                ],
              ),

              // si ha ganado el ticket dorado lo mostramos adicionalmente
              if (wonGolden) ...[
                const Divider(color: Colors.red, thickness: 2),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("1x ", style: GoogleFonts.vt323(fontSize: 25, fontWeight: FontWeight.bold)),
                    const Text("🎫✨", style: TextStyle(fontSize: 35)),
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
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text("¡GENIAL!", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  // metodo para detener el temporizador
  _stopTimer() {
    _timer?.cancel();

    // la notificación cambie a "Sesión en pausa" y se pueda borrar deslizando,
    // añadimos la llamada con el parámetro en true
    _showTimerNotification(_totalSeconds, inPause: true);

    setState(() {
      _isRunning = false;
      // Si paramos manualmente y no ha llegado a 0, ponemos pausa
      if (_totalSeconds > 0) {
        _currentPhrase = "> Descansando...";
      }
    });
  }

  // metodo para reiniciar el estado del contador
  void _resetTimer() {
    _stopTimer();

    // eliminamos la notificación al terminar el enfoque
    flutterLocalNotificationsPlugin.cancel(10);

    setState(() {
      _totalSeconds = 0;
      _maxTime = 0; // También reiniciamos el círculo
      _originalSeconds = 0;
      addTimeActive = true;
      // Al resetear (tiempo 0), volvemos a mostrar una frase motivadora
      _currentPhrase = _prasesList[Random().nextInt(_prasesList.length)];
    });
  }

  // METODO PARA CAMBIAR EL COLOR SEGÚN LA DIFERENCIA ENTRE LOS MINUTOS DE FOCUS ELEGIDOS Y EL MÁXIMO
  Color _getColorByCurrentMinutes() {
    double currentMinutesDifferenceOfTotal = (_totalSeconds / 60) / 180;
    return Color.lerp(Colors.red[400], Colors.red[900], currentMinutesDifferenceOfTotal)!;
  }

  // para reproducir los sonidos
  final player = AudioPlayer();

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

  @override
  Widget build(BuildContext context) {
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
                    "Enfocarte para ganar tickets",
                    style: GoogleFonts.vt323(fontSize: 44, color: Colors.black, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
            const Divider(height: 1, color: Colors.black),

            // Texto motivador debajo de la cabecera para ir motivando al usuario
            Padding(
              padding: const EdgeInsets.only(top: 15),
              child: Text(_currentPhrase, style: GoogleFonts.vt323(fontSize: 20, color: Colors.black54)),
            ),

            const SizedBox(height: 15),

            // Cronómetro circular
            Center(
              // stack para poner cosas encima del color del cronometro
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // El círculo que se va coloreando segun el tiempo avanza
                  SizedBox(
                    width: 260,
                    height: 260,
                    child: CircularProgressIndicator(
                      // Calculamos el progreso (si es 0, no pinta nada)
                      value: _maxTime > 0 ? _totalSeconds / _maxTime : 0,
                      strokeWidth: 26,
                      backgroundColor: Colors.black,
                      // el color se escoje según los la diferencia entre los minutos actuales
                      // y los minutos máximos (180)
                      valueColor: AlwaysStoppedAnimation(_getColorByCurrentMinutes()),
                    ),
                  ),

                  // Texto de la hora
                  // AnimatedScale hace que el reloj pulse suavemente si está corriendo
                  AnimatedScale(
                    scale: _isRunning ? 1.03 : 1.0,
                    duration: const Duration(seconds: 1),
                    curve: Curves.easeInOut,
                    child: Container(
                      width: 280,
                      height: 260,
                      padding: const EdgeInsets.all(20),
                      // Padding para que el texto no toque bordes
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: Center(
                        // FittedBox --> ajusta el tamaño del texto automáticamente para que no se salga
                        child: FittedBox(
                          fit: BoxFit.contain,
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 300),
                            style: GoogleFonts.vt323(
                              fontSize: bigTimer ? 120 : 85,
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                            child: Text(_formatSeconds(_totalSeconds)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 50),

            // botones
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // BOTÓN INICIAR / PAUSAR
                SizedBox(
                  width: 196,
                  child: _isRunning
                      // si está activo --> botón para pausar
                      ? GestureDetector(
                          onTap: () {
                            soundStop();
                            _stopTimer();
                          },
                          child: SizedBox(height: 82, child: Image.asset("assets/images/stop.png")),
                        )
                      // si no está activo --> botón para iniciar
                      : GestureDetector(
                          onTap: () {
                            soundStart();
                            _startTimer();
                          },
                          child: SizedBox(height: 82, child: Image.asset("assets/images/start.png")),
                        ),
                ),

                const SizedBox(width: 20),

                // BOTÓN REINICIAR
                GestureDetector(
                  onTap: () {
                    soundReset();
                    _resetTimer();
                  },
                  child: SizedBox(height: 81, child: Image.asset("assets/images/reset.png")),
                ),
              ],
            ),

            const SizedBox(height: 70),

            // Para elegir el tiempo
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                children: [
                  Text(
                    "${(_totalSeconds / 60).round()} MINUTOS",
                    style: GoogleFonts.vt323(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: _getColorByCurrentMinutes(),
                    ),
                  ),
                  // para darle estilo al slider
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 12,
                      // grosor de la barra de tiempo
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 18, elevation: 10),
                      // tamaño bola
                      activeTrackColor: _getColorByCurrentMinutes(),
                      // color cuando se eligen minutos
                      inactiveTrackColor: Colors.black12,
                      // color de lo que falta para llegar al maximo (3 horas)
                      thumbColor: Colors.black,
                      // color de la bola

                      // cuando el slider está desactivado
                      disabledActiveTrackColor: _getColorByCurrentMinutes().withOpacity(0.3),
                      // Rojo suave
                      disabledThumbColor: Colors.black.withOpacity(0.3), // Negro suave
                    ),
                    // slider para elegir el tiempo
                    child: Slider(
                      // value --> los minutos actuales
                      value: (_totalSeconds / 60).toDouble(),
                      min: 0,
                      max: 180,
                      // máximo de concentración son 3 horas
                      divisions: 180,
                      // esto hace que el deslizamiento sea de 1 en 1 minuto
                      onChanged: _isRunning
                          ? null
                          : (double newMinutesOfFocus) {
                              // Vibración sutil tipo 'clic' al mover el slider
                              HapticFeedback.selectionClick();

                              setState(() {
                                // Solo permitimos cambiar si no está corriendo el tiempo
                                if (!_isRunning) {
                                  _totalSeconds = (newMinutesOfFocus * 60).toInt();
                                  _maxTime = _totalSeconds;

                                  // si se concentra más de una hora, cambiamos al cronometro en pequeño
                                  if (_totalSeconds >= 3600) {
                                    bigTimer = false;
                                    // si es menos de una hora lo ponemos en grande
                                  } else {
                                    bigTimer = true;
                                  }
                                }
                              });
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

// metodo encargado de formatear todos los segundo para mostrar la hora
String _formatSeconds(int totalSeconds) {
  int minutes = totalSeconds ~/ 60;
  int seconds = totalSeconds % 60;
  int hours = totalSeconds ~/ 3600;

  if (hours > 0) {
    minutes = (totalSeconds - 3600 * hours) ~/ 60;
    String minutesString = minutes.toString().padLeft(2, "0");
    String secondsString = seconds.toString().padLeft(2, "0");
    String hoursString = hours.toString().padLeft(2, "0");
    return "$hoursString:$minutesString:$secondsString";
  }
  return "${minutes.toString().padLeft(2, "0")}:${seconds.toString().padLeft(2, "0")}";
}
