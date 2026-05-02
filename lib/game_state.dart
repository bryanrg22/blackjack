// game_state.dart
// Bryan Ramirez-Gonzalez
// Final Project - Blackjack - TAC 368
// Manages the deck, hands (with splitting support), and game flow

import "package:flutter_bloc/flutter_bloc.dart";

// represents a single playing card
class PlayingCard {
  String rank; // "A", "2", "3", ... "10", "J", "Q", "K"
  String suit; // "hearts", "diamonds", "clubs", "spades"

  PlayingCard(this.rank, this.suit);

  // value of the card for blackjack scoring
  int get value {
    if (rank == "A") return 11;
    if (["J", "Q", "K"].contains(rank)) return 10;
    return int.parse(rank);
  }
}

// holds all the game state
class GameState {
  List<PlayingCard> deck;
  List<List<PlayingCard>> playerHands; // 1 or 2 hands (after splitting)
  List<PlayingCard> dealerHand;
  List<int> bets; // bet for each hand
  List<String> results; // result per hand: "Win", "Lose", "Push", "Blackjack", "Bust", or "" (not yet decided)
  int activeHandIndex; // which hand is currently being played
  String phase; // "betting", "playing", "gameOver"
  bool dealerHidden;

  GameState(this.deck, this.playerHands, this.dealerHand, this.bets,
      this.results, this.activeHandIndex, this.phase, this.dealerHidden);

  // is this the very first action on a hand (only 2 cards) and ranks match?
  bool get canSplit {
    if (phase != "playing") return false;
    if (playerHands.length != 1) return false; // already split
    if (playerHands[0].length != 2) return false;
    return playerHands[0][0].rank == playerHands[0][1].rank;
  }
}

// Cubit - manages game state changes
class GameCubit extends Cubit<GameState> {
  GameCubit() : super(_initGame());

  // build a fresh shuffled deck and start in betting phase
  static GameState _initGame() {
    return GameState(_makeDeck(), [], [], [], [], 0, "betting", true);
  }

  // create a new shuffled deck of 52 cards
  static List<PlayingCard> _makeDeck() {
    List<PlayingCard> deck = [];
    List<String> suits = ["hearts", "diamonds", "clubs", "spades"];
    List<String> ranks = ["A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K"];
    for (int s = 0; s < suits.length; s++) {
      for (int r = 0; r < ranks.length; r++) {
        deck.add(PlayingCard(ranks[r], suits[s]));
      }
    }
    deck.shuffle();
    return deck;
  }

  // calculate the total value of a hand (handles aces correctly)
  static int handValue(List<PlayingCard> hand) {
    int total = 0;
    int aces = 0;
    for (int i = 0; i < hand.length; i++) {
      total += hand[i].value;
      if (hand[i].rank == "A") aces++;
    }
    while (total > 21 && aces > 0) {
      total -= 10;
      aces--;
    }
    return total;
  }

  // place a bet and start a new hand
  void placeBet(int amount) {
    if (state.phase != "betting") return;

    List<PlayingCard> deck = state.deck;
    if (deck.length < 15) {
      deck = _makeDeck();
    }

    List<PlayingCard> playerHand = [deck.removeLast(), deck.removeLast()];
    List<PlayingCard> dealerHand = [deck.removeLast(), deck.removeLast()];

    // check for blackjack on initial deal (single hand)
    if (handValue(playerHand) == 21) {
      emit(GameState(deck, [playerHand], dealerHand, [amount],
          ["Blackjack"], 0, "gameOver", false));
      return;
    }

    emit(GameState(deck, [playerHand], dealerHand, [amount],
        [""], 0, "playing", true));
  }

  // player draws another card on the active hand
  void hit() {
    if (state.phase != "playing") return;
    int active = state.activeHandIndex;

    List<PlayingCard> deck = List.from(state.deck);
    List<List<PlayingCard>> hands = _copyHands(state.playerHands);
    hands[active].add(deck.removeLast());

    List<String> results = List.from(state.results);

    if (handValue(hands[active]) > 21) {
      // bust on this hand - move to next hand or end
      results[active] = "Bust";
      _emitOrAdvance(deck, hands, results, active);
    } else {
      emit(GameState(deck, hands, state.dealerHand, state.bets,
          results, active, "playing", true));
    }
  }

