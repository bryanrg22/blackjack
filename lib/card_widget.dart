// card_widget.dart
// Bryan Ramirez-Gonzalez
// Final Project - Blackjack - TAC 368
// Reusable widget to display a single playing card with flip animation

import "dart:math";
import "package:flutter/material.dart";
import "game_state.dart";

class CardWidget extends StatefulWidget {
  final PlayingCard? card; // null means show the back of the card
  final bool faceDown;

  CardWidget({this.card, this.faceDown = false, super.key});

  @override
  State<CardWidget> createState() => _CardWidgetState();
}

class _CardWidgetState extends State<CardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _flipController;

  @override
  void initState() {
    super.initState();
    // controller value: 0 = back showing, 1 = front showing
    _flipController = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
      value: widget.faceDown ? 0.0 : 1.0,
    );
  }

  @override
  void didUpdateWidget(CardWidget old) {
    super.didUpdateWidget(old);
    // when faceDown changes, run the flip animation
    if (old.faceDown != widget.faceDown) {
      if (widget.faceDown) {
        _flipController.reverse();
      } else {
        _flipController.forward();
      }
    }
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // entrance animation: slide down + fade in (only fires once on mount)
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 400),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, -30 * (1 - value)),
            child: child,
          ),
        );
      },
      // inner: 3D flip animation triggered when faceDown changes
      child: AnimatedBuilder(
        animation: _flipController,
        builder: (context, _) {
          double v = _flipController.value;
          bool showFront = v > 0.5;
          // angle goes from 0 (flat back) to pi/2 (edge) to 0 (flat front)
          double angle = showFront ? (1 - v) * pi : v * pi;
          return Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001) // perspective
              ..rotateY(angle),
            alignment: Alignment.center,
            child: showFront ? _buildFront() : _buildBack(),
          );
        },
      ),
    );
  }

  // back of card (face-down)
  Widget _buildBack() {
    return Container(
      height: 110,
      width: 75,
      decoration: BoxDecoration(
        color: Color(0xFF8B0000),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(width: 2, color: Colors.white),
      ),
      child: Center(
        child: Container(
          height: 90,
          width: 55,
          decoration: BoxDecoration(
            border: Border.all(width: 1, color: Colors.white),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Center(
            child: Text("♦",
                style: TextStyle(fontSize: 30, color: Colors.white)),
          ),
        ),
      ),
    );
  }

  // front of card (face-up)
  Widget _buildFront() {
    if (widget.card == null) return _buildBack();

    String symbol;
    Color color;
    if (widget.card!.suit == "hearts") {
      symbol = "♥"; color = Colors.red;
    } else if (widget.card!.suit == "diamonds") {
      symbol = "♦"; color = Colors.red;
    } else if (widget.card!.suit == "clubs") {
      symbol = "♣"; color = Colors.black;
    } else {
      symbol = "♠"; color = Colors.black;
    }

    return Container(
      height: 110,
      width: 75,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(width: 2, color: Colors.black),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 4,
            left: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(widget.card!.rank,
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: color)),
                Text(symbol, style: TextStyle(fontSize: 14, color: color)),
              ],
            ),
          ),
          Center(
            child: Text(symbol, style: TextStyle(fontSize: 36, color: color)),
          ),
        ],
      ),
    );
  }
}
