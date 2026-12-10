import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ai_meeting_app/blocs/meetings_cubit.dart';
import 'package:ai_meeting_app/blocs/settings_cubit.dart';
import 'package:ai_meeting_app/core/theme/app_theme.dart';
import 'package:ai_meeting_app/core/widgets/common_widgets.dart';
import 'package:ai_meeting_app/screens/feedback_screens.dart';
import 'package:ai_meeting_app/services/auth_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tabIndex = 0; // 0 = Home, 1 = Meetings, 2 = Profile
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<MeetingsCubit>().loadDashboard();
      context.read<SettingsCubit>().loadProfileAndSettings();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _signOut() async {
    await AuthService().signOut();
    if (!mounted) return;
    context.read<MeetingsCubit>().reset();
    context.read<SettingsCubit>().reset();
    context.goNamed('login');
  }

  Future<void> _showEditProfileDialog(String currentName) async {
    final controller = TextEditingController(text: currentName);
    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profile'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Full Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (saved != null && saved.isNotEmpty && mounted) {
      await context.read<SettingsCubit>().updateProfileName(saved);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _tabIndex,
          children: [
            _buildDashboardTab(),
            _buildHistoryTab(),
            _buildProfileTab(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // ==================== TAB 0: DASHBOARD ====================
  Widget _buildDashboardTab() {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    final profile = context.watch<SettingsCubit>().state.profile;
    final displayName = profile?.name.isNotEmpty == true
        ? profile!.name
        : (firebaseUser?.displayName?.trim().isNotEmpty == true
            ? firebaseUser!.displayName!.trim()
            : 'there');
    final initials = profile?.initials ??
        (displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U');

    return BlocBuilder<MeetingsCubit, MeetingsState>(
      builder: (context, state) {
        if (state.isLoading && state.meetings.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.error != null && state.meetings.isEmpty) {
          return ErrorStateView(
            error: state.error!,
            onRetry: () => context.read<MeetingsCubit>().loadDashboard(),
          );
        }

        final recent = state.meetings.take(3).toList();

        return RefreshIndicator(
          onRefresh: () => context.read<MeetingsCubit>().loadDashboard(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'WELCOME BACK',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                            color: AppColors.mutedLight,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => context.pushNamed('settings'),
                    icon: const Icon(Icons.settings_outlined),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: AppColors.brandGradient,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Center(
                      child: Text(
                        initials,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Search bar jumping to History tab
              TextField(
                readOnly: true,
                onTap: () => setState(() => _tabIndex = 1),
                decoration: InputDecoration(
                  hintText: 'Search meetings, summaries...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  filled: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.borderLight),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.borderLight),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // 2x2 KPI Grid
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.38,
                children: [
                  StatCard(
                    label: 'Total Meetings',
                    value: '${state.stats.totalMeetings}',
                    icon: Icons.description_outlined,
                    color: AppColors.blue,
                  ),
                  StatCard(
                    label: 'AI Summaries',
                    value: '${state.stats.aiSummaries}',
                    icon: Icons.auto_awesome_rounded,
                    color: AppColors.purple,
                  ),
                  StatCard(
                    label: 'Pending Tasks',
                    value: '${state.stats.pendingTasks}',
                    icon: Icons.check_box_outlined,
                    color: AppColors.orange,
                  ),
                  StatCard(
                    label: 'This Week',
                    value: '${state.stats.thisWeek}',
                    icon: Icons.calendar_today_outlined,
                    color: AppColors.green,
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // Quick Actions
              const Text(
                'QUICK ACTIONS',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.mutedLight,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _QuickActionCard(
                      label: 'New Meeting',
                      icon: Icons.add_rounded,
                      bgColor: AppColors.blueFaint,
                      borderColor: AppColors.blueLight,
                      accentColor: AppColors.blue,
                      onTap: () => context.pushNamed('create_meeting'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickActionCard(
                      label: 'All History',
                      icon: Icons.history_rounded,
                      bgColor: AppColors.purpleFaint,
                      borderColor: AppColors.purpleLight,
                      accentColor: AppColors.purple,
                      onTap: () => setState(() => _tabIndex = 1),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Recent Meetings
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'RECENT MEETINGS',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.mutedLight,
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _tabIndex = 1),
                    child: const Text('See all →'),
                  ),
                ],
              ),
              if (recent.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.note_add_outlined,
                        size: 36,
                        color: AppColors.blue,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'No meetings yet',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Tap + below to create your first AI-powered meeting note.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12.5, color: AppColors.mutedLight),
                      ),
                    ],
                  ),
                )
              else
                ...recent.map(
                  (m) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: MeetingCard(
                      meeting: m,
                      onTap: () => context.pushNamed('meeting_detail', extra: m),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  // ==================== TAB 1: MEETINGS HISTORY ====================
  Widget _buildHistoryTab() {
    return BlocBuilder<MeetingsCubit, MeetingsState>(
      builder: (context, state) {
        final cubit = context.read<MeetingsCubit>();
        final filtered = state.filteredMeetings;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Meetings',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: cubit.toggleSort,
                        icon: const Icon(Icons.sort_rounded, size: 16),
                        label: Text(state.sort == 'date' ? 'Newest' : 'A–Z'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _searchController,
                    onChanged: cubit.setSearch,
                    decoration: InputDecoration(
                      hintText: 'Search meetings...',
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      suffixIcon: state.searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                cubit.setSearch('');
                              },
                            )
                          : null,
                      filled: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppColors.borderLight),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppColors.borderLight),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _FilterChipButton(
                        label: 'All',
                        selected: state.filter == 'all',
                        onTap: () => cubit.setFilter('all'),
                      ),
                      const SizedBox(width: 8),
                      _FilterChipButton(
                        label: 'AI Only',
                        selected: state.filter == 'ai',
                        onTap: () => cubit.setFilter('ai'),
                      ),
                      const SizedBox(width: 8),
                      _FilterChipButton(
                        label: 'Has Tasks',
                        selected: state.filter == 'pending',
                        onTap: () => cubit.setFilter('pending'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: state.meetings.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 88,
                              height: 88,
                              decoration: BoxDecoration(
                                color: AppColors.blueLight,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: const Icon(
                                Icons.description_outlined,
                                size: 42,
                                color: AppColors.blue,
                              ),
                            ),
                            const SizedBox(height: 18),
                            const Text(
                              'No meetings yet',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Create your first meeting to start generating AI-powered summaries and action items.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppColors.mutedLight),
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton.icon(
                              onPressed: () => context.pushNamed('create_meeting'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.blue,
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(Icons.add_rounded),
                              label: const Text('Create First Meeting'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.search_off_rounded,
                                size: 42,
                                color: AppColors.mutedLight,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'No results found',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 10),
                              OutlinedButton(
                                onPressed: () {
                                  _searchController.clear();
                                  cubit.clearFilters();
                                },
                                child: const Text('Clear Filters'),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: cubit.loadDashboard,
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 10),
                            itemBuilder: (context, i) {
                              final m = filtered[i];
                              return MeetingCard(
                                meeting: m,
                                onTap: () =>
                                    context.pushNamed('meeting_detail', extra: m),
                              );
                            },
                          ),
                        ),
            ),
          ],
        );
      },
    );
  }

  // ==================== TAB 2: PROFILE ====================
  Widget _buildProfileTab() {
    final firebaseUser = FirebaseAuth.instance.currentUser;

    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, state) {
        final profile = state.profile;
        final name = profile?.name ?? firebaseUser?.displayName ?? 'MeetAI User';
        final email = profile?.email ?? firebaseUser?.email ?? '';
        final initials = profile?.initials ?? (name.isNotEmpty ? name[0].toUpperCase() : 'U');
        final isDark = state.settings.theme == 'dark';

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            const Text(
              'Profile',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      gradient: AppColors.brandGradient,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Center(
                      child: Text(
                        initials,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.mutedLight,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          children: [
                            AppChip(
                              label: (profile?.plan ?? 'free').toUpperCase(),
                              bgColor: AppColors.purpleLight,
                              textColor: AppColors.purple,
                            ),
                            const AppChip(
                              label: 'Verified',
                              bgColor: AppColors.greenLight,
                              textColor: AppColors.greenDark,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _showEditProfileDialog(name),
                    icon: const Icon(Icons.edit_outlined, color: AppColors.blue),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _MiniStat('${profile?.stats.totalMeetings ?? 0}', 'Meetings'),
                const SizedBox(width: 10),
                _MiniStat('${profile?.stats.aiSummaries ?? 0}', 'Summaries'),
                const SizedBox(width: 10),
                _MiniStat('${profile?.stats.tasksDone ?? 0}', 'Tasks Done'),
              ],
            ),
            const SizedBox(height: 20),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.notifications_outlined, color: AppColors.blue),
                    title: const Text('Notifications'),
                    value: state.settings.notificationsEnabled,
                    onChanged: (v) => context
                        .read<SettingsCubit>()
                        .updateSettings(notificationsEnabled: v),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: Icon(
                      isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                      color: AppColors.purple,
                    ),
                    title: const Text('Dark Mode'),
                    value: isDark,
                    onChanged: (v) => context
                        .read<SettingsCubit>()
                        .updateSettings(theme: v ? 'dark' : 'light'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.settings_outlined, color: AppColors.orange),
                    title: const Text('Settings & AI Configuration'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.pushNamed('settings'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.logout_rounded, color: AppColors.red),
                    title: const Text(
                      'Sign Out',
                      style: TextStyle(
                        color: AppColors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onTap: _signOut,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  // ==================== BOTTOM NAVIGATION ====================
  Widget _buildBottomNav() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      top: false,
      child: Container(
        height: 76,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : Colors.white,
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.borderDark : AppColors.borderLight,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavItem(
              icon: Icons.home_rounded,
              label: 'Home',
              active: _tabIndex == 0,
              onTap: () => setState(() => _tabIndex = 0),
            ),
            _NavItem(
              icon: Icons.description_outlined,
              label: 'Meetings',
              active: _tabIndex == 1,
              onTap: () => setState(() => _tabIndex = 1),
            ),
            GestureDetector(
              onTap: () => context.pushNamed('create_meeting'),
              child: Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.blue.withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
              ),
            ),
            _NavItem(
              icon: Icons.person_outline_rounded,
              label: 'Profile',
              active: _tabIndex == 2,
              onTap: () => setState(() => _tabIndex = 2),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color bgColor;
  final Color borderColor;
  final Color accentColor;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.label,
    required this.icon,
    required this.bgColor,
    required this.borderColor,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: accentColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.blue : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? Colors.transparent : AppColors.borderLight,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.mutedLight,
          ),
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String value;
  final String label;
  const _MiniStat(this.value, this.label);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 11.5, color: AppColors.mutedLight),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.blue : AppColors.mutedLight;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
