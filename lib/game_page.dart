// game_page.dart
// Bryan Ramirez-Gonzalez
// Final Project - Blackjack - TAC 368
// The actual game UI with cards, hands, and action buttons

import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";

import "card_widget.dart";
import "chips_state.dart";
import "game_state.dart";
import "sound_state.dart";

class GamePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GameCubit, GameState>(
      builder: (context, gs) {
        return BlocBuilder<ChipsCubit, ChipsState>(
          builder: (context, cs) {
            return GameView();
          },
        );
      },
    );
  }
}

class GameView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    GameCubit gc = BlocProvider.of<GameCubit>(context);
    GameState gs = gc.state;
    ChipsCubit cc = BlocProvider.of<ChipsCubit>(context);
    ChipsState cs = cc.state;
    SoundCubit sc = BlocProvider.of<SoundCubit>(context);

    int dealerTotal = GameCubit.handValue(gs.dealerHand);
    // when dealer card is hidden, only count visible card
    int dealerVisibleTotal = gs.dealerHidden && gs.dealerHand.length > 1
        ? gs.dealerHand[1].value
        : dealerTotal;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/table.png"),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // top bar - back button and chip count
              Padding(
                padding: EdgeInsets.all(10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: Colors.white, size: 30),
                      onPressed: () { Navigator.of(context).pop(); },
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                      decoration: BoxDecoration(
                        color: Color(0xFF1A1A1A),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(width: 2, color: Colors.amber),
                      ),
                      child: TweenAnimationBuilder<int>(
                        tween: IntTween(begin: 0, end: cs.chips),
                        duration: Duration(milliseconds: 800),
                        curve: Curves.easeOut,
                        builder: (context, value, child) {
                          return Text("\$$value",
                            style: TextStyle(fontSize: 22,
                              color: Colors.amber, fontWeight: FontWeight.bold));
                        },
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),
              Text("DEALER ${gs.dealerHand.isNotEmpty ? "($dealerVisibleTotal)" : ""}",
                style: TextStyle(fontSize: 18,
                  color: Colors.white, fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
              buildDealerHand(gs),
              // status / result message in middle
              Expanded(
                child: Center(
                  child: buildStatus(gs, gc, cc),
                ),
              ),
              // player section
              buildPlayerHands(gs),
              SizedBox(height: 8),
              if (gs.playerHands.isEmpty || gs.playerHands.every((h) => h.isEmpty))
                Text("YOU",
                  style: TextStyle(fontSize: 18,
                    color: Colors.white, fontWeight: FontWeight.bold)),
              SizedBox(height: 12),
              // bet display
              if (gs.bets.isNotEmpty)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  decoration: BoxDecoration(
                    color: Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(width: 1, color: Colors.amber),
                  ),
                  child: Text(_buildBetText(gs),
                    style: TextStyle(fontSize: 16, color: Colors.amber)),
                ),
              SizedBox(height: 12),
              // action buttons
              buildActions(context, gs, gc, cc, sc),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // build the bet display text
  String _buildBetText(GameState gs) {
    if (gs.bets.length == 1) return "Bet: \$${gs.bets[0]}";
    int total = gs.bets.fold(0, (sum, b) => sum + b);
    return "Bet: \$${gs.bets[0]} + \$${gs.bets[1]} = \$$total";
  }

  // build the dealer's hand of cards (cascade layout - cards overlap)
  Widget buildDealerHand(GameState gs) {
    Widget content;
    if (gs.dealerHand.isEmpty) {
      content = SizedBox(height: 110, key: ValueKey("dealer_empty"));
    } else {
      content = Padding(
        key: ValueKey("dealer_has_cards"),
        padding: EdgeInsets.symmetric(horizontal: 12),
        child: _buildCascadedHand(
          gs.dealerHand, "dealer", gs.dealerHidden,
        ),
      );
    }
    return AnimatedSwitcher(
      duration: Duration(milliseconds: 400),
      transitionBuilder: (child, animation) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: Offset(1.5, 0),
            end: Offset.zero,
          ).animate(animation),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: content,
    );
  }

  // helper to build a cascaded hand (cards overlapping like a real hand)
  Widget _buildCascadedHand(List<PlayingCard> cards, String prefix,
      [bool firstFaceDown = false]) {
    if (cards.isEmpty) return SizedBox(height: 110);

    double cardWidth = 75;
    double overlap = 35; // each new card peeks 35px past previous
    double totalWidth = cardWidth + (cards.length - 1) * overlap;

    List<Widget> stacked = [];
    for (int i = 0; i < cards.length; i++) {
      bool faceDown = (i == 0 && firstFaceDown);
      stacked.add(Positioned(
        left: i * overlap,
        top: 0,
        child: CardWidget(
          key: ValueKey("${prefix}_${i}_${cards[i].rank}_${cards[i].suit}"),
          card: cards[i],
          faceDown: faceDown,
        ),
      ));
    }

    return SizedBox(
      width: totalWidth,
      height: 110,
      child: Stack(clipBehavior: Clip.none, children: stacked),
    );
  }

  // build all the player's hands (1 or 2 hands after splitting)
  Widget buildPlayerHands(GameState gs) {
    Widget content;
    if (gs.playerHands.isEmpty || gs.playerHands.every((h) => h.isEmpty)) {
      content = SizedBox(height: 110, key: ValueKey("player_empty"));
    } else {
      List<Widget> handBoxes = [];
      for (int i = 0; i < gs.playerHands.length; i++) {
        handBoxes.add(_buildSingleHandBox(gs, i));
        if (i < gs.playerHands.length - 1) {
          handBoxes.add(SizedBox(width: 8));
        }
      }
      content = Padding(
        key: ValueKey("player_has_cards"),
        padding: EdgeInsets.symmetric(horizontal: 8),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: handBoxes,
          ),
        ),
      );
    }
    return AnimatedSwitcher(
      duration: Duration(milliseconds: 400),
      transitionBuilder: (child, animation) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: Offset(1.5, 0),
            end: Offset.zero,
          ).animate(animation),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: content,
    );
  }

  // build one player hand box (with optional gold border for active hand)
  Widget _buildSingleHandBox(GameState gs, int handIndex) {
    bool isActive = (gs.phase == "playing" && handIndex == gs.activeHandIndex);
    bool hasMultipleHands = gs.playerHands.length > 1;
    String result = gs.results[handIndex];
    int total = GameCubit.handValue(gs.playerHands[handIndex]);

    // header text: "Hand 1" + total or result
    String stat;
    Color statColor = Colors.white;
    if (result == "") {
      stat = "$total";
    } else if (result == "Bust") {
      stat = "BUST ($total)";
      statColor = Colors.red;
    } else if (result == "Win" || result == "Blackjack") {
      stat = "WIN ($total)";
      statColor = Colors.green;
    } else if (result == "Lose") {
      stat = "LOSE ($total)";
      statColor = Colors.red;
    } else if (result == "Push") {
      stat = "PUSH ($total)";
      statColor = Colors.amber;
    } else {
      stat = "$total";
    }

    // wrap the hand in a box (with active glow when this hand is being played)
    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      decoration: BoxDecoration(
        border: Border.all(
          width: isActive ? 3 : 0,
          color: isActive ? Colors.amber : Colors.transparent,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: EdgeInsets.all(4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasMultipleHands)
            Text("Hand ${handIndex + 1}",
              style: TextStyle(fontSize: 12, color: Colors.white70)),
          Text(stat,
            style: TextStyle(
                fontSize: hasMultipleHands ? 14 : 16,
                color: statColor,
                fontWeight: FontWeight.bold)),
          SizedBox(height: 4),
          _buildCascadedHand(gs.playerHands[handIndex], "player_$handIndex"),
        ],
      ),
    );
  }

  // build the status / result message in the center of the screen
  Widget buildStatus(GameState gs, GameCubit gc, ChipsCubit cc) {
    if (gs.phase == "betting") {
      return Text("Place your bet to begin",
        style: TextStyle(fontSize: 24, color: Colors.white,
          fontWeight: FontWeight.bold));
    }
    if (gs.phase == "gameOver") {
      // for single hand: big WIN/LOSE/etc. message
      // for multiple hands: per-hand results are already shown in _buildSingleHandBox
      if (gs.playerHands.length == 1) {
        String result = gs.results[0];
        Color color;
        if (result == "Win" || result == "Blackjack") color = Colors.green;
        else if (result == "Push") color = Colors.amber;
        else color = Colors.red;
        return TweenAnimationBuilder<double>(
          key: ValueKey("result_$result"),
          tween: Tween<double>(begin: 0.0, end: 1.0),
          duration: Duration(milliseconds: 500),
          curve: Curves.elasticOut,
          builder: (context, value, child) {
            return Transform.scale(scale: value, child: child);
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(width: 3, color: color),
            ),
            child: Text(result.toUpperCase(),
              style: TextStyle(fontSize: 42, color: color,
                fontWeight: FontWeight.bold, letterSpacing: 4)),
          ),
        );
      } else {
        // multi-hand: show net result summary
        int net = 0;
        for (int i = 0; i < gs.playerHands.length; i++) {
          String r = gs.results[i];
          int b = gs.bets[i];
          if (r == "Win") net += b;
          else if (r == "Blackjack") net += (b * 3 ~/ 2);
          else if (r == "Bust" || r == "Lose") net -= b;
        }
        Color color = net > 0 ? Colors.green : (net < 0 ? Colors.red : Colors.amber);
        String netLabel = net > 0 ? "+\$$net" : (net < 0 ? "-\$${-net}" : "Even");
        return TweenAnimationBuilder<double>(
          key: ValueKey("split_result_$net"),
          tween: Tween<double>(begin: 0.0, end: 1.0),
          duration: Duration(milliseconds: 500),
          curve: Curves.elasticOut,
          builder: (context, value, child) {
            return Transform.scale(scale: value, child: child);
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 25, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(width: 3, color: color),
            ),
            child: Text(netLabel,
              style: TextStyle(fontSize: 32, color: color,
                fontWeight: FontWeight.bold, letterSpacing: 2)),
          ),
        );
      }
    }
    return SizedBox.shrink();
  }

  // build action buttons based on current phase
  Widget buildActions(BuildContext context, GameState gs, GameCubit gc,
      ChipsCubit cc, SoundCubit sc) {
    if (gs.phase == "betting") {
      return buildBetButtons(gs, gc, cc, sc);
    }
    if (gs.phase == "playing") {
      List<Widget> buttons = [
        actionButton("HIT", Colors.blue, () {
          sc.playCardFlip();
          gc.hit();
          // if any final state was reached, resolve chips
          if (gc.state.phase == "gameOver") {
            _resolveAllChips(gc.state, cc, sc);
          }
        }),
        SizedBox(width: 10),
        actionButton("STAND", Colors.orange, () {
          gc.stand();
          if (gc.state.phase == "gameOver") {
            _resolveAllChips(gc.state, cc, sc);
          }
        }),
      ];
      // show split button if eligible and player has enough chips
      if (gs.canSplit && cc.state.chips >= gs.bets[0]) {
        buttons.add(SizedBox(width: 10));
        buttons.add(actionButton("SPLIT", Colors.purple, () {
          sc.playChip();
          // deduct extra bet from chips, then split the hand
          cc.placeBet(gs.bets[0]);
          gc.split();
          if (gc.state.phase == "gameOver") {
            _resolveAllChips(gc.state, cc, sc);
          }
        }));
      }
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: buttons,
      );
    }
    if (gs.phase == "gameOver") {
      return ElevatedButton(
        onPressed: () { gc.newHand(); },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.amber,
          padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
        ),
        child: Text("NEW HAND",
          style: TextStyle(fontSize: 22, color: Colors.black,
            fontWeight: FontWeight.bold)),
      );
    }
    return SizedBox.shrink();
  }

  // build the bet amount selection buttons
  Widget buildBetButtons(GameState gs, GameCubit gc, ChipsCubit cc, SoundCubit sc) {
    // edge case: out of chips
    if (cc.state.chips <= 0) {
      return Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(width: 2, color: Colors.red),
            ),
            child: Text("You're out of chips!",
              style: TextStyle(fontSize: 18, color: Colors.red,
                fontWeight: FontWeight.bold)),
          ),
          SizedBox(height: 15),
          ElevatedButton(
            onPressed: () { cc.resetChips(); },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
            ),
            child: Text("Get \$1000",
              style: TextStyle(fontSize: 20, color: Colors.white,
                fontWeight: FontWeight.bold)),
          ),
        ],
      );
    }

    List<int> amounts = [10, 25, 50, 100];
    List<Widget> buttons = [];
    for (int i = 0; i < amounts.length; i++) {
      int amt = amounts[i];
      buttons.add(Padding(
        padding: EdgeInsets.symmetric(horizontal: 5),
        child: ElevatedButton(
          onPressed: cc.state.chips >= amt
              ? () {
                  sc.playChip();
                  cc.placeBet(amt);
                  gc.placeBet(amt);
                  // check for blackjack right away
                  if (gc.state.phase == "gameOver") {
                    _resolveAllChips(gc.state, cc, sc);
                  }
                }
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.amber,
            padding: EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          ),
          child: Text("\$$amt",
            style: TextStyle(fontSize: 18, color: Colors.black,
              fontWeight: FontWeight.bold)),
        ),
      ));
    }
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: buttons);
  }

  // a styled action button
  Widget actionButton(String label, Color color, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: EdgeInsets.symmetric(horizontal: 25, vertical: 15),
      ),
      child: Text(label,
        style: TextStyle(fontSize: 18, color: Colors.white,
          fontWeight: FontWeight.bold)),
    );
  }

  // resolve chip changes for all hands when game is over
  void _resolveAllChips(GameState gs, ChipsCubit cc, SoundCubit sc) {
    bool anyWin = false;
    for (int i = 0; i < gs.playerHands.length; i++) {
      String result = gs.results[i];
      int bet = gs.bets[i];
      if (result == "Blackjack") { cc.blackjack(bet); anyWin = true; }
      else if (result == "Win") { cc.win(bet); anyWin = true; }
      else if (result == "Push") { cc.push(bet); }
      else { cc.lose(); } // Bust or Lose
    }
    if (anyWin) sc.playWin(); else sc.playLose();
  }
}
