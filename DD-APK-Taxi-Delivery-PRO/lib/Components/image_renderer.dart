
import 'package:flutter/cupertino.dart';

Image getImageFromAssets(String img,{double? height , double ? width}){
  // Handle empty image strings gracefully - use logo as fallback
  if (img.isEmpty || img.trim().isEmpty) {
    return Image.asset("assets/imgs/logo.png", height: height, width: width);
  }
  return Image.asset("assets/imgs/$img",height: height,width: width);
}
