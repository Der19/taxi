
import 'package:flutter/material.dart';

import '../Constants/Theme.dart';
class CustomButton extends StatelessWidget {
  final String text;
  final bool isLoading;
  final Color? backgroundColor;
  final Color? textColor;
  final VoidCallback? onPressed;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.backgroundColor,
    this.textColor,
    this.isLoading=false
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: onPressed != null ? ArgonColors.darkBlue : Colors.grey,
        textStyle: const TextStyle(fontSize: 16, color: ArgonColors.white),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      child: isLoading ? SizedBox(
        height: 20, // Adjust the height as needed
        width: 20,  // Adjust the width as needed
        child: CircularProgressIndicator(
          color: ArgonColors.white,
          strokeWidth: 2,
        ),
      ): Text(
        text,
        style: TextStyle(color: ArgonColors.white),
      ),
    );
  }
}
