import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ai_meeting_app/blocs/meetings_cubit.dart';
import 'package:ai_meeting_app/core/theme/app_theme.dart';
import 'package:ai_meeting_app/models/meeting_model.dart';

class MeetingDetailScreen extends StatefulWidget {
  final MeetingModel meeting;
  const MeetingDetailScreen({super.key, required this.meeting});

  @override
  State<MeetingDetailScreen> createState() => _MeetingDetailScreenState();
}

class _MeetingDetailScreenState extends State<MeetingDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(MeetingModel meeting) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Delete meeting?',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              '"${meeting.title}" and all its AI summaries will be permanently deleted. This cannot be undone.',
              style: const TextStyle(color: AppColors.mutedLight, height: 1.4),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.red,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Delete'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<MeetingsCubit>().deleteMeeting(meeting.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Meeting deleted')),
        );
        context.pop();
      }
    }
  }

  void _copyAll(MeetingModel m) {
    final buffer = StringBuffer()
      ..writeln(m.title)
      ..writeln('Date: ${m.meetingDate}')
      ..writeln();
    if (m.aiSummary != null && m.aiSummary!.isNotEmpty) {
      buffer.writeln('Summary:\n${m.aiSummary}\n');
    }
    if (m.actionItems.isNotEmpty) {
      buffer.writeln('Action Items:');
      for (final t in m.actionItems) {
        buffer.writeln('- [${t.isDone ? 'x' : ' '}] ${t.text} (${t.owner})');
      }
    }
    Clipboard.setData(ClipboardData(text: buffer.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Meeting summary copied to clipboard')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final meetings = context.watch<MeetingsCubit>().state.meetings;
    final meeting = meetings.firstWhere(
      (m) => m.id == widget.meeting.id,
      orElse: () => widget.meeting,
    );

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              meeting.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            Text(
              '${meeting.meetingDate} · ${meeting.participants.length} participants',
              style: const TextStyle(fontSize: 12, color: AppColors.mutedLight),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, size: 20),
            onPressed: () => _copyAll(meeting),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.red),
            onPressed: () => _confirmDelete(meeting),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.blue,
          indicatorColor: AppColors.blue,
          tabs: const [
            Tab(text: 'Summary'),
            Tab(text: 'Notes'),
            Tab(text: 'Tasks'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Summary Tab
          if (meeting.aiSummary != null && meeting.aiSummary!.isNotEmpty)
            ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.blueFaint,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.blueLight),
                  ),
                  child: Text(
                    meeting.aiSummary!,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: AppColors.textLight,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ...List.generate(meeting.keyPoints.length, (i) {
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
                            '${i + 1}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.purple,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(meeting.keyPoints[i])),
                      ],
                    ),
                  );
                }),
                if (meeting.deadlines.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'DEADLINES',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.mutedLight,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...meeting.deadlines.map(
                    (d) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.orangeLight,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.event_rounded, size: 18, color: AppColors.orange),
                          const SizedBox(width: 10),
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
                    ),
                  ),
                ],
              ],
            )
          else
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppColors.purpleLight,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      size: 30,
                      color: AppColors.purple,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'No AI summary yet',
                    style: TextStyle(color: AppColors.mutedLight),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      context.pushNamed('ai_processing', extra: meeting);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.purpleLight,
                      foregroundColor: AppColors.purple,
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                    label: const Text('Generate Summary'),
                  ),
                ],
              ),
            ),

          // Raw Notes Tab
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Text(
                meeting.rawNotes,
                style: const TextStyle(fontSize: 14, height: 1.6),
              ),
            ),
          ),

          // Tasks Tab
          meeting.actionItems.isEmpty
              ? const Center(
                  child: Text(
                    'No action items extracted',
                    style: TextStyle(color: AppColors.mutedLight),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: meeting.actionItems.length,
                  itemBuilder: (context, i) {
                    final item = meeting.actionItems[i];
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
                        onChanged: (val) {
                          context.read<MeetingsCubit>().toggleTask(
                                meeting.id,
                                item.id,
                                val ?? !item.isDone,
                              );
                        },
                        title: Text(
                          item.text,
                          style: TextStyle(
                            decoration: item.isDone ? TextDecoration.lineThrough : null,
                            color: item.isDone ? AppColors.mutedLight : null,
                          ),
                        ),
                        subtitle: Text(item.owner),
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }
}
