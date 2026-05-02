// main.dart
// Bryan Ramirez-Gonzalez
// Final Project - Blackjack - TAC 368

import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:hydrated_bloc/hydrated_bloc.dart";
import "package:path_provider/path_provider.dart";

import "chips_state.dart";
import "menu_page.dart";
import "sound_state.dart";

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: HydratedStorageDirectory(
      (await getApplicationDocumentsDirectory()).path,
    ),
  );
  runApp(BlackjackApp());
}

class BlackjackApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Blackjack",
      home: BlocProvider<ChipsCubit>(
        create: (context) => ChipsCubit(),
        child: BlocProvider<SoundCubit>(
          create: (context) => SoundCubit(),
          child: BlocBuilder<ChipsCubit, ChipsState>(
            builder: (context, state) => MenuPage(),
          ),
        ),
      ),
    );
  }
}
