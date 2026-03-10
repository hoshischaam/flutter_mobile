import 'package:flutter/material.dart';

class ActionButton extends StatelessWidget {
  final IconData? icon;
  final Widget? iconWidget;
  final String text;
  final VoidCallback onPressed;
  final Color? buttonColor;
  final Color? iconColor;
  final double iconSize;

  const ActionButton({
    super.key,
    this.icon,
    this.iconWidget,
    required this.text,
    required this.onPressed,
    this.buttonColor,
    this.iconColor,
    this.iconSize = 48.0,
  }) : assert(
         (icon != null && iconWidget == null) ||
             (icon == null && iconWidget != null),
         'Harus menyediakan `icon` atau `iconWidget`, tetapi tidak keduanya.',
       );

  @override
  Widget build(BuildContext context) {
    Widget buttonBody;
    //    double gapHeight;

    if (iconWidget != null) {
      buttonBody = SizedBox(height: 90, child: iconWidget);
    } else {
      buttonBody = Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: buttonColor ?? Colors.grey[200],
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(icon!, size: 24, color: iconColor ?? Colors.blue[700]),
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onPressed,
            child: buttonBody,
          ),
        ),
        SizedBox(height: 8),
        Text(
          text,
          style: TextStyle(fontSize: 12, color: Colors.grey[700]),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
