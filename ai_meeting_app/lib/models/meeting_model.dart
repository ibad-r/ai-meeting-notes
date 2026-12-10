class ActionItemModel {
  final int id;
  final int meetingId;
  final String text;
  final String owner;
  final bool isDone;

  const ActionItemModel({
    required this.id,
    required this.meetingId,
    required this.text,
    required this.owner,
    required this.isDone,
  });

  factory ActionItemModel.fromJson(Map<String, dynamic> json) {
    return ActionItemModel(
      id: (json['id'] as num).toInt(),
      meetingId: (json['meetingId'] as num? ?? json['meeting_id'] as num? ?? 0).toInt(),
      text: (json['text'] as String?) ?? '',
      owner: (json['owner'] as String?) ?? 'Unassigned',
      isDone: (json['isDone'] as bool?) ?? (json['is_done'] as bool?) ?? false,
    );
  }

  ActionItemModel copyWith({bool? isDone, String? text, String? owner}) {
    return ActionItemModel(
      id: id,
      meetingId: meetingId,
      text: text ?? this.text,
      owner: owner ?? this.owner,
      isDone: isDone ?? this.isDone,
    );
  }
}

class MeetingModel {
  final int id;
  final String title;
  final String meetingDate;
  final String? meetingTime;
  final String? duration;
  final List<String> participants;
  final String rawNotes;
  final String? aiSummary;
  final List<String> keyPoints;
  final List<String> deadlines;
  final bool hasAi;
  final String status;
  final List<ActionItemModel> actionItems;

  const MeetingModel({
    required this.id,
    required this.title,
    required this.meetingDate,
    this.meetingTime,
    this.duration,
    required this.participants,
    required this.rawNotes,
    this.aiSummary,
    required this.keyPoints,
    required this.deadlines,
    required this.hasAi,
    required this.status,
    required this.actionItems,
  });

  int get pendingTasksCount => actionItems.where((t) => !t.isDone).length;

  factory MeetingModel.fromJson(Map<String, dynamic> json) {
    List<String> parseStringList(dynamic raw) {
      if (raw is List) {
        return raw.map((e) => e.toString()).toList();
      }
      return const [];
    }

    final rawTasks = json['actionItems'] ?? json['action_items'];
    final tasks = rawTasks is List
        ? rawTasks
            .whereType<Map<String, dynamic>>()
            .map(ActionItemModel.fromJson)
            .toList()
        : <ActionItemModel>[];

    return MeetingModel(
      id: (json['id'] as num).toInt(),
      title: (json['title'] as String?) ?? 'Untitled Meeting',
      meetingDate: (json['meetingDate'] as String?) ??
          (json['meeting_date'] as String?) ??
          '',
      meetingTime: (json['meetingTime'] as String?) ??
          (json['meeting_time'] as String?),
      duration: json['duration'] as String?,
      participants: parseStringList(json['participants']),
      rawNotes:
          (json['rawNotes'] as String?) ?? (json['raw_notes'] as String?) ?? '',
      aiSummary:
          (json['aiSummary'] as String?) ?? (json['ai_summary'] as String?),
      keyPoints: parseStringList(json['keyPoints'] ?? json['key_points']),
      deadlines: parseStringList(json['deadlines']),
      hasAi: (json['hasAi'] as bool?) ?? (json['has_ai'] as bool?) ?? false,
      status: (json['status'] as String?) ?? 'draft',
      actionItems: tasks,
    );
  }

  MeetingModel copyWith({
    String? title,
    String? meetingDate,
    String? duration,
    List<String>? participants,
    String? rawNotes,
    String? aiSummary,
    List<String>? keyPoints,
    List<String>? deadlines,
    bool? hasAi,
    String? status,
    List<ActionItemModel>? actionItems,
  }) {
    return MeetingModel(
      id: id,
      title: title ?? this.title,
      meetingDate: meetingDate ?? this.meetingDate,
      meetingTime: meetingTime,
      duration: duration ?? this.duration,
      participants: participants ?? this.participants,
      rawNotes: rawNotes ?? this.rawNotes,
      aiSummary: aiSummary ?? this.aiSummary,
      keyPoints: keyPoints ?? this.keyPoints,
      deadlines: deadlines ?? this.deadlines,
      hasAi: hasAi ?? this.hasAi,
      status: status ?? this.status,
      actionItems: actionItems ?? this.actionItems,
    );
  }
}

class DashboardStatsModel {
  final int totalMeetings;
  final int aiSummaries;
  final int pendingTasks;
  final int thisWeek;

  const DashboardStatsModel({
    this.totalMeetings = 0,
    this.aiSummaries = 0,
    this.pendingTasks = 0,
    this.thisWeek = 0,
  });

  factory DashboardStatsModel.fromJson(Map<String, dynamic> json) {
    return DashboardStatsModel(
      totalMeetings: (json['totalMeetings'] as num? ?? 0).toInt(),
      aiSummaries: (json['aiSummaries'] as num? ?? 0).toInt(),
      pendingTasks: (json['pendingTasks'] as num? ?? 0).toInt(),
      thisWeek: (json['thisWeek'] as num? ?? 0).toInt(),
    );
  }
}
