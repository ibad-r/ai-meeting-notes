import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ai_meeting_app/blocs/meetings_cubit.dart';
import 'package:ai_meeting_app/blocs/settings_cubit.dart';
import 'package:ai_meeting_app/core/network/api_client.dart';
import 'package:ai_meeting_app/core/theme/app_theme.dart';
import 'package:ai_meeting_app/models/meeting_model.dart';
import 'package:ai_meeting_app/screens/feedback_screens.dart';

class AiProcessingScreen extends StatefulWidget {
  final MeetingModel meeting;
  const AiProcessingScreen({super.key, required this.meeting});

  @override
  State<AiProcessingScreen> createState() => _AiProcessingScreenState();
}

class _AiProcessingScreenState extends State<AiProcessingScreen> {
  static const _steps = [
    'Generating Summary',
    'Finding Action Items',
    'Extracting Deadlines',
    'Almost Done',
  ];

  int _activeStep = 0;
  Timer? _timer;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    _startProcessing();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _startProcessing() async {
    setState(() {
      _activeStep = 0;
      _error = null;
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 900), (timer) {
      if (!mounted) return;
      if (_activeStep < _steps.length - 1) {
        setState(() => _activeStep += 1);
      }
    });

    try {
      final result = await context
          .read<MeetingsCubit>()
          .generateAi(widget.meeting.id);
      _timer?.cancel();
      if (!mounted) return;
      setState(() => _activeStep = _steps.length);
      await Future.delayed(const Duration(milliseconds: 350));
      if (!mounted) return;
      context.pushReplacementNamed('ai_result', extra: result);
    } on ApiException catch (e) {
      _timer?.cancel();
      if (mounted) setState(() => _error = e);
    } catch (e) {
      _timer?.cancel();
      if (mounted) setState(() => _error = ApiClient.mapDioError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Scaffold(
        body: ErrorStateView(
          error: _error!,
          onRetry: _startProcessing,
          onBack: () => context.pop(),
        ),
      );
    }

    final model = context.watch<SettingsCubit>().state.settings.aiModel;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.blue.withValues(alpha: 0.3),
                      blurRadius: 28,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.smart_toy_rounded,
                  size: 42,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'AI is thinking...',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                'Analyzing your meeting notes with $model',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.mutedLight),
              ),
              const SizedBox(height: 30),
              ...List.generate(_steps.length, (index) {
                final isDone = index < _activeStep;
                final isActive = index == _activeStep;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDone
                        ? AppColors.greenLight
                        : isActive
                            ? AppColors.blueLight
                            : Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDone
                          ? AppColors.green.withValues(alpha: 0.35)
                          : isActive
                              ? AppColors.blue.withValues(alpha: 0.35)
                              : AppColors.borderLight,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: isDone
                              ? AppColors.green
                              : isActive
                                  ? AppColors.blue
                                  : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: isDone
                            ? const Icon(Icons.check, size: 16, color: Colors.white)
                            : isActive
                                ? const Padding(
                                    padding: EdgeInsets.all(6),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.circle, size: 8, color: Colors.grey),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _steps[index],
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: isDone
                                ? AppColors.greenDark
                                : isActive
                                    ? AppColors.blue
                                    : AppColors.mutedLight,
                          ),
                        ),
                      ),
                      if (isDone)
                        const Text(
                          'Done',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.greenDark,
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
