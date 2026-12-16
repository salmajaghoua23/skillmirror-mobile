import 'package:flutter/material.dart';

import '../../models/job_offer.dart';
import '../../services/push_notification_service.dart';
import '../../services/recruiter_offer_service.dart';
import '../../widgets/notification_bell.dart';
import '../../widgets/role_shell.dart';
import '../../widgets/status_chip.dart';
import '../conversations_screen.dart';
import '../recruiter/candidate_detail_screen.dart';
import '../recruiter/offer_form_screen.dart';
import '../recruiter/offers_screen.dart';
import '../recruiter/recruiter_profile_screen.dart';

/// Espace recruteur : barre de navigation en bas + menu latéral.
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
          icon: Icons.dashboard_outlined,
          selectedIcon: Icons.dashboard,
          builder: (c) => _RecruiterDashboard(controller: c),
        ),
        NavDest(
          label: 'Offres',
          icon: Icons.work_outline,
          selectedIcon: Icons.work,
          builder: (_) => const OffersScreen(),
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
                (c) => pushScreen(c, const RecruiterProfileScreen())),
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
            onPressed: () => _open(const RecruiterProfileScreen()),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _open(const OfferFormScreen()),
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle offre'),
      ),
      body: FutureBuilder<RecruiterDashboard>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Erreur : ${snap.error}', textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    TextButton(
                        onPressed: _reload, child: const Text('Réessayer')),
                  ],
                ),
              ),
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
    final cs = Theme.of(context).colorScheme;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        GradientHeader(
          title: 'Bonjour ${d.fullName} 👋',
          subtitle: d.companyName,
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.6,
          children: [
            _stat('Offres publiées', d.publishedOffers, Icons.campaign_outlined,
                0, () => widget.controller.goTo(1)),
            _stat('Candidatures', d.totalApplications, Icons.people_outline, 1,
                null),
            _stat('Nouvelles', d.newApplications,
                Icons.mark_email_unread_outlined, 2, null),
            _stat('Acceptées', d.accepted, Icons.check_circle_outline, 3, null),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          '${d.draftOffers} brouillon(s) · ${d.closedOffers} clôturée(s) · '
              '${d.shortlisted} présélectionnée(s) · ${d.rejected} refusée(s)',
          style: t.bodySmall?.copyWith(color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 24),
        Text('Dernières candidatures',
            style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        if (d.recentApplications.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('Aucune candidature pour le moment.'),
          ),
        for (final a in d.recentApplications)
          Card(
            elevation: 0,
            color: cs.surfaceContainerLow,
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              leading: CircleAvatar(
                backgroundColor: cs.primaryContainer,
                child: Text(
                  a.candidateName.isNotEmpty
                      ? a.candidateName[0].toUpperCase()
                      : '?',
                  style: TextStyle(color: cs.onPrimaryContainer),
                ),
              ),
              title: Text(a.candidateName),
              subtitle:
              Text('${a.offerTitle ?? ''} · ${shortDate(a.createdAt)}'),
              trailing: StatusChip(
                status: a.status,
                label: OfferLabels.applicationStatuses[a.status] ?? a.status,
              ),
              onTap: () =>
                  _open(CandidateDetailScreen(profileId: a.candidateId)),
            ),
          ),
      ],
    );
  }

  Widget _stat(String label, int value, IconData icon, int index,
      VoidCallback? onTap) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 300 + index * 90),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, (1 - v) * 16), child: child),
      ),
      child: Material(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, size: 18, color: cs.onPrimaryContainer),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.bodySmall
                              ?.copyWith(color: cs.onSurfaceVariant)),
                    ),
                  ],
                ),
                Text('$value',
                    style: t.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}