import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ai_meeting_app/core/network/api_client.dart';
import 'package:ai_meeting_app/core/theme/app_theme.dart';

class SuccessScreen extends StatefulWidget {
  final String type; // 'saved' | 'updated'
  const SuccessScreen({super.key, this.type = 'saved'});

  @override
  State<SuccessScreen> createState() => _SuccessScreenState();
}

class _SuccessScreenState extends State<SuccessScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 3), _done);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _done() {
    if (!mounted) return;
    context.goNamed('home');
  }

  @override
  Widget build(BuildContext context) {
    final isSaved = widget.type == 'saved';
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 108,
                height: 108,
                decoration: BoxDecoration(
                  color: isSaved ? AppColors.greenLight : AppColors.blueLight,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Icon(
                  Icons.check_circle_outline_rounded,
                  size: 52,
                  color: isSaved ? AppColors.green : AppColors.blue,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                isSaved ? 'Meeting Saved!' : 'Profile Updated!',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Text(
                isSaved
                    ? 'Your meeting and AI summary have been saved to your history.'
                    : 'Your profile information has been saved successfully.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.mutedLight, height: 1.5),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _done,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Text(isSaved ? 'Go to Dashboard' : 'Back to Home'),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Redirecting automatically in 3s...',
                style: TextStyle(fontSize: 12, color: AppColors.mutedLight),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ErrorStateView extends StatelessWidget {
  final ApiException error;
  final VoidCallback onRetry;
  final VoidCallback? onBack;

  const ErrorStateView({
    super.key,
    required this.error,
    required this.onRetry,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final isNetwork = error.type == ApiErrorType.network;
    final isAi = error.type == ApiErrorType.aiApi;

    final icon = isNetwork
        ? Icons.wifi_off_rounded
        : isAi
            ? Icons.warning_amber_rounded
            : Icons.dns_rounded;
    final color = isAi ? AppColors.orange : AppColors.red;
    final bg = isAi ? AppColors.orangeLight : AppColors.redLight;
    final title = isNetwork
        ? 'No Internet Connection'
        : isAi
            ? 'AI Service Error'
            : 'Server Error';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(26),
              ),
              child: Icon(icon, size: 44, color: color),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              error.message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.mutedLight, height: 1.5),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ),
            if (onBack != null) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: onBack,
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Go Back'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
