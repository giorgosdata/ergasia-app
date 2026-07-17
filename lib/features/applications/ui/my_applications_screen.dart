import 'package:flutter/material.dart';
import 'package:ergasiagr/services/local/local_store.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ergasiagr/app/theme.dart';
import 'package:ergasiagr/features/applications/data/application_repo.dart';
import 'package:ergasiagr/services/review_service.dart';

class MyApplicationsScreen extends StatefulWidget {
  const MyApplicationsScreen({super.key});

  @override
  State<MyApplicationsScreen> createState() => _MyApplicationsScreenState();
}

class _MyApplicationsScreenState extends State<MyApplicationsScreen> {
  bool _reviewPromptFired = false;

  static const _statuses = ['sent', 'seen', 'interview', 'accepted', 'rejected'];

  static const _statusLabel = {
    'sent': 'Στάλθηκε',
    'seen': 'Είδαν',
    'interview': 'Συνέντευξη',
    'accepted': 'Έγινε δεκτή',
    'rejected': 'Απορρίφθηκε',
  };

  static const _statusColor = {
    'sent': Color(0xFF2563EB),
    'seen': Color(0xFFC8524A),
    'interview': Color(0xFF7C3AED),
    'accepted': Color(0xFF16A34A),
    'rejected': Color(0xFFDC2626),
  };

  static const _statusBg = {
    'sent': Color(0xFFEFF6FF),
    'seen': Color(0xFFFDECEA),
    'interview': Color(0xFFF5F3FF),
    'accepted': Color(0xFFF0FDF4),
    'rejected': Color(0xFFFEF2F2),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Οι Αιτήσεις μου',
          style: GoogleFonts.sora(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
      ),
      body: StreamBuilder<LocalQuerySnapshot>(
        stream: ApplicationRepo.myApplications(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.inbox_outlined,
                      size: 52, color: AppColors.border),
                  const SizedBox(height: 12),
                  Text('Δεν έχεις κάνει αίτηση ακόμα',
                      style: GoogleFonts.dmSans(
                          fontSize: 14, color: AppColors.sub)),
                ],
              ),
            );
          }

          // Trigger in-app review prompt when an accepted application is found.
          // The flag prevents repeated SharedPreferences reads on every stream
          // emission; ReviewService also has its own internal gate.
          if (!_reviewPromptFired &&
              docs.any((d) => (d.data()?['status'] ?? '') == 'accepted')) {
            _reviewPromptFired = true;
            ReviewService.onApplicationAccepted();
          }

          // Group by status for Kanban feel, but show as scrollable list
          // with a progress stepper at the top of each card
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            itemCount: docs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final data = docs[i].data() ?? {};
              return _ApplicationCard(
                data: data,
                docId: docs[i].id,
                statuses: _statuses,
                statusLabel: _statusLabel,
                statusColor: _statusColor,
                statusBg: _statusBg,
              );
            },
          );
        },
      ),
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({
    required this.data,
    required this.docId,
    required this.statuses,
    required this.statusLabel,
    required this.statusColor,
    required this.statusBg,
  });

  final Map<String, dynamic> data;
  final String docId;
  final List<String> statuses;
  final Map<String, String> statusLabel;
  final Map<String, Color> statusColor;
  final Map<String, Color> statusBg;

  @override
  Widget build(BuildContext context) {
    final status = data['status'] as String? ?? 'sent';
    final currentStep = statuses.indexOf(status).clamp(0, statuses.length - 1);
    final jobTitle = data['jobTitle'] as String? ?? '';
    final appliedAtRaw = data['appliedAt'];
    final appliedAt = appliedAtRaw is String ? DateTime.tryParse(appliedAtRaw) : null;
    final isRejected = status == 'rejected';
    final isAccepted = status == 'accepted';
    final progressStatuses = statuses.sublist(0, 4); // sent→seen→interview→result

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        jobTitle,
                        style: GoogleFonts.sora(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                      if (appliedAt != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          'Αίτηση: ${_formatDate(appliedAt)}',
                          style: GoogleFonts.dmSans(
                            fontSize: 11,
                            color: AppColors.sub,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isRejected
                        ? statusBg['rejected']!
                        : isAccepted
                            ? statusBg['accepted']!
                            : statusBg[status] ?? AppColors.accent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statusLabel[status] ?? status,
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isRejected
                          ? statusColor['rejected']!
                          : isAccepted
                              ? statusColor['accepted']!
                              : statusColor[status] ?? AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Progress stepper (only for non-rejected)
          if (!isRejected)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: _ProgressStepper(
                statuses: progressStatuses,
                statusLabel: {
                  'sent': 'Στάλθηκε',
                  'seen': 'Είδαν',
                  'interview': 'Συνέντευξη',
                  'accepted': 'Αποτέλεσμα',
                },
                currentStep: isAccepted ? 4 : currentStep,
                activeColor: AppColors.primary,
              ),
            ),
          if (isRejected)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Row(
                children: [
                  const Icon(Icons.info_outline,
                      size: 14, color: Color(0xFFDC2626)),
                  const SizedBox(width: 6),
                  Text(
                    'Η αίτησή σου απορρίφθηκε',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: const Color(0xFFDC2626),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final months = [
      '', 'Ιαν', 'Φεβ', 'Μαρ', 'Απρ', 'Μαΐ', 'Ιουν',
      'Ιουλ', 'Αυγ', 'Σεπ', 'Οκτ', 'Νοε', 'Δεκ'
    ];
    return '${dt.day} ${months[dt.month]} ${dt.year}';
  }
}

class _ProgressStepper extends StatelessWidget {
  const _ProgressStepper({
    required this.statuses,
    required this.statusLabel,
    required this.currentStep,
    required this.activeColor,
  });

  final List<String> statuses;
  final Map<String, String> statusLabel;
  final int currentStep;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(statuses.length * 2 - 1, (i) {
        if (i.isOdd) {
          // Connector line
          final stepIndex = i ~/ 2;
          final filled = stepIndex < currentStep;
          return Expanded(
            child: Container(
              height: 2,
              color: filled ? activeColor : AppColors.border,
            ),
          );
        }
        final stepIndex = i ~/ 2;
        final done = stepIndex < currentStep;
        final active = stepIndex == currentStep;
        final label = statusLabel[statuses[stepIndex]] ?? '';

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done
                    ? activeColor
                    : active
                        ? activeColor.withValues(alpha: 0.2)
                        : AppColors.border,
                border: active
                    ? Border.all(color: activeColor, width: 2)
                    : null,
              ),
              child: done
                  ? const Icon(Icons.check, size: 12, color: Colors.white)
                  : active
                      ? Center(
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: activeColor,
                            ),
                          ),
                        )
                      : null,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.dmSans(
                fontSize: 9,
                color: done || active ? activeColor : AppColors.sub,
                fontWeight:
                    active ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        );
      }),
    );
  }
}
