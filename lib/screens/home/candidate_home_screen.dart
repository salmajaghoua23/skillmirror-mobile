import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../models/score_models.dart';
import '../../providers/score_provider.dart';
import '../../services/profile_service.dart';
import '../../services/push_notification_service.dart';
import '../../widgets/dash_widgets.dart';
import '../../widgets/notification_bell.dart';
import '../../widgets/role_shell.dart';
import '../assessment/assessment_home_screen.dart';
import '../candidate/cv_insights_card.dart';
import '../candidate/cv_screen.dart';
import '../candidate/dashboard_score_screen.dart';
import '../candidate/profile_screen.dart';
import '../candidate/recommended_jobs_screen.dart';
import '../conversations_screen.dart';
import '../progress/progress_screen.dart';
import '../roadmap/roadmap_screen.dart';

/// Espace candidat : Accueil · Évaluation · Roadmap · Match · Profil.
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
          selectedIcon: Icons.home_rounded,
          builder: (c) => _CandidateDashboard(controller: c),
        ),
        NavDest(
          label: 'Évaluation',
          icon: Icons.bar_chart_outlined,
          selectedIcon: Icons.bar_chart_rounded,
          builder: (_) => const AssessmentHomeScreen(),
        ),
        NavDest(
          label: 'Roadmap',
          icon: Icons.menu_book_outlined,
          selectedIcon: Icons.menu_book_rounded,
          builder: (_) => const RoadmapScreen(),
        ),
        NavDest(
          label: 'Match',
          icon: Icons.work_outline,
          selectedIcon: Icons.work_rounded,
          builder: (_) => const RecommendedJobsScreen(),
        ),
        NavDest(
          label: 'Profil',
          icon: Icons.person_outline,
          selectedIcon: Icons.person_rounded,
          builder: (_) => const ProfileScreen(),
        ),
      ],
      menuEntries: [
        MenuEntry('Mes CV', Icons.description_outlined,
                (c) => pushScreen(c, const CvScreen())),
        MenuEntry('Score et compétences', Icons.analytics_outlined, _openScore),
        MenuEntry('Ma progression', Icons.timeline,
                (c) => pushScreen(c, const ProgressScreen())),
        MenuEntry('Messages', Icons.chat_bubble_outline,
                (c) => pushScreen(c, const ConversationsScreen())),
      ],
    );
  }
}

