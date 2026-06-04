
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Constants/Theme.dart';
import '../Constants/style.dart';
import '../ThemeChanger/ThemeChanger.dart';

class AppTextFormField extends StatelessWidget {
  const AppTextFormField({
    required this.textInputAction,
    required this.labelText,
    required this.keyboardType,
    required this.controller,
    super.key,
    this.hintText,
    this.onChanged,
    this.validator,
    this.obscureText,
    this.prefixIcon,
    this.suffixIcon,
    this.onEditingComplete,
    this.autofocus,
    this.focusNode,
  });

  final void Function(String)? onChanged;
  final String? Function(String?)? validator;
  final TextInputAction textInputAction;
  final TextInputType keyboardType;
  final TextEditingController controller;
  final bool? obscureText;
  final String? hintText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String labelText;
  final bool? autofocus;
  final FocusNode? focusNode;
  final void Function()? onEditingComplete;

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Get.put(ThemeChanger()).theme.value;
    Color color = isDarkMode ? ArgonColors.white : ArgonColors.sombrelIght;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: SizedBox(
       width: double.infinity,
       child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        focusNode: focusNode,
        onChanged: onChanged,
        autofocus: autofocus ?? false,
        validator: validator,
        obscureText: obscureText ?? false,
        obscuringCharacter: '*',
        onEditingComplete: onEditingComplete,
        decoration: InputDecoration(
          labelStyle: textStyleImportant.copyWith(color: color), // Apply color here
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          labelText: labelText,
          hintText: hintText,
          hintStyle: TextStyle(color: color.withOpacity(0.7), fontSize: 14 * Get.textScaleFactor),
          floatingLabelBehavior: FloatingLabelBehavior.always,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: BorderSide(color: Colors.red),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: BorderSide(color: Colors.red),
          ),
        ),
        onTapOutside: (event) => FocusScope.of(context).unfocus(),
        style:  TextStyle(
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
      ),
    );
  }
}
