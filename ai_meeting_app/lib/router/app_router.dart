import 'package:go_router/go_router.dart';
import 'package:ai_meeting_app/models/meeting_model.dart';
import 'package:ai_meeting_app/screens/ai_processing_screen.dart';
import 'package:ai_meeting_app/screens/ai_result_screen.dart';
import 'package:ai_meeting_app/screens/create_meeting_screen.dart';
import 'package:ai_meeting_app/screens/feedback_screens.dart';
import 'package:ai_meeting_app/screens/forgot_password_screen.dart';
import 'package:ai_meeting_app/screens/home_screen.dart';
import 'package:ai_meeting_app/screens/login_screen.dart';
import 'package:ai_meeting_app/screens/meeting_detail_screen.dart';
import 'package:ai_meeting_app/screens/onboarding_screen.dart';
import 'package:ai_meeting_app/screens/register_screen.dart';
import 'package:ai_meeting_app/screens/settings_screen.dart';
import 'package:ai_meeting_app/screens/splash_screen.dart';

final GoRouter router = GoRouter(
  initialLocation: '/splash',
  debugLogDiagnostics: true,
  routes: [
    GoRoute(
      path: '/splash',
      name: 'splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      name: 'onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      name: 'register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/forgot',
      name: 'forgot',
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: '/home',
      name: 'home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/create-meeting',
      name: 'create_meeting',
      builder: (context, state) => const CreateMeetingScreen(),
    ),
    GoRoute(
      path: '/ai-processing',
      name: 'ai_processing',
      builder: (context, state) {
        final meeting = state.extra as MeetingModel;
        return AiProcessingScreen(meeting: meeting);
      },
    ),
    GoRoute(
      path: '/ai-result',
      name: 'ai_result',
      builder: (context, state) {
        final meeting = state.extra as MeetingModel;
        return AiResultScreen(meeting: meeting);
      },
    ),
    GoRoute(
      path: '/meeting-detail',
      name: 'meeting_detail',
      builder: (context, state) {
        final meeting = state.extra as MeetingModel;
        return MeetingDetailScreen(meeting: meeting);
      },
    ),
    GoRoute(
      path: '/settings',
      name: 'settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/success',
      name: 'success',
      builder: (context, state) {
        final type = (state.extra as String?) ?? 'saved';
        return SuccessScreen(type: type);
      },
    ),
  ],
);
