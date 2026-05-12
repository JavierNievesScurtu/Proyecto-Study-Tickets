import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:study_tickets/firebase_options.dart';
import 'package:study_tickets/providers/FocusProvider.dart';
import 'package:study_tickets/providers/ShopProvider.dart';
import 'package:study_tickets/screens/login_screen.dart';
import 'package:study_tickets/screens/navigation_screen.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart'; // para las notificaciones en 2º plano

// valor para controlar las notificaciones
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // CONFIGURAR NOTIFICACIONES ------------------------------------
  // Configuración de las notificaciones para android
  const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings(
    '@mipmap/ic_launcher', // coge el logo de la app
  );

  // Configuración de notificaciones para iOS
  const DarwinInitializationSettings initializationSettingsDarwin = DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );

  // Detecta si está en iphone o android y crea el objeto que configura las notificaciones del sistema (definido arriba)
  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsDarwin,
  );

  // Inizializa el objeto que permite mandar notifiaciones una vez ya sabe su sistema operativo
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  // Pide permiso al usuario para mostrar notificaciones (obligatorio en Android 13+)
  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.requestNotificationsPermission();
  // ---------------------------------------------------------------------------

  // Forzamos la espera
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // envolvermos en runApp para que el Provider funcione
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ShopProvider()..getUser()),
        // ¡ESTO ES LO QUE TE FALTA!
        ChangeNotifierProvider(create: (_) => FocusProvider()),
      ],
      child: StudyTickets(),
    ),
  );
}

class StudyTickets extends StatelessWidget {
  const StudyTickets({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Study Tickets',
      // Nombre actualizado en el título
      theme: ThemeData(
        useMaterial3: true,
        // Aplicamos la fuente pixelada a toda la app
        textTheme: GoogleFonts.vt323TextTheme(Theme.of(context).textTheme).copyWith(
          // Ajustamos el estilo base para que los textos normales se lean bien
          bodyMedium: GoogleFonts.vt323(fontSize: 22, color: Colors.black),
        ),
      ),
      debugShowCheckedModeBanner: false,

      // en función de si el usuario está logeado o no, mostramos la app o pantalla de Login
      home: StreamBuilder<User?>(
        // .authStateChanges() detecta al usuario que inició sesión en este dispositivo
        stream: FirebaseAuth.instance.authStateChanges(),
        // si el flujo tiene datos es que el usuario se ha registrado, por lo que podemos mostrarle la app
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return NavigationScreen();
          }
          // sino, mostramos la pantalla de login
          return LoginScreen();
        },
      ),
    );
  }
}
