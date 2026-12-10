import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ai_meeting_app/blocs/meetings_cubit.dart';
import 'package:ai_meeting_app/blocs/settings_cubit.dart';
import 'package:ai_meeting_app/core/theme/app_theme.dart';
import 'package:ai_meeting_app/services/auth_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _pickOption({
    required BuildContext context,
    required String title,
    required List<String> options,
    required String current,
    required ValueChanged<String> onSelected,
  }) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
            ...options.map(
              (opt) => ListTile(
                title: Text(opt),
                trailing: opt == current
                    ? const Icon(Icons.check_rounded, color: AppColors.blue)
                    : null,
                onTap: () => Navigator.pop(ctx, opt),
              ),
            ),
          ],
        ),
      ),
    );
    if (picked != null && picked != current) {
      onSelected(picked);
    }
  }

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account?'),
        content: const Text(
          'This will permanently delete your account, all meetings, summaries, and tasks. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (ok == true && context.mounted) {
      await context.read<SettingsCubit>().deleteAccount();
      await AuthService().signOut();
      if (context.mounted) {
        context.read<MeetingsCubit>().reset();
        context.goNamed('login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          final s = state.settings;
          final cubit = context.read<SettingsCubit>();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const _SectionLabel('APPEARANCE'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.wb_sunny_outlined, color: AppColors.orange),
                      title: const Text('Theme'),
                      trailing: Text(s.theme, style: const TextStyle(color: AppColors.mutedLight)),
                      onTap: () => _pickOption(
                        context: context,
                        title: 'Select Theme',
                        options: const ['system', 'light', 'dark'],
                        current: s.theme,
                        onSelected: (v) => cubit.updateSettings(theme: v),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.language, color: AppColors.blue),
                      title: const Text('Language'),
                      trailing: Text(s.language, style: const TextStyle(color: AppColors.mutedLight)),
                      onTap: () => _pickOption(
                        context: context,
                        title: 'Select Language',
                        options: const ['English', 'Spanish', 'French', 'German', 'Urdu'],
                        current: s.language,
                        onSelected: (v) => cubit.updateSettings(language: v),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const _SectionLabel('AI CONFIGURATION (GEMINI)'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.memory_rounded, color: AppColors.purple),
                      title: const Text('AI Model'),
                      trailing: Text(s.aiModel, style: const TextStyle(color: AppColors.mutedLight)),
                      onTap: () => _pickOption(
                        context: context,
                        title: 'Select Gemini Model',
                        options: const [
                          'gemini-3.5-flash-lite',
                          'gemini-3.5-flash',
                          'gemini-3.5-pro',
                        ],
                        current: s.aiModel,
                        onSelected: (v) => cubit.updateSettings(aiModel: v),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.chat_bubble_outline, color: AppColors.green),
                      title: const Text('Summary Style'),
                      trailing: Text(s.summaryStyle, style: const TextStyle(color: AppColors.mutedLight)),
                      onTap: () => _pickOption(
                        context: context,
                        title: 'Summary Style',
                        options: const ['concise', 'detailed', 'executive'],
                        current: s.summaryStyle,
                        onSelected: (v) => cubit.updateSettings(summaryStyle: v),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.layers_outlined, color: AppColors.blue),
                      title: const Text('Output Format'),
                      trailing: Text(s.outputFormat, style: const TextStyle(color: AppColors.mutedLight)),
                      onTap: () => _pickOption(
                        context: context,
                        title: 'Output Format',
                        options: const ['structured', 'bullets'],
                        current: s.outputFormat,
                        onSelected: (v) => cubit.updateSettings(outputFormat: v),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const _SectionLabel('ACCOUNT'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.delete_outline, color: AppColors.red),
                      title: const Text(
                        'Delete Account',
                        style: TextStyle(color: AppColors.red, fontWeight: FontWeight.w600),
                      ),
                      onTap: () => _confirmDeleteAccount(context),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
          color: AppColors.mutedLight,
        ),
      ),
    );
  }
}
