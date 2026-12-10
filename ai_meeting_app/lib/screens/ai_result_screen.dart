import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ai_meeting_app/blocs/meetings_cubit.dart';
import 'package:ai_meeting_app/core/theme/app_theme.dart';
import 'package:ai_meeting_app/core/widgets/common_widgets.dart';
import 'package:ai_meeting_app/models/meeting_model.dart';

class AiResultScreen extends StatefulWidget {
  final MeetingModel meeting;
  const AiResultScreen({super.key, required this.meeting});

  @override
  State<AiResultScreen> createState() => _AiResultScreenState();
}

class _AiResultScreenState extends State<AiResultScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late MeetingModel _meeting;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _meeting = widget.meeting;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _copySummary() {
    Clipboard.setData(ClipboardData(text: _meeting.aiSummary ?? ''));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Summary copied to clipboard')),
    );
  }

  Future<void> _toggleTask(ActionItemModel item) async {
    final nextDone = !item.isDone;
    setState(() {
      _meeting = _meeting.copyWith(
        actionItems: _meeting.actionItems
            .map((t) => t.id == item.id ? t.copyWith(isDone: nextDone) : t)
            .toList(),
      );
    });
    await context.read<MeetingsCubit>().toggleTask(_meeting.id, item.id, nextDone);
  }

  @override
  Widget build(BuildContext context) {
    final doneCount = _meeting.actionItems.where((t) => t.isDone).length;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _meeting.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            Text(
              '${_meeting.meetingDate}${_meeting.duration != null ? ' · ${_meeting.duration}' : ''}',
              style: const TextStyle(fontSize: 12, color: AppColors.mutedLight),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _copySummary,
            icon: const Icon(Icons.copy_rounded, size: 20),
            tooltip: 'Copy summary',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.blue,
          indicatorColor: AppColors.blue,
          tabs: const [
            Tab(text: 'Summary'),
            Tab(text: 'Tasks'),
            Tab(text: 'Deadlines'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Summary Tab
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            children: [
              Wrap(
                spacing: 8,
                children: [
                  const AppChip(
                    label: 'AI Generated',
                    bgColor: AppColors.purpleLight,
                    textColor: AppColors.purple,
                  ),
                  AppChip(
                    label: '${_meeting.actionItems.length} tasks',
                    bgColor: AppColors.orangeLight,
                    textColor: AppColors.orange,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.blueFaint,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.blueLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.smart_toy_rounded, size: 16, color: AppColors.blue),
                        const SizedBox(width: 6),
                        const Text(
                          'AI SUMMARY',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.blue,
                          ),
                        ),
                        const Spacer(),
                        InkWell(
                          onTap: _copySummary,
                          child: const Icon(Icons.copy_rounded, size: 16, color: AppColors.mutedLight),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _meeting.aiSummary ?? 'No summary available.',
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: AppColors.textLight,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'KEY DISCUSSION POINTS',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.mutedLight,
                ),
              ),
              const SizedBox(height: 10),
              ...List.generate(_meeting.keyPoints.length, (index) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: AppColors.purpleLight,
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.purple,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _meeting.keyPoints[index],
                          style: const TextStyle(fontSize: 13.5, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),

          // Tasks Tab
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'ACTION ITEMS',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.mutedLight,
                    ),
                  ),
                  Text(
                    '$doneCount/${_meeting.actionItems.length} done',
                    style: const TextStyle(fontSize: 12, color: AppColors.mutedLight),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_meeting.actionItems.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(child: Text('No action items extracted.')),
                ),
              ..._meeting.actionItems.map((item) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: item.isDone
                          ? AppColors.green.withValues(alpha: 0.4)
                          : AppColors.borderLight,
                    ),
                  ),
                  child: CheckboxListTile(
                    value: item.isDone,
                    activeColor: AppColors.green,
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: (_) => _toggleTask(item),
                    title: Text(
                      item.text,
                      style: TextStyle(
                        fontSize: 14,
                        decoration: item.isDone ? TextDecoration.lineThrough : null,
                        color: item.isDone ? AppColors.mutedLight : null,
                      ),
                    ),
                    subtitle: Text('Owner: ${item.owner}'),
                  ),
                );
              }),
            ],
          ),

          // Deadlines Tab
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            children: [
              const Text(
                'DEADLINES',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.mutedLight,
                ),
              ),
              const SizedBox(height: 10),
              if (_meeting.deadlines.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(child: Text('No explicit deadlines mentioned.')),
                ),
              ..._meeting.deadlines.map((d) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.orangeLight,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.event_rounded, color: AppColors.orange),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          d,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            border: const Border(top: BorderSide(color: AppColors.borderLight)),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    context.pushReplacementNamed('ai_processing', extra: _meeting);
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Regenerate'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.pushReplacementNamed(
                      'success',
                      extra: 'saved',
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.blue,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: const Text('Save'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
