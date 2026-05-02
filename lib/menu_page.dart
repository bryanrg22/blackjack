// menu_page.dart
// Bryan Ramirez-Gonzalez
// Final Project - Blackjack - TAC 368
// Main menu - shows chip balance, play button, reset button

import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";

import "chips_state.dart";
import "game_page.dart";
import "game_state.dart";
import "sound_state.dart";

class MenuPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    ChipsCubit cc = BlocProvider.of<ChipsCubit>(context);
    ChipsState cs = cc.state;
    SoundCubit sc = BlocProvider.of<SoundCubit>(context);

    return Scaffold(
      body: Container(
        // green felt background
        decoration: BoxDecoration(
          color: Color(0xFF0B5D3B),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 40),
              // app icon
              Container(
                height: 200, width: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(40),
                  image: DecorationImage(
                    image: AssetImage("assets/logo.png"),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              SizedBox(height: 20),
              Text("BLACKJACK",
                style: TextStyle(fontSize: 48, color: Colors.amber,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4)),
              SizedBox(height: 10),
              Text("Pays 3 to 2",
                style: TextStyle(fontSize: 18, color: Colors.white70)),
              SizedBox(height: 40),
              // chip balance with animation
              Container(
                padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                decoration: BoxDecoration(
                  color: Color(0xFF1A1A1A),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(width: 2, color: Colors.amber),
                ),
                child: TweenAnimationBuilder<int>(
                  tween: IntTween(begin: 0, end: cs.chips),
                  duration: Duration(milliseconds: 800),
                  curve: Curves.easeOut,
                  builder: (context, value, child) {
                    return Text("\$$value",
                      style: TextStyle(fontSize: 36,
                        color: Colors.amber,
                        fontWeight: FontWeight.bold));
                  },
                ),
              ),
              SizedBox(height: 20),
              Text("Hands Played: ${cs.handsPlayed}  |  Won: ${cs.handsWon}",
                style: TextStyle(fontSize: 16, color: Colors.white70)),
              SizedBox(height: 40),
              // play button
              ElevatedButton(
                onPressed: cs.chips > 0
                    ? () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => BlocProvider<GameCubit>(
                              create: (context) => GameCubit(),
                              child: BlocProvider<SoundCubit>.value(
                                value: sc,
                                child: BlocProvider<ChipsCubit>.value(
                                  value: cc,
                                  child: GamePage(),
                                ),
                              ),
                            ),
                          ),
                        );
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  padding: EdgeInsets.symmetric(horizontal: 60, vertical: 18),
                ),
                child: Text("PLAY",
                  style: TextStyle(fontSize: 24, color: Colors.black,
                    fontWeight: FontWeight.bold)),
              ),
              SizedBox(height: 15),
              // reset chips button (only show if chips are 0 or low)
              if (cs.chips < 100)
                ElevatedButton(
                  onPressed: () { cc.resetChips(); },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                  ),
                  child: Text("Reset Chips (Get \$1000)",
                    style: TextStyle(fontSize: 16, color: Colors.white)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
