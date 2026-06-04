import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../Components/image_renderer.dart';
import '../../../Constants/Theme.dart';
import '../../../Models/Dto/InterOp.dart';
import '../../../ThemeChanger/ThemeChanger.dart';

Widget serviceCard(ServiceModel serviceModel) {
  return Container(
    margin: EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
    // decoration: BoxDecoration(
    //    color: Colors.white.withOpacity(0.1),
    //   borderRadius: BorderRadius.circular(15.0),
    //   border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.0),
    // ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          height: 60,
          width: 90,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(80),
            // color: ServiceModel.color,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(60),
            child: getImageFromAssets(
              "${serviceModel.img}.png",
              height: 60,
              width: 60,
              // fit: BoxFit8contain,
            ),
          ),
        ),
        SizedBox(height: 10),
        Text(
          serviceModel.libelle,
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}

Widget serviceCard1(ServiceModel serviceModel) {
  return Container(
    margin: EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
    // decoration: BoxDecoration(
    //    color: Colors.white.withOpacity(0.1),
    //   borderRadius: BorderRadius.circular(15.0),
    //   border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.0),
    // ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            // color: ServiceModel.color,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: getImageFromAssets(
              "${serviceModel.img}.png",
              height: 5,
              width: 5,
              // fit: BoxFit8contain,
            ),
          ),
        ),
        SizedBox(height: 10),
              ],
    ),
  );
}