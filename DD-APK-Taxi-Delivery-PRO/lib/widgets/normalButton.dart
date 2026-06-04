
import 'package:flutter/material.dart';

import '../Constants/Theme.dart';

class CustomButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onPressed;
  final String text;
  final Color? color;

  const CustomButton({super.key, 
    this.isLoading = false,
    required this.text,
    required this.onPressed,
    this.color
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color?? ArgonColors.sombre,
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? CircularProgressIndicator()
          : Text(
              text,
              style: TextStyle(color: ArgonColors.white),
            ),
    );
  }
}
