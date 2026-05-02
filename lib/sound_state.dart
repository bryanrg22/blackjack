// sound_state.dart
// Bryan Ramirez-Gonzalez
// Final Project - Blackjack - TAC 368
// Sound effects for the game (based on Lab 21 SoundCubit pattern)

import "package:just_audio/just_audio.dart";
import "package:flutter_bloc/flutter_bloc.dart";

class SoundState {
  AudioPlayer player;

  SoundState({required this.player});

  SoundState.init() : player = AudioPlayer();

  void dispose() {
    player.dispose();
  }
}

class SoundCubit extends Cubit<SoundState> {
  SoundCubit() : super(SoundState.init());

  // play a sound effect from an asset path
  Future<void> play(String assetPath) async {
    try {
      await state.player.setAsset(assetPath);
      state.player.play();
    } catch (e) {
      print("error playing $assetPath: $e");
    }
  }

  // shorthand methods
  void playCardFlip() { play("assets/sounds/card_flip.wav"); }
  void playChip() { play("assets/sounds/chip.wav"); }
  void playWin() { play("assets/sounds/win.mp3"); }
  void playLose() { play("assets/sounds/lose.wav"); }
}
