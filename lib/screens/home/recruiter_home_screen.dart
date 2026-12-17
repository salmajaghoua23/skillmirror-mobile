import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../models/job_offer.dart';
import '../../services/recruiter_offer_service.dart';
import '../../services/push_notification_service.dart';
import '../../widgets/dash_widgets.dart';
import '../../widgets/notification_bell.dart';
import '../../widgets/role_shell.dart';
import '../../widgets/status_chip.dart';
import '../conversations_screen.dart';
import '../recruiter/candidate_detail_screen.dart';
import '../recruiter/offer_form_screen.dart';
import '../recruiter/offers_screen.dart';
import '../recruiter/recruiter_profile_screen.dart';

/// Espace recruteur : Accueil · Offres · Messages · Profil.
class RecruiterHomeScreen extends StatelessWidget {
  const RecruiterHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return RoleShell(
      roleLabel: 'Recruteur',
      roleIcon: Icons.business_center_outlined,
      destinations: [
        NavDest(
          label: 'Accueil',
          icon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
          builder: (c) => _RecruiterDashboard(controller: c),
        ),
        NavDest(
          label: 'Offres',
          icon: Icons.work_outline,
          selectedIcon: Icons.work_rounded,
          builder: (_) => const OffersScreen(),
        ),
        NavDest(
          label: 'Messages',
          icon: Icons.chat_bubble_outline,
          selectedIcon: Icons.chat_bubble_rounded,
          badge: PushNotificationService.unreadMessages,
          builder: (_) => const ConversationsScreen(),
        ),
        NavDest(
          label: 'Profil',
          icon: Icons.person_outline,
          selectedIcon: Icons.person_rounded,
          builder: (_) => const RecruiterProfileScreen(),
        ),
      ],
      menuEntries: [
        MenuEntry('Nouvelle offre', Icons.add_circle_outline,
                (c) => pushScreen(c, const OfferFormScreen())),
      ],
    );
  }
}

class _RecruiterDashboard extends StatefulWidget {
  const _RecruiterDashboard({required this.controller});
  final ShellController controller;

  @override
  State<_RecruiterDashboard> createState() => _RecruiterDashboardState();
}

class _RecruiterDashboardState extends State<_RecruiterDashboard> {
  late Future<RecruiterDashboard> _future = RecruiterOfferService().dashboard();

  void _reload() => setState(() {
    _future = RecruiterOfferService().dashboard();
  });