  // player stops drawing on the active hand - move to next or dealer
  void stand() {
    if (state.phase != "playing") return;
    int active = state.activeHandIndex;

    // result stays "" (not bust, just stood) - dealer will determine win/lose
    _emitOrAdvance(List.from(state.deck), _copyHands(state.playerHands),
        List.from(state.results), active);
  }

  // split the active hand into two hands
  void split() {
    if (!state.canSplit) return;

    List<PlayingCard> deck = List.from(state.deck);
    List<List<PlayingCard>> hands = _copyHands(state.playerHands);

    // take the second card from the existing hand to start a new hand
    PlayingCard secondCard = hands[0].removeLast();
    List<PlayingCard> newHand = [secondCard];
    hands.add(newHand);

    // deal one new card to each split hand
    hands[0].add(deck.removeLast());
    hands[1].add(deck.removeLast());

    // duplicate the bet for the new hand
    List<int> bets = List.from(state.bets);
    bets.add(bets[0]);

    List<String> results = List.from(state.results);
    results.add("");

    // special rule: splitting Aces - each hand gets exactly 1 card, auto-stand both
    bool isAceSplit = (hands[0].length == 2 && hands[0][0].rank == "A");

    if (isAceSplit) {
      // both hands done, dealer plays
      _resolveDealerAndEmit(deck, hands, bets, results);
      return;
    }

    emit(GameState(deck, hands, state.dealerHand, bets,
        results, 0, "playing", true));
  }

  // helper: copy the hands list (deep copy of inner lists)
  List<List<PlayingCard>> _copyHands(List<List<PlayingCard>> hands) {
    List<List<PlayingCard>> copy = [];
    for (int i = 0; i < hands.length; i++) {
      copy.add(List.from(hands[i]));
    }
    return copy;
  }

  // either move to next hand or play dealer if all hands done
  void _emitOrAdvance(List<PlayingCard> deck,
      List<List<PlayingCard>> hands, List<String> results, int activeIndex) {
    int nextActive = activeIndex + 1;

    if (nextActive < hands.length) {
      // move to next hand
      emit(GameState(deck, hands, state.dealerHand, state.bets,
          results, nextActive, "playing", true));
    } else {
      // all hands played - dealer's turn
      _resolveDealerAndEmit(deck, hands, state.bets, results);
    }
  }

  // dealer plays and we determine each hand's result
  void _resolveDealerAndEmit(List<PlayingCard> deck,
      List<List<PlayingCard>> hands, List<int> bets, List<String> results) {
    List<PlayingCard> dealerHand = List.from(state.dealerHand);

    // check if any non-busted, non-blackjack hand exists (so dealer needs to play)
    bool anyAlive = false;
    for (int i = 0; i < hands.length; i++) {
      if (results[i] != "Bust") anyAlive = true;
    }

    if (anyAlive) {
      // dealer hits until 17 or higher
      while (handValue(dealerHand) < 17) {
        dealerHand.add(deck.removeLast());
      }
    }

    int dealerTotal = handValue(dealerHand);

    // determine result for each hand that hasn't been finalized
    for (int i = 0; i < hands.length; i++) {
      if (results[i] != "") continue; // already decided (Bust, Blackjack)
      int playerTotal = handValue(hands[i]);
      if (dealerTotal > 21) {
        results[i] = "Win";
      } else if (dealerTotal > playerTotal) {
        results[i] = "Lose";
      } else if (dealerTotal < playerTotal) {
        results[i] = "Win";
      } else {
        results[i] = "Push";
      }
    }

    emit(GameState(deck, hands, dealerHand, bets,
        results, hands.length - 1, "gameOver", false));
  }

  // start a new hand (back to betting phase)
  void newHand() {
    emit(GameState(state.deck, [], [], [], [], 0, "betting", true));
  }
}
