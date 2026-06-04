import 'package:ddtransfer_test/Models/user_pro.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'vectors.dart';
import 'Page41.dart';
import 'package:flutter/material.dart';

import 'auth_cubit.dart';
// import './Page41.dart';

class Page3 extends StatefulWidget {
  const Page3({super.key});

  @override
  State<Page3> createState() => Page3State();
}

class Page3State extends State<Page3> {

  final _formKey = GlobalKey<FormState>();

  TextEditingController emailController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController passwordController = TextEditingController();


  @override
  Widget build(BuildContext context) {

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is LoginSucess) {
          context.read<AuthCubit>().navigateToHomePage(context);
        }

        if (state is LogingError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            return Scaffold(
              backgroundColor: const Color(0xffffffff),
              body: SafeArea(
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Logo/Image en haut
                      Container(
                        margin: const EdgeInsets.only(top: 60.0, bottom: 40.0),
                        child: Container(
                          width: 193.0,
                          height: 193.0,
                          decoration: BoxDecoration(
                            image: const DecorationImage(
                              image: AssetImage(''), // Ajoutez votre image ici
                              fit: BoxFit.fill,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x8f000000),
                                offset: Offset(0, 3),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Champ Sénégal
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 40.0),
                        child: TextFormField(
                          controller: phoneController,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez saisir votre numéro';
                            }
                            return null;
                          },
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            hintText: 'numero de telephone',
                            hintStyle: const TextStyle(
                              fontFamily: 'Segoe UI',
                              fontSize: 25,
                              color: Color(0xff6d6868),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(19.0),
                              borderSide: const BorderSide(color: Color(0xff707070), width: 1.0),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(19.0),
                              borderSide: const BorderSide(color: Color(0xffda0202), width: 1.5),
                            ),
                          ),
                          style: const TextStyle(
                            fontFamily: 'Segoe UI',
                            fontSize: 25,
                            color: Color(0xff6d6868),
                          ),
                          textAlignVertical: TextAlignVertical.center,
                        ),
                      ),


                      // Espace entre les champs
                      const SizedBox(height: 30.0),

                      // Champ téléphone
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 40.0),
                        child: TextFormField(
                          controller: passwordController,
                          obscureText: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez saisir votre mot de passe';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            hintText: 'mot de passe',
                            hintStyle: const TextStyle(
                              fontFamily: 'Segoe UI',
                              fontSize: 25,
                              color: Color(0xff6d6868),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(19.0),
                              borderSide: const BorderSide(color: Color(0xff707070), width: 1.0),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(19.0),
                              borderSide: const BorderSide(color: Color(0xffda0202), width: 1.5),
                            ),
                          ),
                          style: const TextStyle(
                            fontFamily: 'Segoe UI',
                            fontSize: 25,
                            color: Color(0xff6d6868),
                          ),
                          textAlignVertical: TextAlignVertical.center,
                        ),
                      ),


                      // Espace avant le bouton
                      Expanded(child: Container()),

                      // Bouton Valider

                      // Container(
                      //   margin: const EdgeInsets.only(bottom: 95.0, left: 40.0, right: 40.0),
                      //   child: SizedBox(
                      //     width: double.infinity,
                      //     height: 58.0,
                      //     child: ElevatedButton(
                      //       onPressed: _formKey.currentState?.validate() ?? false
                      //           ? () {
                      //         _login();
                      //       }
                      //           : null,
                      //       style: ButtonStyle(
                      //         shape: MaterialStateProperty.all(
                      //           RoundedRectangleBorder(
                      //             borderRadius: BorderRadius.circular(19.0),
                      //             side: const BorderSide(width: 1.0, color: Color(0xff707070)),
                      //           ),
                      //         ),
                      //         elevation: MaterialStateProperty.all(6.0),
                      //         shadowColor: MaterialStateProperty.all(const Color(0x73000000)),
                      //         backgroundColor: MaterialStateProperty.resolveWith<Color?>(
                      //               (Set<MaterialState> states) {
                      //             if (states.contains(MaterialState.disabled)) {
                      //               return Colors.grey.shade300;
                      //             }
                      //             return null; // Utilise le gradient via `Ink` si besoin
                      //           },
                      //         ),
                      //       ),
                      //       child: Ink(
                      //         decoration: BoxDecoration(
                      //           gradient: const LinearGradient(
                      //             begin: Alignment(0.0, -1.0),
                      //             end: Alignment(0.0, 1.0),
                      //             colors: [Color(0xffda0202), Color(0xff7b0505)],
                      //           ),
                      //           borderRadius: BorderRadius.circular(19.0),
                      //         ),
                      //         child: Container(
                      //           alignment: Alignment.center,
                      //           child: state is AuthLoading
                      //               ? const CircularProgressIndicator(color: Colors.white)
                      //               : const Text(
                      //             'Valider',
                      //             style: TextStyle(
                      //               fontFamily: 'Segoe UI',
                      //               fontSize: 29,
                      //               color: Colors.white,
                      //               fontWeight: FontWeight.w900,
                      //             ),
                      //           ),
                      //         ),
                      //       ),
                      //     ),
                      //   ),
                      // )


                      FilledButton(
                          onPressed: () =>
                          // _formKey.currentState?.validate() ?? false
                          //     ? () {
                          //   _login();
                          // }
                          //     : null,

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              // builder: (_) => RegisterPage()
                              builder: (_) => BlocProvider<AuthCubit>(
                                create: (_) => AuthCubit(),
                                child: const Page4(),
                              ),
                            ),
                          ),
                          style: const ButtonStyle().copyWith(
                            backgroundColor: MaterialStateProperty.all(
                              _formKey.currentState?.validate() ?? false
                                  ? null
                                  : Colors.grey.shade300,
                            ),
                          ),
                          child: state is AuthLoading
                              ? const CircularProgressIndicator(
                              color: Colors.blue)
                              : Text(
                            'Connexion',
                            style: TextStyle(
                              color:
                              _formKey.currentState?.validate() ??
                                  false
                                  ? Colors.blue
                                  : Colors.black,
                            ),
                          )),


                    ],
                  ),
                ),
              ),
            );
          }
      ),
    );
  }

  _login() {
    LoginRequest loginRequest = LoginRequest(
        phone: phoneController.text, password: passwordController.text);
    var cubit = context.read<AuthCubit>();
    cubit.login(loginRequest);
  }

}
