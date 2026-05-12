import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:study_tickets/providers/ShopProvider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _emailController;
  late TextEditingController _passwordController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Obtenemos el provider para usarlo en los botones
    final shopProvider = Provider.of<ShopProvider>(context, listen: false);

    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset("assets/images/logo.png", height: 180),
                const SizedBox(height: 25),
                Text(
                  "Study Tickets",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 42,
                    color: Colors.redAccent[700],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "Antes de empezar, introduzca sus datos:",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, color: Colors.grey[800]),
                ),
                const SizedBox(height: 35),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _emailController,
                        style: const TextStyle(color: Colors.black, fontSize: 18),
                        decoration: InputDecoration(
                          label: const Text("Email de contacto"),
                          prefixIcon: const Icon(Icons.email_outlined, color: Colors.redAccent, size: 24),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                          labelStyle: TextStyle(color: Colors.grey[600], fontSize: 18),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.redAccent, width: 2),
                          ),
                          errorStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          errorMaxLines: 2,
                        ),
                        validator: (value) {
                          if (value == null || !EmailValidator.validate(value)) {
                            return "Por favor, agrege un correo válido";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 25),
                      TextFormField(
                        controller: _passwordController,
                        style: const TextStyle(color: Colors.black, fontSize: 18),
                        obscureText: true,
                        decoration: InputDecoration(
                          label: const Text("Contraseña"),
                          prefixIcon: const Icon(Icons.lock_outline, color: Colors.redAccent, size: 24),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                          labelStyle: TextStyle(color: Colors.grey[600], fontSize: 18),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.redAccent, width: 2),
                          ),
                          errorStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          errorMaxLines: 2,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Por favor, agrege una contraseña";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 35),
                      SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (_formKey.currentState!.validate()) {
                              try {
                                // simplemente iniciamos sesion mediante el email y contraseña
                                // importante el await para evitar problemas si la conexión es lenta
                                await FirebaseAuth.instance.signInWithEmailAndPassword(
                                  email: _emailController.text.trim(),
                                  password: _passwordController.text.trim(),
                                );

                                // cargamos los datos para que el resto de la app funcione
                                await shopProvider.getUser();

                              } on FirebaseAuthException catch (e) {
                                String mensajeError = "No se ha podido iniciar sesión";

                                if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
                                  mensajeError = "El usuario no existe o los datos son incorrectos";
                                } else if (e.code == 'wrong-password') {
                                  mensajeError = "La contraseña no es correcta";
                                } else if (e.code == 'network-request-failed') {
                                  mensajeError = "No hay conexión a internet";
                                }

                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(mensajeError, style: const TextStyle(color: Colors.white, fontSize: 18)),
                                    backgroundColor: Colors.redAccent[700],
                                  ),
                                );
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent[700],
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text("Iniciar sesión", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 30),
                      Column(
                        children: [
                          Text("¿Eres nuevo? ¡Resgístrate!", style: TextStyle(color: Colors.grey[700], fontSize: 26)),
                          const SizedBox(height: 15),
                          SizedBox(
                            width: double.infinity,
                            height: 60,
                            child: OutlinedButton(
                              onPressed: () async {
                                if (_formKey.currentState!.validate()) {
                                  try {
                                    // Creamos el usuario y guardamos sus credenciales (clave)
                                    UserCredential userCredential = await FirebaseAuth.instance
                                        .createUserWithEmailAndPassword(
                                        email: _emailController.text.trim(),
                                        password: _passwordController.text.trim());

                                    // Guardamos al usuario en la base de datos
                                    // accedemos a la coleccion users y guardamos al usuario [.doc(...)]
                                    // para guardar al usuario creamos el documento sus credenciales únicas
                                    // además especificamos los campos que va a tener este documento/usuario
                                    // (en nuestro caso --> email y fecha de registro)
                                    // importante el await para evitar problemas si la conexión es lenta
                                    await FirebaseFirestore.instance
                                        .collection("users")
                                        .doc(userCredential.user!.uid)
                                        .set({
                                      "email": _emailController.text.trim(),
                                      "registration_date": DateTime.now(),
                                      "totalTickets": 0,
                                      "goldenTickets": 0,
                                      "minutes_to_win_ticket": 25,
                                      "stickersCollection": [],
                                    });

                                    // una vez ha salido bien, indicamos que el usuario está registrado
                                    // haciendo que vayamos a la aplicación automaticamente
                                    await shopProvider.getUser();

                                  } on FirebaseAuthException catch (e) {
                                    String mensajeError = "No se ha podido registrar el usuario";

                                    if (e.code == 'email-already-in-use') {
                                      mensajeError = "Este correo ya está registrado";
                                    } else if (e.code == 'weak-password') {
                                      mensajeError = "La contraseña es muy débil";
                                    } else if (e.code == 'network-request-failed') {
                                      mensajeError = "No hay conexión a internet";
                                    }

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(mensajeError, style: const TextStyle(color: Colors.white, fontSize: 18)),
                                        backgroundColor: Colors.redAccent[700],
                                      ),
                                    );
                                  }
                                }
                              },
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: Colors.redAccent[700]!, width: 2.5),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: Text("Registrar", style: TextStyle(color: Colors.redAccent[700], fontWeight: FontWeight.bold, fontSize: 22)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}