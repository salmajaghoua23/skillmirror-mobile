import 'package:flutter/material.dart';

import '../../models/assessment.dart';
import '../../models/roadmap.dart';
import '../../services/roadmap_service.dart';
import 'step_detail_screen.dart';
import '../../services/notification_api.dart';
/// Roadmap personnalisée : progression globale et liste des étapes.
class RoadmapScreen extends StatefulWidget {
  const RoadmapScreen({super.key});

  @override
  State<RoadmapScreen> createState() => _RoadmapScreenState();
}

class _RoadmapScreenState extends State<RoadmapScreen> {
  final _svc = RoadmapService();
  late Future<Roadmap> _future = _svc.get();

  void _reload() {
    setState(() {
      _future = _svc.get();
    });
  }

  Future<void> _createReminder() async {
    try {
      await NotificationApi.createReminder(
        'Cours de formation',
        'Reprenez votre roadmap et continuez votre apprentissage.',
        DateTime.now().add(const Duration(days: 1)),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Rappel programmé avec succès !'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la création du rappel : $e')),
      );
    }
  }
  Future<void> _open(RoadmapStep s) async {
    if (s.status == 'LOCKED') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Terminez l’étape précédente pour la débloquer.')),
      );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => StepDetailScreen(step: s)),
    );
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ma roadmap'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _reload),
        ],
      ),
      body: FutureBuilder<Roadmap>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) return Center(child: Text('Erreur : ${snap.error}'));
          final r = snap.data!;
          if (r.steps.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Aucun parcours disponible pour le moment.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              children: [
                _header(r),
                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _createReminder,
                    icon: const Icon(Icons.notifications_active_outlined),
                    label: const Text('Programmer un rappel'),
                  ),
                ),

                const SizedBox(height: 8),

                for (final s in r.steps) _stepCard(s),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _header(Roadmap r) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Progression globale : ${r.progress} %',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(value: r.progress / 100, minHeight: 8),
          const SizedBox(height: 8),
          Text('${r.doneSteps} / ${r.totalSteps} étapes terminées'),
        ],
      ),
    ),
  );

  Widget _stepCard(RoadmapStep s) {
    IconData icon;
    Color color;
    switch (s.status) {
      case 'DONE':
        icon = Icons.check_circle;
        color = Colors.green;
        break;
      case 'IN_PROGRESS':
        icon = Icons.play_circle_outline;
        color = Theme.of(context).colorScheme.primary;
        break;
      default:
        icon = Icons.lock_outline;
        color = Colors.grey;
    }
    final level = AssessmentLabels.levels[s.level] ?? s.level;
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color, size: 32),
        title: Text(
          '${s.position}. ${s.skill} · $level',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LinearProgressIndicator(value: s.progress / 100),
              const SizedBox(height: 4),
              Text('${s.doneCount} / ${s.totalCount} ressources'),
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _open(s),
      ),
    );
  }
}