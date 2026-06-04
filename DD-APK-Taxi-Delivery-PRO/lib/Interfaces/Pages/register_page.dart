// import 'package:dd_taxi/models/user.dart';
// import 'package:dd_taxi/pages/Auth/cubit/auth_cubit.dart';
import 'package:ddtransfer_test/Constants/Theme.dart';
import 'package:ddtransfer_test/Constants/Theme.dart';
import 'package:ddtransfer_test/Constants/Theme.dart';
import 'package:ddtransfer_test/Constants/Theme.dart';
import 'package:ddtransfer_test/Constants/Theme.dart';
import 'package:ddtransfer_test/Constants/Theme.dart';
import 'package:ddtransfer_test/Constants/Theme.dart';
import 'package:ddtransfer_test/Constants/Theme.dart';
import 'package:ddtransfer_test/Constants/Theme.dart';
import 'package:ddtransfer_test/Constants/Theme.dart';
import 'package:ddtransfer_test/Constants/Theme.dart';
import 'package:ddtransfer_test/Constants/Theme.dart';
import 'package:ddtransfer_test/Interfaces/Pages/infos_vehicule.dart' hide AppTextFormField;
import 'package:ddtransfer_test/Interfaces/Pages/login_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';

import '../../Constants/style.dart';
import '../../Models/user_pro.dart';
import '../../Models/user.dart';
import '../../components/app_text_form_field.dart';
// import '../../utils/extensions.dart';
// import '../Constants/app_colors.dart';
import '../../constants/app_constants.dart';
import 'auth_cubit.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({Key? key}) : super(key: key);

  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController firstNameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController adresseController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  final FocusNode _confirmPasswordFocusNode = FocusNode();
  bool isObscure = true;
  bool isConfirmPasswordObscure = true;

  @override
  Widget build(BuildContext context) {
    final size = context.mediaQuerySize;
    // return BlocBuilder<AuthCubit, AuthState>(
    //   builder: (context, state) {
    //     return SafeArea(
    //       child: Scaffold(
    return BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is RegisteringSucess && state.registrationResponse != null) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                // builder: (_) => InfosVehicule(userId: state.registrationResponse!.id),
                builder: (_) => LoginPage(),
              ),
            );
          }
        },

        builder: (context, state) {
        return SafeArea(
          child: Scaffold(

          body: Form(
              key: _formKey,
              child: ListView(
                children: [
                  Container(
                    height: size.height * 0.24,
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          ArgonColors.blue,
                          ArgonColors.blue,
                          ArgonColors.darkBlue,
                        ],
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(
                            top: 15,
                          ),
                          child: IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(
                              Icons.arrow_back_ios,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Column(
                          children: [
                            Text(
                              'Inscription',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(
                              height: 6,
                            ),
                            Text(
                              'Créez votre compte',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 30,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        AppTextFormField(
                          prefixIcon: Icon(Icons.person,color: ArgonColors.darkBlue),

                          labelText: 'Nom',
                          autofocus: true,
                          keyboardType: TextInputType.name,
                          textInputAction: TextInputAction.next,
                          onChanged: (value) => _formKey.currentState?.validate(),
                          validator: (value) {
                            return value!.isEmpty
                                ? 'Veuillez entrer votre nom '
                                : value.length < 1
                                    ? 'Nom invalide'
                                    : null;
                          },
                          controller: lastNameController,
                        ),
                        AppTextFormField(
                          prefixIcon: Icon(Icons.person,color: ArgonColors.darkBlue),

                          labelText: 'Prénom',
                          autofocus: true,
                          keyboardType: TextInputType.name,
                          textInputAction: TextInputAction.next,
                          onChanged: (value) => _formKey.currentState?.validate(),
                          validator: (value) {
                            return value!.isEmpty
                                ? 'Veuillez entrer votre prénom '
                                : value.length < 1
                                    ? 'Nom invalide'
                                    : null;
                          },
                          controller: firstNameController,
                        ),
                        AppTextFormField(
                          prefixIcon: Icon(Icons.phone,color: ArgonColors.darkBlue),

                          labelText: 'Téléphone',
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          onChanged: (value) {
                            _formKey.currentState?.validate();
                          },
                          validator: (value) {
                            return value!.isEmpty
                                ? 'Veuillez entrer votre numero de téléphone'
                                : AppConstants.numRegex.hasMatch(value)
                                    ? null
                                    : 'Numéro de téléphone invalide';
                          },
                          controller: phoneController,
                        ),

                        AppTextFormField(
                          prefixIcon: Icon(Icons.location_pin,color: ArgonColors.darkBlue),

                          labelText: 'Adresse',
                          keyboardType: TextInputType.text,
                          textInputAction: TextInputAction.next,
                          onChanged: (value) {
                            _formKey.currentState?.validate();
                          },
                          validator: (value) {
                            return value!.length<2 || value!.isEmpty==true ?  'Adresse saisit incorrecte' :null;
                          },
                          controller: adresseController,
                        ),
                        AppTextFormField(
                          prefixIcon: Icon(Icons.email,color: ArgonColors.darkBlue),
                          labelText: 'Adresse email',
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          onChanged: (value) {
                            _formKey.currentState?.validate();
                          },
                          validator: (value) {
                            return !AppConstants.emailRegex.hasMatch(value ?? "") || (value?.isEmpty == true) ? 'Adresse email invalide' : null;
                          },

                          controller: emailController,
                        ),

                        AppTextFormField(
                          labelText: 'Mot de passe',
                          onEditingComplete:(){_confirmPasswordFocusNode.requestFocus();},

                          keyboardType: TextInputType.visiblePassword,
                          textInputAction: TextInputAction.next,
                          prefixIcon: Icon(Icons.password),

                          onChanged: (_) => _formKey.currentState?.validate(),
                          validator: (value) {
                            return value!.isEmpty
                                ? 'Veuillez entrer un mot de passe (min 8 charactéres, chiffre(s) inclut)'
                                : AppConstants.passwordRegex.hasMatch(value)
                                    ? null
                                    : 'Mot de passe invalide';
                          },
                          controller: passwordController,
                          obscureText: isObscure,
                          suffixIcon: IconButton(
                            color: ArgonColors.darkBlue,
                            onPressed: () => setState(() {
                              isObscure = !isObscure;
                            }),
                            style: ButtonStyle(
                              minimumSize: MaterialStateProperty.all(
                                const Size(48, 48),
                              ),
                            ),
                            icon: Icon(
                              isObscure
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: Colors.black,
                            ),
                          ),

                        ),

                        AppTextFormField(
                          prefixIcon: Icon(Icons.password),
                          focusNode: _confirmPasswordFocusNode,

                          labelText: 'Confirmer le mot de passe',
                          keyboardType: TextInputType.visiblePassword,
                          textInputAction: TextInputAction.done,
                          onChanged: (value) {
                            _formKey.currentState?.validate();
                          },
                          validator: (value) {
                            return value!.isEmpty
                                ? 'Veuillez re-saisir le mot de passe'
                                : AppConstants.passwordRegex.hasMatch(value)
                                    ? passwordController.text == value
                                        ? null
                                        : 'Mot de passe non identique !'
                                    : 'Mot de passe invalide !';
                          },
                          controller: confirmPasswordController,
                          obscureText: isConfirmPasswordObscure,
                          suffixIcon: IconButton(
                            color: ArgonColors.darkBlue,

                            onPressed: () {
                              setState(() {
                                isConfirmPasswordObscure =
                                    !isConfirmPasswordObscure;
                              });
                            },
                            style: ButtonStyle(

                              minimumSize: MaterialStateProperty.all(
                                const Size(48, 48),
                              ),
                            ),
                            icon: Icon(
                              isConfirmPasswordObscure
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        // FilledButton(
                        //   onPressed: (_formKey.currentState!.validate())
                        //       ? () {
                        //     _register();
                        //   }
                        //       : null,
                        //   child: state is AuthLoading
                        //       ? const CircularProgressIndicator()
                        //       : const Text("S'inscrire"),
                        // ),

                        FilledButton(
                          onPressed: (_formKey.currentState?.validate() ?? false)
                              ? () {
                            // Appelle le Cubit pour s'inscrire
                            context.read<AuthCubit>().register(
                              RegistrationRequest(
                                firstName: firstNameController.text,
                                lastName: lastNameController.text,
                                phone: phoneController.text,
                                email: emailController.text,
                                password: passwordController.text,
                                password2: confirmPasswordController.text,
                                adresse: adresseController.text,
                                userType: "driver",
                              ),
                              context,
                            );
                          }
                              : null,
                          child: state is AuthLoading
                              ? const CircularProgressIndicator()
                              : const Text("S'inscrire"),
                        )

                      ],
                    ),
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: 10, horizontal: 25),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'J\'ai déjà un compte?',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: Colors.black),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          style: Theme.of(context).textButtonTheme.style,
                          child: Text(
                            'Connexion',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: ArgonColors.green,
                                      fontWeight: FontWeight.bold,
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<int> _register() async {
    final registrationRequest = RegistrationRequest(
      password: passwordController.text,
      password2: confirmPasswordController.text,
      firstName: firstNameController.text,
      lastName: lastNameController.text,
      adresse: adresseController.text,
      userType: "driver",
      phone: phoneController.text,
      email: emailController.text,
    );

    final userId = await context
        .read<AuthCubit>()
        .register(registrationRequest, context);

    return userId;
  }


}
