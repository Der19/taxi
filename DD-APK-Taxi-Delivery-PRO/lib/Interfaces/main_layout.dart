
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';

// Imports vers les pages
import '../Constants/Theme.dart';
import '../ThemeChanger/ThemeChanger.dart';
import 'InterOperabilite/interoperabilite_home.dart';
import 'Settings/settings.dart';
// import 'Transfer/transfer_home.dart';
import 'Main/menu_screen.dart'; // <-- Assure-toi d'avoir ce fichier

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;
  final _getThemeController = Get.put(ThemeChanger());
  final Box _boxAccount = Hive.box("account_data");
  bool _theme = false ;

  @override
  void initState() {
    super.initState();
    // Récupérer le thème précédemment sélectionné, sinon false
    bool theme = _boxAccount.get("theme") ?? false;
    _getThemeController.updateTheme(theme);

    setState(() {
      _theme = theme;
    });

    // Écoute les changements de thème
    _getThemeController.theme.listen((bool newTheme) {
      setState(() {
        _theme = newTheme;
      });
    });
  }

  @override
  Widget build(BuildContext context) {

    // Liste des items pour la SalomonBottomBar
    final navBarItems = [
      // color: Colors.transparent ,
      SalomonBottomBarItem(
        icon: const Icon(Icons.home),
        title: const Text(""),
        // selectedColor: _theme ? ArgonColors.success : ArgonColors.primary2,
      ),
      SalomonBottomBarItem(
        icon: const Icon(FontAwesomeIcons.moneyBillTransfer),
        title: const Text(""),
        // selectedColor: _theme ? ArgonColors.success : ArgonColors.green,
      ),
      SalomonBottomBarItem(
        icon: const Icon(Icons.menu),
        title: const Text(""),
        // selectedColor: _theme ? ArgonColors.success : ArgonColors.info,
      ),
      SalomonBottomBarItem(
        icon: const Icon(Icons.settings),
        title: const Text(""),
        // selectedColor: ArgonColors.success,
      ),
    ];

    return Theme(
      data: _theme ? ThemeData.dark() : ThemeData.light(),
      child: SafeArea(
        child: Scaffold(
          // appBar: AppBar(
          //   iconTheme: const IconThemeData(color: ArgonColors.white),
          //   title: const Text("DD TRANSFER", style: TextStyle(color: ArgonColors.white)),
          //   backgroundColor: ArgonColors.sombre,
          //   automaticallyImplyLeading: false, // Désactive le bouton "back"
          // ),
          body: _buildBody(),
          bottomNavigationBar: SalomonBottomBar(
            currentIndex: _selectedIndex,
            backgroundColor: Colors.black,
              // selectedItemColor: Colors.yellow,
            selectedItemColor: Colors.yellow[200],
            unselectedItemColor: const Color(0xff757575),
            onTap: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            items: navBarItems,
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    // Selon _selectedIndex, on retourne une page différente
    switch (_selectedIndex) {
      // case 0:
      //   // return TransferHome();         // "Accueil"
      case 1:
        return InterOperabiliteHome(); // "Transfer"
      case 2:
        return MenuScreen();           // "Menu"
      case 3:
        return Settings();             // "Paramètre"
      default:
        return const Center(child: Text("Page introuvable"));
    }
  }
}