  Future<void> _open(Widget screen) async {
    await pushScreen(context, screen);
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          tooltip: 'Menu',
          onPressed: widget.controller.openMenu,
        ),
        title: const Text('SkillMirror'),
        actions: const [NotificationBell()],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _open(const OfferFormScreen()),
        tooltip: 'Nouvelle offre',
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<RecruiterDashboard>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                InfoCard(
                  icon: Icons.cloud_off_outlined,
                  color: AppColors.warning,
                  title: 'Impossible de charger le tableau de bord',
                  message: 'Vérifie ta connexion puis réessaie.',
                  actionLabel: 'Réessayer',
                  onAction: _reload,
                ),
              ],
            );
          }
          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: _content(snap.data!),
          );
        },
      ),
    );
  }

  Widget _content(RecruiterDashboard d) {
    final t = Theme.of(context).textTheme;
    final p = context.palette;

    final total = d.totalApplications;
    final others = (total - d.newApplications - d.shortlisted - d.accepted - d.rejected)
        .clamp(0, 1 << 30);
    int pct(int v) => total == 0 ? 0 : (v / total * 100).round();
    final acceptance = pct(d.accepted);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      children: [
        // ── En-tête ──
        Text('Bonjour ${d.fullName} 👋',
            style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(d.companyName,
            style: t.bodyMedium?.copyWith(color: p.textSecondary)),
        const SizedBox(height: 16),

        // ── Bloc principal ──
        DashCard(
          gradient: heroGradient,
          padding: const EdgeInsets.all(18),
          onTap: () => widget.controller.goTo(1),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.mark_email_unread_outlined,
                    color: Colors.white, size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      d.newApplications == 0
                          ? 'Tout est à jour'
                          : '${d.newApplications} nouvelle${d.newApplications > 1 ? 's' : ''} candidature${d.newApplications > 1 ? 's' : ''}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      d.newApplications == 0
                          ? 'Aucune candidature en attente de réponse.'
                          : 'À examiner pour ne pas laisser attendre les candidats.',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.white),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ── Chiffres clés ──
        GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 120,
          ),
          children: [
            KpiTile(
              icon: Icons.campaign_outlined,
              label: 'Offres publiées',
              value: d.publishedOffers,
              color: AppColors.primary,
              onTap: () => widget.controller.goTo(1),
            ),
            KpiTile(
              icon: Icons.people_outline,
              label: 'Candidatures reçues',
              value: total,
              color: AppColors.action,
            ),
            KpiTile(
              icon: Icons.star_outline_rounded,
              label: 'Présélectionnées',
              value: d.shortlisted,
              color: AppColors.warning,
            ),
            KpiTile(
              icon: Icons.check_circle_outline,
              label: 'Acceptées',
              value: d.accepted,
              color: AppColors.success,
            ),
          ],
        ),
        const SizedBox(height: 16),

        // ── Répartition (donut) ──
        DashCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle('Où en sont mes candidatures ?',
                  subtitle: 'Répartition par statut'),
              if (total == 0)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Aucune candidature pour le moment. Publie une offre pour en recevoir.',
                    style: TextStyle(color: p.textSecondary),
                  ),
                )
              else
                Row(
                  children: [
                    DonutChart(
                      size: 140,
                      centerValue: '$total',
                      centerLabel: 'candidatures',
                      segments: [
                        DonutSegment('Nouvelles', d.newApplications.toDouble(),
                            AppColors.action),
                        DonutSegment('Présélectionnées',
                            d.shortlisted.toDouble(), AppColors.primary),
                        DonutSegment(
                            'Acceptées', d.accepted.toDouble(), AppColors.success),
                        DonutSegment(
                            'Refusées', d.rejected.toDouble(), AppColors.danger),
                        DonutSegment('Autres', others.toDouble(), p.cardBorder),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        children: [
                          LegendRow(
                              color: AppColors.action,
                              label: 'Nouvelles',
                              value: '${d.newApplications}'),
                          LegendRow(
                              color: AppColors.primary,
                              label: 'Présélectionnées',
                              value: '${d.shortlisted}'),
                          LegendRow(
                              color: AppColors.success,
                              label: 'Acceptées',
                              value: '${d.accepted}'),
                          LegendRow(
                              color: AppColors.danger,
                              label: 'Refusées',
                              value: '${d.rejected}'),
                          if (others > 0)
                            LegendRow(
                                color: p.cardBorder,
                                label: 'Autres',
                                value: '$others'),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ── Entonnoir de recrutement ──
        DashCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionTitle('Mon entonnoir de recrutement',
                  subtitle: 'De la candidature à l’embauche',
                  trailing: Pill('$acceptance % acceptées',
                      color: AppColors.success)),
              MetricBar(
                label: 'Candidatures reçues',
                value: total == 0 ? 0 : 100,
                valueText: '$total',
                color: AppColors.action,
              ),
              MetricBar(
                label: 'Présélectionnées',
                value: pct(d.shortlisted).toDouble(),
                valueText: '${d.shortlisted} (${pct(d.shortlisted)} %)',
                color: AppColors.primary,
              ),
              MetricBar(
                label: 'Acceptées',
                value: acceptance.toDouble(),
                valueText: '${d.accepted} ($acceptance %)',
                color: AppColors.success,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ── Mes offres ──
        DashCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle('Mes offres', subtitle: 'État de mes annonces'),
              Row(
                children: [
                  _offerStat('Publiées', d.publishedOffers, AppColors.success),
                  _offerStat('Brouillons', d.draftOffers, AppColors.warning),
                  _offerStat('Clôturées', d.closedOffers, p.textSecondary),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => widget.controller.goTo(1),
                  icon: const Icon(Icons.work_outline, size: 18),
                  label: const Text('Gérer mes offres'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // ── Dernières candidatures ──
        SectionTitle('Dernières candidatures',
            subtitle: 'Touche une ligne pour voir le profil'),
        if (d.recentApplications.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text('Aucune candidature pour le moment.',
                style: TextStyle(color: p.textSecondary)),
          ),
        for (final a in d.recentApplications)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: DashCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              onTap: () => _open(CandidateDetailScreen(profileId: a.candidateId)),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                    child: Text(
                      a.candidateName.isNotEmpty
                          ? a.candidateName[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                          color: AppColors.primary, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.candidateName,
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        Text(
                          '${a.offerTitle ?? ''} · ${shortDate(a.createdAt)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: p.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  StatusChip(
                    status: a.status,
                    label: OfferLabels.applicationStatuses[a.status] ?? a.status,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _offerStat(String label, int value, Color color) => Expanded(
    child: Column(
      children: [
        Text('$value',
            style: TextStyle(
                fontSize: 24, fontWeight: FontWeight.w800, color: color)),
        const SizedBox(height: 2),
        Text(label,
            style: TextStyle(
                fontSize: 12, color: context.palette.textSecondary)),
      ],
    ),
  );
}