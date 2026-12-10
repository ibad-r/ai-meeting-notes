import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:ai_meeting_app/blocs/meetings_cubit.dart';
import 'package:ai_meeting_app/blocs/settings_cubit.dart';
import 'package:ai_meeting_app/core/theme/app_theme.dart';
import 'package:ai_meeting_app/firebase_options.dart';
import 'package:ai_meeting_app/router/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e, st) {
    debugPrint('Firebase.initializeApp error: $e\n$st');
  }

  // GoogleSignIn v7 is only supported on Android, iOS, macOS, and Web
  const webClientId =
      '826214288248-ghdto01k86tu2kefiqldtenl1ou09cto.apps.googleusercontent.com';

  if (kIsWeb) {
    try {
      await GoogleSignIn.instance.initialize(clientId: webClientId);
    } catch (e, st) {
      debugPrint('GoogleSignIn.initialize (web) error: $e\n$st');
    }
  } else if (defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS) {
    try {
      await GoogleSignIn.instance.initialize(serverClientId: webClientId);
    } catch (e, st) {
      debugPrint('GoogleSignIn.initialize error: $e\n$st');
    }
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => MeetingsCubit()),
        BlocProvider(create: (_) => SettingsCubit()),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, settingsState) {
          return MaterialApp.router(
            title: 'MeetAI',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: settingsState.settings.themeMode,
            routerConfig: router,
          );
        },
      ),
    );
  }
}
