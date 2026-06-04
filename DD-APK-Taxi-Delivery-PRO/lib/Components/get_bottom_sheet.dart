
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Constants/Theme.dart';
import '../Constants/style.dart';
import '../ThemeChanger/ThemeChanger.dart';

class GetBottomSheet {
  /// Obtient le thème actuel
  final bool theme = Get.put(ThemeChanger()).theme.value;

  /// Affiche un BottomSheet personnalisé
  void showGetBottomSheet(
      Widget child, {
        String text = "",
      }) {
    Get.bottomSheet(
      Container(
        height: Get.height * 0.6, // Fix the height for the bottom sheet
        decoration: BoxDecoration(
          color: theme ? ArgonColors.sombre : ArgonColors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // En-tête avec texte et bouton de fermeture
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  text,
                  style: textStyleImportant.copyWith(
                    color: theme ? ArgonColors.white : ArgonColors.sombre,
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.close,
                    size: 30,
                    color: theme ? ArgonColors.white : ArgonColors.sombrelIght,
                  ),
                  onPressed: () {
                    Get.back(); // Ferme le BottomSheet
                  },
                ),
              ],
            ),
            const SizedBox(height: 16.0),
            // Contenu du BottomSheet
            Expanded(
              child: child,
            ),
          ],
        ),
      ),
      isScrollControlled: true, // Permet un défilement fluide si le contenu dépasse l'écran
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
    );
  }
}

