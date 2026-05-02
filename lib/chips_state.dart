// chips_state.dart
// Bryan Ramirez-Gonzalez
// Final Project - Blackjack - TAC 368
// Persistent chip balance using HydratedCubit

import "package:hydrated_bloc/hydrated_bloc.dart";

class ChipsState {
  int chips;
  int handsPlayed;
  int handsWon;

  ChipsState(this.chips, this.handsPlayed, this.handsWon);

  Map<String, dynamic> toMap() {
    return {
      'chips': chips,
      'handsPlayed': handsPlayed,
      'handsWon': handsWon,
    };
  }

  factory ChipsState.fromMap(Map<String, dynamic> map) {
    return ChipsState(
      map['chips'] as int,
      map['handsPlayed'] as int,
      map['handsWon'] as int,
    );
  }
}

// Cubit - manages chip balance, persists between app restarts
class ChipsCubit extends HydratedCubit<ChipsState> {
  ChipsCubit() : super(ChipsState(1000, 0, 0)); // start with 1000 chips

  // subtract a bet amount when placing a bet
  void placeBet(int amount) {
    emit(ChipsState(state.chips - amount, state.handsPlayed, state.handsWon));
  }

  // payout for winning a hand
  void win(int bet) {
    emit(ChipsState(state.chips + (bet * 2),
        state.handsPlayed + 1, state.handsWon + 1));
  }

  // payout for blackjack (3:2)
  void blackjack(int bet) {
    int payout = bet + (bet * 3 ~/ 2);
    emit(ChipsState(state.chips + payout,
        state.handsPlayed + 1, state.handsWon + 1));
  }

  // push (tie) - return the bet
  void push(int bet) {
    emit(ChipsState(state.chips + bet,
        state.handsPlayed + 1, state.handsWon));
  }

  // lose - bet is already gone, just track hand
  void lose() {
    emit(ChipsState(state.chips,
        state.handsPlayed + 1, state.handsWon));
  }

  // reset chips to starting amount
  void resetChips() {
    emit(ChipsState(1000, 0, 0));
  }

  @override
  ChipsState fromJson(Map<String, dynamic> map) {
    return ChipsState.fromMap(map);
  }

  @override
  Map<String, dynamic> toJson(ChipsState state) {
    return state.toMap();
  }
}
