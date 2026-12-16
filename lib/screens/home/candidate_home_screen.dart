import 'package:flutter/material.dart';

import '../../services/profile_service.dart';
import '../../widgets/notification_bell.dart';
import '../../widgets/role_shell.dart';
import '../../services/push_notification_service.dart';
import '../assessment/assessment_home_screen.dart';
import '../candidate/cv_insights_card.dart';
import '../candidate/cv_screen.dart';
import '../candidate/dashboard_score_screen.dart';
import '../candidate/profile_screen.dart';
import '../candidate/recommended_jobs_screen.dart';
import '../conversations_screen.dart';
import '../progress/progress_screen.dart';
import '../roadmap/roadmap_screen.dart';

/// Espace candidat : barre de navigation en bas + menu latéral.
class CandidateHomeScreen extends StatelessWidget {
  const CandidateHomeScreen({super.key});

  static Future<void> _openScore(BuildContext context) async {
    final profileId = await ProfileService().profileId();
    if (!context.mounted) return;
    await pushScreen(context, DashboardScoreScreen(profileId: profileId));
  }

  @override
  Widget build(BuildContext context) {
    return RoleShell(
      roleLabel: 'Candidat',
      roleIcon: Icons.person_outline,
      destinations: [
        NavDest(
          label: 'Accueil',
          icon: Icons.home_outlined,
          selectedIcon: Icons.home,
          builder: (c) => _CandidateDashboard(controller: c),
        ),
        NavDest(
          label: 'Offres',
          icon: Icons.work_outline,
          selectedIcon: Icons.work,
          builder: (_) => const RecommendedJobsScreen(),
        ),
        NavDest(
          label: 'Tests',
          icon: Icons.quiz_outlined,
          selectedIcon: Icons.quiz,
          builder: (_) => const AssessmentHomeScreen(),
        ),
        NavDest(
          label: 'Roadmap',
          icon: Icons.route_outlined,
          selectedIcon: Icons.route,
          builder: (_) => const RoadmapScreen(),
        ),
        NavDest(
          label: 'Messages',
          icon: Icons.chat_bubble_outline,
          selectedIcon: Icons.chat_bubble,
          badge: PushNotificationService.unreadMessages,
          builder: (_) => const ConversationsScreen(),
        ),
      ],
      menuEntries: [
        MenuEntry('Mon profil', Icons.account_circle_outlined,
                (c) => pushScreen(c, const ProfileScreen())),
        MenuEntry('Mes CV', Icons.description_outlined,
                (c) => pushScreen(c, const CvScreen())),
        MenuEntry('Score et compétences', Icons.analytics_outlined, _openScore),
        MenuEntry('Ma progression', Icons.timeline,
                (c) => pushScreen(c, const ProgressScreen())),
      ],
    );
  }
}

class _CandidateDashboard extends StatefulWidget {
  const _CandidateDashboard({required this.controller});
  final ShellController controller;

  @override
  State<_CandidateDashboard> createState() => _CandidateDashboardState();
}

class _CandidateDashboardState extends State<_CandidateDashboard> {
  int _refresh = 0; // change la clé de la carte pour la recharger

  Future<void> _open(Widget screen) async {
    await pushScreen(context, screen);
    if (mounted) setState(() => _refresh++);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          tooltip: 'Menu',
          onPressed: widget.controller.openMenu,
        ),
        title: const Text('SkillMirror'),
        actions: [
          const NotificationBell(),
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            tooltip: 'Mon profil',
            onPressed: () => _open(const ProfileScreen()),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => setState(() => _refresh++),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const GradientHeader(
              title: 'Bonjour 👋',
              subtitle: 'Voici le résumé de ton profil professionnel.',
            ),
            const SizedBox(height: 16),
            CvInsightsCard(key: ValueKey(_refresh)),
            const SizedBox(height: 22),
            Text('Accès rapide',
                style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.25,
              children: [
                QuickTile(
                  index: 0,
                  icon: Icons.analytics_outlined,
                  title: 'Mon score',
                  subtitle: 'Compétences',
                  onTap: () async {
                    final id = await ProfileService().profileId();
                    if (!mounted) return;
                    _open(DashboardScoreScreen(profileId: id));
                  },
                ),
                QuickTile(
                  index: 1,
                  icon: Icons.description_outlined,
                  title: 'Mes CV',
                  subtitle: 'Gérer et analyser',
                  onTap: () => _open(const CvScreen()),
                ),
                QuickTile(
                  index: 2,
                  icon: Icons.timeline,
                  title: 'Progression',
                  subtitle: 'Mon évolution',
                  onTap: () => _open(const ProgressScreen()),
                ),
                QuickTile(
                  index: 3,
                  icon: Icons.work_outline,
                  title: 'Offres',
                  subtitle: 'Recommandées',
                  onTap: () => widget.controller.goTo(1),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}