class _MessagesAction extends StatelessWidget {
  const _MessagesAction();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: PushNotificationService.unreadMessages,
      builder: (_, n, __) => IconButton(
        tooltip: 'Messages',
        icon: Badge(
          isLabelVisible: n > 0,
          smallSize: 9,
          child: const Icon(Icons.chat_bubble_outline),
        ),
        onPressed: () => pushScreen(context, const ConversationsScreen()),
      ),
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
  int _refresh = 0; // recharge la carte d'analyse du CV
  String? _profileId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final provider = context.read<ScoreProvider>();
    try {
      _profileId ??= await ProfileService().profileId();
    } catch (_) {}
    if (!mounted || _profileId == null) return;
    await provider.load(_profileId!);
  }

  Future<void> _open(Widget screen) async {
    await pushScreen(context, screen);
    if (mounted) {
      setState(() => _refresh++);
      _load();
    }
  }

  Future<void> _openScore() async {
    final id = _profileId ?? await ProfileService().profileId();
    if (!mounted) return;
    _open(DashboardScoreScreen(profileId: id));
  }

  String _advice(double score) {
    if (score >= 70) {
      return 'Excellent profil ! Continue à passer des tests pour rester au top.';
    }
    if (score >= 40) {
      return 'Bonne progression. Renforce les compétences ci-dessous pour monter de niveau.';
    }
    return 'Bon début. Complète ton CV et passe des tests pour faire grimper ton score.';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ScoreProvider>();
    final d = provider.data;
    final t = Theme.of(context).textTheme;
    final p = context.palette;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          tooltip: 'Menu',
          onPressed: widget.controller.openMenu,
        ),
        title: const Text('SkillMirror'),
        actions: const [NotificationBell(), _MessagesAction()],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() => _refresh++);
          await _load();
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            Text('Bonjour 👋',
                style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text('Prêt(e) à progresser aujourd’hui ?',
                style: t.bodyMedium?.copyWith(color: p.textSecondary)),
            const SizedBox(height: 16),

            // ── Bloc principal : score ──
            if (d != null)
              _hero(d)
            else if (provider.loading)
              const DashCard(
                gradient: heroGradient,
                child: SizedBox(
                  height: 150,
                  child: Center(
                      child: CircularProgressIndicator(color: Colors.white)),
                ),
              )
            else if (provider.error != null)
                InfoCard(
                  icon: Icons.cloud_off_outlined,
                  color: AppColors.warning,
                  title: 'Impossible de charger tes statistiques',
                  message: 'Vérifie ta connexion puis réessaie.',
                  actionLabel: 'Réessayer',
                  onAction: _load,
                )
              else
                InfoCard(
                  icon: Icons.description_outlined,
                  title: 'Commence par ajouter ton CV',
                  message:
                  'Ton score et tes conseils apparaîtront ici après la première analyse.',
                  actionLabel: 'Ajouter mon CV',
                  onAction: () => _open(const CvScreen()),
                ),

            const SizedBox(height: 18),

            // ── Accès rapide ──
            Row(
              children: [
                Expanded(
                  child: QuickAction(
                    icon: Icons.bar_chart_rounded,
                    label: 'Évaluation',
                    color: AppColors.action,
                    onTap: () => widget.controller.goTo(1),
                  ),
                ),
                Expanded(
                  child: QuickAction(
                    icon: Icons.menu_book_rounded,
                    label: 'Ma roadmap',
                    color: AppColors.primary,
                    onTap: () => widget.controller.goTo(2),
                  ),
                ),
                Expanded(
                  child: QuickAction(
                    icon: Icons.work_rounded,
                    label: 'Offres pour moi',
                    color: AppColors.warning,
                    onTap: () => widget.controller.goTo(3),
                  ),
                ),
                Expanded(
                  child: QuickAction(
                    icon: Icons.description_rounded,
                    label: 'Mes CV',
                    color: AppColors.success,
                    onTap: () => _open(const CvScreen()),
                  ),
                ),
              ],
            ),

            if (d != null) ...[
              const SizedBox(height: 18),
              _breakdown(d),
              const SizedBox(height: 16),
              _evolution(d),
              const SizedBox(height: 16),
              _skillsToImprove(d),
              const SizedBox(height: 16),
              _advices(d),
            ],

            const SizedBox(height: 16),
            CvInsightsCard(key: ValueKey(_refresh)),
          ],
        ),
      ),
    );
  }

  // ───────── Blocs ─────────

  Widget _hero(DashboardDto d) {
    final s = d.score.global;
    return DashCard(
      gradient: heroGradient,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ScoreRing(value: s, size: 128, onDark: true),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Mon niveau',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 12)),
                    Text(levelLabel(s),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 10),
                    Text('Objectif',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 12)),
                    Text(d.targetRole,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text('${d.matchPercent.round()} % de correspondance',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.lightbulb_outline,
                    color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(_advice(s),
                      style: const TextStyle(color: Colors.white, fontSize: 12.5)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _breakdown(DashboardDto d) {
    final s = d.score;
    return DashCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Détail de mon score',
              subtitle: 'Chaque partie est notée sur 100'),
          MetricBar(
              label: 'Mon CV',
              value: s.cv,
              color: scoreColor(s.cv),
              hint: 'Qualité et contenu de ton CV'),
          MetricBar(
              label: 'Mon profil',
              value: s.form,
              color: scoreColor(s.form),
              hint: 'Informations de ton profil complétées'),
          MetricBar(
              label: 'Mes tests',
              value: s.assessment,
              color: scoreColor(s.assessment),
              hint: 'Résultats de tes tests de compétences'),
          Row(
            children: const [
              _Dot(AppColors.success, 'Solide'),
              SizedBox(width: 14),
              _Dot(AppColors.warning, 'En cours'),
              SizedBox(width: 14),
              _Dot(AppColors.danger, 'À améliorer'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _evolution(DashboardDto d) {
    final hist = [...d.history]..sort((a, b) => a.date.compareTo(b.date));
    final last = hist.length > 8 ? hist.sublist(hist.length - 8) : hist;
    final fmt = DateFormat('dd/MM');

    Widget? delta;
    if (last.length >= 2) {
      final diff = (last.last.global - last[last.length - 2].global).round();
      delta = Pill(
        diff >= 0 ? '+$diff pts' : '−${diff.abs()} pts',
        color: diff >= 0 ? AppColors.success : AppColors.danger,
      );
    }

    return DashCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle('Mon évolution',
              subtitle: 'Ton score global au fil des analyses',
              trailing: delta),
          if (last.length < 2)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Pas encore assez d’historique. Relance une analyse plus tard pour voir ta courbe.',
                style: TextStyle(color: context.palette.textSecondary),
              ),
            )
          else
            TrendChart(
              values: [for (final h in last) h.global],
              labels: [for (final h in last) fmt.format(h.date)],
            ),
        ],
      ),
    );
  }

  Widget _skillsToImprove(DashboardDto d) {
    final items = d.missing.take(5).toList();
    return DashCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle('Compétences à renforcer',
              subtitle: 'Pour devenir ${d.targetRole} (niveau actuel / niveau demandé)'),
          if (items.isEmpty)
            Row(
              children: const [
                Icon(Icons.check_circle, color: AppColors.success),
                SizedBox(width: 8),
                Expanded(
                    child: Text(
                        'Bravo, aucune compétence manquante pour cet objectif.')),
              ],
            )
          else
            for (final m in items)
              MetricBar(
                label: m.skillName,
                value: m.requiredLevel == 0
                    ? 100
                    : m.currentLevel / m.requiredLevel * 100,
                valueText: '${m.currentLevel} / ${m.requiredLevel}',
                color: scoreColor(m.requiredLevel == 0
                    ? 100
                    : m.currentLevel / m.requiredLevel * 100),
              ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => widget.controller.goTo(2),
                  icon: const Icon(Icons.menu_book_rounded, size: 18),
                  label: const Text('Voir ma roadmap'),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(onPressed: _openScore, child: const Text('Tout voir')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _advices(DashboardDto d) {
    final items = d.recommendations.take(3).toList();
    if (items.isEmpty) return const SizedBox.shrink();
    Color c(String pr) => pr.toUpperCase() == 'HIGH'
        ? AppColors.danger
        : pr.toUpperCase() == 'MEDIUM'
        ? AppColors.warning
        : AppColors.success;

    return DashCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Conseils pour toi',
              subtitle: 'Les actions les plus utiles pour progresser'),
          for (final r in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundColor: c(r.priority).withValues(alpha: 0.12),
                    child: Icon(Icons.lightbulb_outline,
                        size: 18, color: c(r.priority)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.message, style: const TextStyle(fontSize: 13.5)),
                        const SizedBox(height: 4),
                        PriorityPill(r.priority),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot(this.color, this.label);
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text(label,
            style: TextStyle(fontSize: 11.5, color: context.palette.textSecondary)),
      ],
    );
  }
}