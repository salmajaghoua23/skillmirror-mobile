import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/job_match.dart';
import '../../models/job_offer.dart' show OfferLabels;
import '../../services/matching_service.dart';
import '../../widgets/match_badge.dart';

class JobMatchDetailScreen extends StatefulWidget {
  final JobMatch match;
  const JobMatchDetailScreen({super.key, required this.match});

  @override
  State<JobMatchDetailScreen> createState() => _JobMatchDetailScreenState();
}

class _JobMatchDetailScreenState extends State<JobMatchDetailScreen> {
  final _service = MatchingService();
  late bool _applied = widget.match.applied;
  bool _sending = false;

  Future<void> _apply() async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Postuler à cette offre'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          maxLength: 2000,
          decoration: const InputDecoration(
              hintText: 'Message au recruteur (facultatif)'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Envoyer')),
        ],
      ),
    );
    if (ok != true) return;

    setState(() => _sending = true);
    try {
      await _service.apply(widget.match.offerId, message: controller.text);
      if (!mounted) return;
      setState(() => _applied = true);
      _snack('Candidature envoyée ✓');
    } catch (e) {
      if (mounted) _snack(e.toString());
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _open(String? url) async {
    if (url == null || url.isEmpty) return;
    try {
      final ok = await launchUrl(Uri.parse(url),
          mode: LaunchMode.externalApplication);
      if (!ok && mounted) _snack('Impossible d\'ouvrir le lien.');
    } catch (_) {
      if (mounted) _snack('Impossible d\'ouvrir le lien.');
    }
  }

  void _snack(String msg) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    final m = widget.match;
    final theme = Theme.of(context);
    final info = [
      if (m.companyName != null) m.companyName!,
      if (m.location != null && m.location!.isNotEmpty) m.location!,
      if (m.remote) 'Télétravail',
      OfferLabels.contractTypes[m.contractType] ?? m.contractType ?? '',
      OfferLabels.experienceLevels[m.experienceLevel] ?? '',
      if (m.salaryRange != null && m.salaryRange!.isNotEmpty) m.salaryRange!,
    ].where((s) => s.isNotEmpty).join(' · ');

    return Scaffold(
      appBar: AppBar(title: const Text('Détail de l\'offre')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(m.title,
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800)),
              ),
              MatchBadge(score: m.matchScore, large: true),
            ],
          ),
          if (info.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(info,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
          const SizedBox(height: 16),
          Text('Compétences : ${m.skillsScore} %   ·   Profil : ${m.profileScore} %',
              style: theme.textTheme.bodySmall),
          const SizedBox(height: 16),
          _skills('Compétences que tu as', m.matchedSkills, Colors.green),
          _skills('Compétences à développer', m.missingSkills, Colors.orange),
          const SizedBox(height: 8),
          Text('Description',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(m.description),
          const SizedBox(height: 24),
          FilledButton.icon(
            icon: _sending
                ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2))
                : Icon(_applied ? Icons.check : Icons.send),
            label: Text(_applied ? 'Candidature envoyée' : 'Postuler'),
            onPressed: (_applied || _sending) ? null : _apply,
          ),
          const SizedBox(height: 12),
          Text('Voir aussi sur',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              if ((m.externalUrl ?? '').isNotEmpty)
                OutlinedButton.icon(
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: const Text('Lien de l\'offre'),
                  onPressed: () => _open(m.externalUrl),
                ),
              OutlinedButton.icon(
                icon: const Icon(Icons.open_in_new, size: 18),
                label: const Text('LinkedIn'),
                onPressed: () => _open(m.linkedinUrl),
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.open_in_new, size: 18),
                label: const Text('Indeed'),
                onPressed: () => _open(m.indeedUrl),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _skills(String title, List<String> skills, Color color) {
    if (skills.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final s in skills)
                Chip(
                  label: Text(s),
                  backgroundColor: color.withValues(alpha: 0.15),
                  side: BorderSide.none,
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
        ],
      ),
    );
  }
}