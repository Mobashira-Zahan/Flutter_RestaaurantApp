// lib/widgets/common/app_button.dart

import 'package:flutter/material.dart';

enum ButtonType { primary, secondary, outline }

class AppButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String text;
  final bool isLoading;
  final ButtonType type;
  final double? width;
  final double? height;

  const AppButton({
    Key? key,
    required this.onPressed,
    required this.text,
    this.isLoading = false,
    this.type = ButtonType.primary,
    this.width,
    this.height,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEnabled = onPressed != null && !isLoading;

    Widget buttonChild;
    if (isLoading) {
      buttonChild = const SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    } else {
      buttonChild = Text(
        text,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: type == ButtonType.primary
              ? Colors.white
              : type == ButtonType.secondary
              ? theme.primaryColor
              : theme.primaryColor,
        ),
      );
    }

    ButtonStyle style;
    switch (type) {
      case ButtonType.primary:
        style = ElevatedButton.styleFrom(
          backgroundColor: theme.primaryColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor: theme.primaryColor.withOpacity(0.5),
          minimumSize: Size(width ?? double.infinity, height ?? 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        );
        return ElevatedButton(
          onPressed: isEnabled ? onPressed : null,
          style: style,
          child: buttonChild,
        );
      case ButtonType.secondary:
        style = ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: theme.primaryColor,
          elevation: 0,
          minimumSize: Size(width ?? double.infinity, height ?? 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        );
        return ElevatedButton(
          onPressed: isEnabled ? onPressed : null,
          style: style,
          child: buttonChild,
        );
      case ButtonType.outline:
        return OutlinedButton(
          onPressed: isEnabled ? onPressed : null,
          style: OutlinedButton.styleFrom(
            foregroundColor: theme.primaryColor,
            side: BorderSide(color: theme.primaryColor),
            minimumSize: Size(width ?? double.infinity, height ?? 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: buttonChild,
        );
    }
  }
}
