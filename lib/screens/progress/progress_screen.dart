import 'package:flutter/material.dart';

import '../../services/progress_history_service.dart';
import 'progress_assessments_tab.dart';
import 'progress_skills_tab.dart';
import 'progress_summary_tab.dart';
import 'progress_training_tab.dart';

/// Écran « Ma progression » (Phase 8) : 4 onglets.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = ProgressHistoryService();
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Ma progression'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Résumé'),
              Tab(text: 'Compétences'),
              Tab(text: 'Évaluations'),
              Tab(text: 'Formations'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ProgressSummaryTab(service: service),
            ProgressSkillsTab(service: service),
            ProgressAssessmentsTab(service: service),
            ProgressTrainingTab(service: service),
          ],
        ),
      ),
    );
  }
}