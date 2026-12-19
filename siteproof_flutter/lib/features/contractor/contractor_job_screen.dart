// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'contractor_evidence_screen.dart';
import 'contractor_repository.dart';
import 'contractor_site_location.dart';
import 'contractor_state.dart';
import 'contractor_ui.dart';

class ContractorJobScreen extends ConsumerWidget {
  const ContractorJobScreen({super.key, required this.jobId});

  final String jobId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDemo = ref.watch(contractorRepositoryProvider).isDemo;
    final refresh = isDemo
        ? null
        : () => ref.invalidate(liveContractorJobProvider(jobId));
    final live = isDemo ? null : ref.watch(liveContractorJobProvider(jobId));
    final job = isDemo ? ref.watch(contractorJobProvider(jobId)) : live?.value;
    if (live?.isLoading ?? false) {
      return const ContractorPage(
        title: 'Job details',
        children: [
          Center(
            child: CircularProgressIndicator(semanticsLabel: 'Loading job'),
          ),
        ],
      );
    }
    if (live?.hasError ?? false) {
      final error = live!.error;
      return ContractorPage(
        title: 'Job details',
        children: [
          PageMessage(
            icon: Icons.error_outline,
            title: 'Could not load job',
            message: error is ContractorFailure
                ? error.message
                : 'Please try again.',
            action: OutlinedButton(
              onPressed: refresh,
              child: const Text('Retry'),
            ),
          ),
        ],
      );
    }
    if (job == null) {
      return const ContractorPage(
        title: 'Job details',
        children: [MissingJob()],
      );
    }

    final complete = job.completedItemIds;
    return ContractorPage(
      title: 'Job details',
      actions: [
        if (refresh != null)
          IconButton(
            tooltip: 'Refresh job details',
            onPressed: refresh,
            icon: const Icon(Icons.refresh),
          ),
      ],
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Heading(job.site.title),
              const SizedBox(height: 5),
              MutedText(job.site.description),
              const SizedBox(height: 14),
              Wrap(
                spacing: 14,
                runSpacing: 5,
                children: [
                  MutedText('${job.site.latitude}, ${job.site.longitude}'),
                  MutedText('${formatMetres(job.site.radiusMetres)} radius'),
                ],
              ),
              if (!isDemo)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => openSiteInMaps(
                      context,
                      SiteLocation(job.site.latitude, job.site.longitude),
                    ),
                    icon: const Icon(Icons.map_outlined),
                    label: const Text('Open in Google Maps'),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Panel(
          color: const Color(0xFFFFF4CA),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Heading('Worker join code'),
              const SizedBox(height: 4),
              if (isDemo) const MutedText('Demo code for this preview.'),
              const SizedBox(height: 10),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 18,
                runSpacing: 10,
                children: [
                  SelectableText(
                    job.joinCode,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.5,
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      try {
                        await Clipboard.setData(
                          ClipboardData(text: job.joinCode),
                        );
                        if (context.mounted) {
                          showFeedback(context, 'Join code copied.');
                        }
                      } on PlatformException {
                        if (context.mounted) {
                          showFeedback(
                            context,
                            'Could not copy the join code. You can select the code to copy it.',
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.copy_outlined, size: 18),
                    label: const Text('Copy code'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Heading('Checklist'),
              const SizedBox(height: 12),
              ChecklistProgress(job: job),
              const SizedBox(height: 12),
              for (final item in job.checklist)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Icon(
                        complete.contains(item.id)
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: complete.contains(item.id)
                            ? const Color(0xFF15803D)
                            : muted,
                        semanticLabel: complete.contains(item.id)
                            ? 'Complete'
                            : 'Incomplete',
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(item.title)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (!isDemo) ...[
          Panel(child: MutedText('${job.pendingCount} pending reviews')),
          const SizedBox(height: 12),
        ],
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.icon(
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => ContractorEvidenceGallery(jobId: job.id),
              ),
            ),
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('View evidence'),
          ),
        ),
      ],
    );
  }
}
