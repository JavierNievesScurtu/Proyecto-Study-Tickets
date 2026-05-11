import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LoginScreen extends StatefulWidget {
  // funcion para indicar que el usuario está ya logeado (definida en clase main)
  // la recibimos justo abajo
  // VoidCallback loginUser;
  // LoginScreen({super.key, required this.loginUser});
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
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.yellow[100],
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset("assets/images/logo.png", height: 200),

                SizedBox(height: 10),

                Text(
                  "¡Bienvenido Study Tickets!",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 30,
                    color: Colors.blueAccent[600],
                  ),
                ),

                SizedBox(height: 10),

                Text(
                  "Antes de empezar, introduzca sus datos:",
                  style: TextStyle(fontSize: 16, color: Colors.black),
                ),

                SizedBox(height: 14),

                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // campo email
                      TextFormField(
                        controller: _emailController,

                        // texto al escribir
                        style: TextStyle(color: Colors.white, fontSize: 14),

                        decoration: InputDecoration(
                          label: Text("Email de contacto"),
                          // borde
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.white),
                          ),

                          // color de la casilla
                          filled: true,
                          fillColor: Colors.black,

                          // texto de guia (label)
                          labelStyle: TextStyle(
                            color: Colors.grey[300],
                            fontSize: 14,
                          ),

                          // linea de abajo al escribir
                          focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Colors.red),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || !EmailValidator.validate(value)) {
                            return "Por favor, es necesario que agrege un email válido";
                          }
                          return null;
                        },
                      ),

                      SizedBox(height: 30),

                      // campo contraseña
                      TextFormField(
                        controller: _passwordController,

                        // texto al escribir
                        style: TextStyle(color: Colors.white, fontSize: 14),

                        // no ver contraseña
                        obscureText: true,

                        decoration: InputDecoration(
                          label: Text("Contraseña"),
                          // borde
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.white),
                          ),

                          // color de la casilla
                          filled: true,
                          fillColor: Colors.black,

                          // texto de guia (label)
                          labelStyle: TextStyle(
                            color: Colors.grey[300],
                            fontSize: 14,
                          ),

                          // linea de abajo al escribir
                          focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Colors.red),
                          ),
                        ),
                        validator: (value) {
                          if (value == null) {
                            return "Por favor, es importante que agrege una contraseña";
                          }
                          return null;
                        },
                      ),

                      SizedBox(height: 20),

                      // Botón para iniciar sesión
                      ElevatedButton.icon(
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            try {
                              // simplemente iniciamos sesion mediante el email y contraseña
                              // importante el await para evitar problemas si la conexión es lenta
                              await FirebaseAuth.instance
                                  .signInWithEmailAndPassword(
                                email: _emailController.text.trim(),
                                password: _passwordController.text.trim(),
                              );

                              // una vez ha salido bien, indicamos que el usuario está registrado
                              // haciendo que vayamos a la aplicación automaticamente
                              // widget.loginUser();
                            } on FirebaseAuthException catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    "No se ha podido iniciar sesión",
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              );
                            }
                          }
                        },
                        label: Text("Iniciar sesión"),
                      ),

                      SizedBox(height: 30),

                      // Botón para registrar al usuario
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Text("¿Eres nuevo? ¡Resgístrate!"),

                          ElevatedButton.icon(
                            onPressed: () async {
                              if (_formKey.currentState!.validate()) {
                                try {
                                  // Creamos el usuario y guardamos sus credenciales (clave)
                                  UserCredential userCredential =
                                  await FirebaseAuth.instance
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
                                  });
                                  // una vez ha salido bien, indicamos que el usuario está registrado
                                  // haciendo que vayamos a la aplicación automaticamente
                                  // widget.loginUser();
                                } on FirebaseAuthException catch (e) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        "No se ha podido registrar el usuario",
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                            label: Text("Registrar"),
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
