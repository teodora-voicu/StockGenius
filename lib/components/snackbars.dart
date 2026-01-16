import 'package:flutter/material.dart';
import 'package:project2/components/text_styles.dart';

class ErrorSnackbar extends SnackBar {
  ErrorSnackbar({
    super.key,
    required String errorText,
    required BuildContext context,
    bool elevate = false,
  }) : super(
          content: Text(
            errorText,
            style: TextStyles.hintStyle.copyWith(
              color: const Color.fromARGB(255, 206, 20, 7),
              fontSize: 15,
              fontWeight: FontWeight.w400,
            ),
          ),
          duration: const Duration(milliseconds: 1500),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.white,
          elevation: 5,
          margin: elevate ? const EdgeInsets.only(bottom: 65) : null,
        );
}

class StatusSnackbar extends SnackBar {
  StatusSnackbar({
    super.key,
    required String statusText,
    required BuildContext context,
  }) : super(
          content: Text(
            statusText,
            style: TextStyles.hintStyle.copyWith(
              color: const Color.fromARGB(255, 0, 122, 255),
              fontSize: 15,
              fontWeight: FontWeight.w400,
            ),
          ),
          duration: const Duration(milliseconds: 1500),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.white,
          elevation: 5,
        );
}

