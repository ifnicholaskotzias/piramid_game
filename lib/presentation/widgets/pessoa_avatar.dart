import 'package:flutter/material.dart';

import '../../domain/entities/pessoa.dart';

class PessoaAvatar extends StatelessWidget {
  const PessoaAvatar({
    super.key,
    required this.pessoa,
    this.radius = 24,
  });

  final Pessoa pessoa;
  final double radius;

  static const _colors = [
    Color(0xFF6750A4),
    Color(0xFF006A60),
    Color(0xFF8C4A60),
    Color(0xFF465D91),
    Color(0xFF7D5700),
    Color(0xFF52634A),
  ];

  @override
  Widget build(BuildContext context) {
    final name = pessoa.nome.trim();
    final initial = name.isEmpty
        ? '?'
        : String.fromCharCode(name.runes.first).toUpperCase();
    final colorIndex =
        name.runes.fold<int>(0, (value, rune) => value + rune) % _colors.length;
    final color = _colors[colorIndex];
    final initialWidget = Text(
      initial,
      style: TextStyle(
        color: Colors.white,
        fontSize: radius * 0.9,
        fontWeight: FontWeight.bold,
      ),
    );

    return CircleAvatar(
      radius: radius,
      backgroundColor: color,
      child: pessoa.fotoUrl == null
          ? initialWidget
          : ClipOval(
              child: Image.network(
                pessoa.fotoUrl!,
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: color,
                  alignment: Alignment.center,
                  child: initialWidget,
                ),
              ),
            ),
    );
  }
}
