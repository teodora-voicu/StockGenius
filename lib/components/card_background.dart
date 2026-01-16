import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class CardBackground extends StatefulWidget {
  final VoidCallback dismissBehaviour;
  const CardBackground({super.key, required this.dismissBehaviour});

  @override
  State<CardBackground> createState() => _CardBackgroundState();
}

class _CardBackgroundState extends State<CardBackground> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: ShapeDecoration(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          side: const BorderSide(width: 0.75, color: Colors.red),
          borderRadius: BorderRadius.circular(11),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: SvgPicture.asset(
                  "assets/delete_icon.svg",
                  // ignore: deprecated_member_use
                  color: Colors.red,
                ),
                onPressed: () => widget.dismissBehaviour(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
