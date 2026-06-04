// import 'package:dd_taxi/pages/Auth/cubit/auth_cubit.dart';
// import 'package:dd_taxi/pages/Home/Profile/profile.dart';
// import 'package:dd_taxi/pages/Home/Settings/settings_options.dart';
// import 'package:dd_taxi/utils/navigators.dart';
import 'package:ddtransfer_test/Interfaces/About/about.dart';
import 'package:ddtransfer_test/Interfaces/Auth/login.dart';
import 'package:ddtransfer_test/Interfaces/Settings/settings_options.dart';
// import 'package:ddtransfer_test/Interfaces/Ecommerce/TaxiClient/settings_options.dart';
// import 'package:ddtransfer_test/Interfaces/Transfer/admin_account.dart';
import 'package:ddtransfer_test/Interfaces/profile/profile.dart';
import 'package:ddtransfer_test/Services/Notifications/notifications.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:logger/logger.dart';

import '../../../Services/AuthService.dart';
import '../../../Services/Navigators/navigator.dart';
import '../../../Services/Popups/popups.dart';
// import '../../Auth/login.dart';

class Settings extends StatefulWidget {
  const Settings({Key? key}) : super(key: key);

  @override
  _SettingsState createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  bool isSombre = false;


  @override
  Widget build(BuildContext context) {
    return Theme(
      data: isSombre ? ThemeData.dark() : ThemeData.light(),
      child: SafeArea(
        child: Scaffold(
          appBar: AppBar(
            title: const Text("Paramètres"),
          ),
          body: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 400),
              child: ListView(
                children: [
                  buildSettingsSection(
                    titre: SettingsOption.general,
                    children: [
                      buildSettingsTile(
                        context: context,
                        titre: SettingsOption.darkMode,
                        icone: Icons.dark_mode_outlined,
                        trailing: Switch(
                          value: isSombre,
                          onChanged: (valeur) {
                            setState(() {
                              isSombre = valeur;
                            });
                          },
                        ),
                      ),
                      buildSettingsTile(
                        context: context,
                        titre: SettingsOption.notifications,
                        icone: Icons.notifications_none_rounded,
                      ),
                      buildSettingsTile(
                        context: context,
                        titre: SettingsOption.securityStatus,
                        icone: CupertinoIcons.lock_shield,
                      ),
                    ],
                  ),
                  const Divider(),
                  buildSettingsSection(
                    titre: SettingsOption.contacts,
                    children: [
                      buildSettingsTile(
                        context: context,
                        titre: SettingsOption.profile,
                        icone: Icons.person_outline_rounded,
                      ),
                    ],
                  ),
                  const Divider(),
                  // buildSettingsSection(
                  //   titre: SettingsOption.accounts,
                  //   children: [
                  //     buildSettingsTile(
                  //       context: context,
                  //       titre: SettingsOption.accounts,
                  //       icone: Icons.person_outline_rounded,
                  //     ),
                  //   ],
                  // ),
                  // const Divider(),
                  buildSettingsSection(
                    children: [
                      buildSettingsTile(
                        context: context,
                        titre: SettingsOption.helpAndFeedback,
                        icone: Icons.help_outline_rounded,
                      ),
                      buildSettingsTile(
                        context: context,
                        titre: SettingsOption.about,
                        icone: Icons.info_outline_rounded,
                      ),
                      buildSettingsTile(
                        context: context,
                        titre: SettingsOption.signOut,
                        icone: Icons.exit_to_app_rounded,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }



  Widget buildSettingsTile({
    required String titre,
    required IconData icone,
    required BuildContext context,
    Widget? trailing,
  }) {


    Future<void> _clearSessionSafely() async {
      final loginBox = Hive.box("login");
      final accountBox = Hive.box("account_data");

      // Supprime les clés une par une
      if (loginBox.isOpen) {
        await loginBox.delete("token");
        await loginBox.delete("email");
        await loginBox.delete("loginStatus");
      }

      if (accountBox.isOpen) {
        await accountBox.clear();
      }

      final madjindoBox = await Hive.openBox("madjindo_data");
      final sessionActive = madjindoBox.get("madjindo_session_active") == true;
      if (!sessionActive) {
        await madjindoBox.delete("madjindo_token");
      }
    }

    _logOut() async {
      // Afficher popup
      Popup.showMyDialog("Déconnexion...", context);
      await Future.delayed(Duration(seconds: 1)); // juste pour l'affichage
      Get.back(); // ferme le popup

      try {
        // Appel API pour logout
        await AuthService.logOut();

        // Supprimer les données utilisateur
        await _clearSessionSafely();

        // Redirection vers login et suppression de toute la pile
        Get.offAll(Login());

      } catch (e) {
        Logger().e("Erreur lors de la déconnexion: $e");
      }
    }



    Future<void> onTapped(BuildContext context) async {
      if (titre == SettingsOption.profile) {
        Navigators.navigateToRoute(context, const ProfilePage());
      } else if (titre == SettingsOption.signOut) {
        // context.read<AuthCubit>().logOut(context);
        Navigator.of(context).pop();

        // Appeler la déconnexion
        await _logOut();
      }  else if (titre == SettingsOption.about) {
        Navigators.navigateToRoute(context, const AboutPage());
      }
      else if (titre == SettingsOption.notifications) {
        Navigators.navigateToRoute(context, const NotificationsPage());
      }
      // else if (titre == SettingsOption.accounts) {
      //   Navigators.navigateToRoute(context, AdminAccount());
      // }
    }

    return ListTile(
      title: Text(titre),
      leading: Icon(icone),
      trailing: trailing,
      onTap: () => onTapped(context),
    );
  }

  Widget buildSettingsSection({
    String? titre,
    required List<Widget> children,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (titre != null)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              titre,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        Column(
          children: children,
        ),
      ],
    );
  }
}
