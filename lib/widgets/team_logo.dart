import 'package:flutter/material.dart';

class LogoCircle extends StatelessWidget {
  final String logo;
  final double size;

  const LogoCircle({super.key, required this.logo, required this.size});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: Colors.white,
      child: Image.network(logo, width: size * 0.7, height: size * 0.7),
    );
  }
}

class TeamLogo extends StatelessWidget {
  final String name;
  final String logo;
  final double size;

  const TeamLogo({
    super.key,
    required this.name,
    required this.logo,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LogoCircle(logo: logo, size: size),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
