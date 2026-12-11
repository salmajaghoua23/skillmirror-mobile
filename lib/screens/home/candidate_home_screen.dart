import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../settings_screen.dart';
import '../candidate/profile_screen.dart';
import '../candidate/cv_screen.dart';
import '../candidate/cv_insights_card.dart';
import '../assessment/assessment_home_screen.dart';
import '../candidate/dashboard_score_screen.dart';
import '../../services/profile_service.dart';
import '../candidate/recommended_jobs_screen.dart';
import '../roadmap/roadmap_screen.dart';
import '../progress/progress_screen.dart';
import 'package:skill_mirror/widgets/notification_bell.dart';
import 'package:skill_mirror/screens/conversations_screen.dart';
import 'package:skill_mirror/services/push_notification_service.dart';

class CandidateHomeScreen extends StatefulWidget {
  const CandidateHomeScreen({super.key});

  @override
  State<CandidateHomeScreen> createState() => _CandidateHomeScreenState();
}

class _CandidateHomeScreenState extends State<CandidateHomeScreen> {
  int _refresh = 0; // change la clé de la carte pour la recharger

  Future<void> _open(Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    PushNotificationService.refreshUnread();
    if (mounted) setState(() => _refresh++);
  }

  Future<void> _openScore() async {
    final profileId = await ProfileService().profileId();

    if (!mounted) return;

    await _open(DashboardScoreScreen(profileId: profileId));
  }

  ButtonStyle get _btnStyle => OutlinedButton.styleFrom(
    padding: const EdgeInsets.symmetric(vertical: 14),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SkillMirror – Candidat'),
        actions: [
          const NotificationBell(),
          ValueListenableBuilder<int>(
            valueListenable: PushNotificationService.unreadMessages,
            builder: (_, msgs, __) => IconButton(
              tooltip: 'Mes messages',
              icon: Badge(
                isLabelVisible: msgs > 0,
                smallSize: 10,
                backgroundColor: Colors.green,
                child: const Icon(Icons.message_outlined),
              ),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ConversationsScreen()),
                );
                PushNotificationService.refreshUnread();
              },
            ),
          ),
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            tooltip: 'Mon profil',
            onPressed: () => _open(const ProfileScreen()),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Apparence',
            onPressed: () => _open(const SettingsScreen()),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => AuthService().signOut(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        children: [
          Text('Bonjour 👋',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('Voici le résumé de ton profil professionnel.',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 20),
          CvInsightsCard(key: ValueKey(_refresh)),
          const SizedBox(height: 14),

          OutlinedButton.icon(
            icon: const Icon(Icons.analytics_outlined),
            label: const Text('Mon score et mes compétences'),
            style: _btnStyle,
            onPressed: _openScore,
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            icon: const Icon(Icons.work_outline),
            label: const Text('Offres recommandées'),
            style: _btnStyle,
            onPressed: () => _open(const RecommendedJobsScreen()),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            icon: const Icon(Icons.description_outlined),
            label: const Text('Gérer mes CV'),
            style: _btnStyle,
            onPressed: () => _open(const CvScreen()),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            icon: const Icon(Icons.quiz_outlined),
            label: const Text('Tests de compétences'),
            style: _btnStyle,
            onPressed: () => _open(const AssessmentHomeScreen()),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            icon: const Icon(Icons.timeline),
            label: const Text('Ma progression'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => _open(const ProgressScreen()),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            icon: const Icon(Icons.route_outlined),
            label: const Text('Ma roadmap'),
            style: _btnStyle,
            onPressed: () => _open(const RoadmapScreen()),
          ),

        ],
      ),
    );
  }
}