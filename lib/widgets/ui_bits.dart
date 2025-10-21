import 'dart:ui';
import 'package:flutter/material.dart';

Color suitColor(String suit) {
  if (suit == 'Hearts' || suit == 'Diamonds') {
    return Colors.red.shade600;
  }
  return Colors.black87;
}

String suitIcon(String suit) {
  switch (suit) {
    case 'Hearts':
      return '♥';
    case 'Spades':
      return '♠';
    case 'Diamonds':
      return '♦';
    case 'Clubs':
      return '♣';
    default:
      return '?';
  }
}

class CountPill extends StatelessWidget {
  final String text;
  final Color? color;
  const CountPill(this.text, {super.key, this.color});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final c = color ?? cs.primary;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: c.withOpacity(.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: c.withOpacity(.30)),
      ),
      child: Text(text,
          style:
              TextStyle(fontWeight: FontWeight.w700, color: c, fontSize: 12)),
    );
  }
}

class SuitBadge extends StatelessWidget {
  final String suit; // Hearts, Spades, Diamonds, Clubs
  const SuitBadge(this.suit, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = suitColor(suit);
    final icon = suitIcon(suit);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: c.withOpacity(.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.withOpacity(.28)),
      ),
      child: Text(icon,
          style:
              TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: c)),
    );
  }
}

class GlassTile extends StatelessWidget {
  final Widget child;
  final BorderRadiusGeometry radius;
  const GlassTile(
      {super.key,
      required this.child,
      this.radius = const BorderRadius.all(Radius.circular(20))});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: radius,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  cs.primary.withOpacity(.06),
                  cs.secondary.withOpacity(.04)
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: cs.surfaceVariant.withOpacity(.45)),
              ),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
