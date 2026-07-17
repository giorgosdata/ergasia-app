import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ergasiagr/services/local/local_store.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ergasiagr/app/theme.dart';
import 'package:ergasiagr/features/applications/data/application_repo.dart';
import 'package:ergasiagr/features/chat/data/chat_repo.dart';
import 'package:ergasiagr/features/chat/ui/chat_room_screen.dart';

class JobApplicantsScreen extends StatefulWidget {
  const JobApplicantsScreen({
    super.key,
    required this.jobId,
    required this.jobTitle,
  });

  final String jobId;
  final String jobTitle;

  @override
  State<JobApplicantsScreen> createState() => _JobApplicantsScreenState();
}

class _JobApplicantsScreenState extends State<JobApplicantsScreen> {
  static const _statusOrder = ['sent', 'seen', 'interview', 'accepted', 'rejected'];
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

  bool _compareMode = false;
  final Set<String> _selectedForCompare = {};

  // Latest snapshot of all applicant docs (kept in sync with the stream)
  List<LocalQueryDocSnapshot> _docs = [];

  void _toggleCompareMode() {
    setState(() {
      _compareMode = !_compareMode;
      _selectedForCompare.clear();
    });
  }

  void _toggleSelection(String uid) {
    setState(() {
      if (_selectedForCompare.contains(uid)) {
        _selectedForCompare.remove(uid);
      } else if (_selectedForCompare.length < 2) {
        _selectedForCompare.add(uid);
      }
    });
  }

  Future<void> _openComparison() async {
    final uids = _selectedForCompare.toList();
    if (uids.length != 2) return;

    Map<String, dynamic> findData(String uid) {
      for (final doc in _docs) {
        final d = doc.data() ?? {};
        if ((d['applicantUid'] as String?) == uid) return d;
      }
      return {};
    }

    final data1 = findData(uids[0]);
    final data2 = findData(uids[1]);

    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.92,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, scrollCtrl) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 10),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Σύγκριση Υποψηφίων',
                  style: GoogleFonts.sora(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Expanded(
                child: _CompareView(
                  uid1: uids[0],
                  uid2: uids[1],
                  data1: data1,
                  data2: data2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Αιτήσεις',
              style: GoogleFonts.sora(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text),
            ),
            Text(
              widget.jobTitle,
              style: GoogleFonts.dmSans(fontSize: 11, color: AppColors.sub),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              _compareMode ? Icons.close : Icons.compare_arrows_rounded,
            ),
            tooltip: _compareMode ? 'Ακύρωση' : 'Σύγκριση',
            onPressed: _toggleCompareMode,
          ),
        ],
      ),
      body: StreamBuilder<LocalQuerySnapshot>(
        stream: ApplicationRepo.applicantsForJob(widget.jobId),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          _docs = snap.data?.docs ?? [];
          if (_docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.people_outline,
                      size: 52, color: AppColors.border),
                  const SizedBox(height: 12),
                  Text('Κανείς δεν έχει κάνει αίτηση ακόμα',
                      style: GoogleFonts.dmSans(
                          fontSize: 14, color: AppColors.sub)),
                ],
              ),
            );
          }

          return Stack(
            children: [
              ListView.separated(
                padding: EdgeInsets.fromLTRB(
                  16,
                  12,
                  16,
                  // Extra bottom padding when compare button is visible
                  (_compareMode && _selectedForCompare.length == 2) ? 96 : 32,
                ),
                itemCount: _docs.length,
                separatorBuilder: (context2, index) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final data = _docs[i].data() ?? {};
                  final uid = data['applicantUid'] as String? ?? '';
                  final isSelected = _selectedForCompare.contains(uid);
                  final canSelect =
                      isSelected || _selectedForCompare.length < 2;

                  return _ApplicantCard(
                    data: data,
                    appId: _docs[i].id,
                    jobId: widget.jobId,
                    statusOrder: _statusOrder,
                    statusLabel: _statusLabel,
                    statusColor: _statusColor,
                    compareMode: _compareMode,
                    isSelected: isSelected,
                    canSelect: canSelect,
                    onSelectToggle: uid.isNotEmpty
                        ? () => _toggleSelection(uid)
                        : null,
                  );
                },
              ),

              // Floating compare button – appears when exactly 2 are chosen
              if (_compareMode && _selectedForCompare.length == 2)
                Positioned(
                  bottom: 16,
                  left: 16,
                  right: 16,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.compare_arrows_rounded),
                    label: const Text('Σύγκριση 2 υποψηφίων'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7C3AED),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: _openComparison,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Applicant card
// ─────────────────────────────────────────────────────────────────────────────

class _ApplicantCard extends StatefulWidget {
  const _ApplicantCard({
    required this.data,
    required this.appId,
    required this.jobId,
    required this.statusOrder,
    required this.statusLabel,
    required this.statusColor,
    required this.compareMode,
    required this.isSelected,
    required this.canSelect,
    required this.onSelectToggle,
  });

  final Map<String, dynamic> data;
  final String appId;
  final String jobId;
  final List<String> statusOrder;
  final Map<String, String> statusLabel;
  final Map<String, Color> statusColor;
  final bool compareMode;
  final bool isSelected;
  final bool canSelect;
  final VoidCallback? onSelectToggle;

  @override
  State<_ApplicantCard> createState() => _ApplicantCardState();
}

class _ApplicantCardState extends State<_ApplicantCard> {
  bool _expanded = false;
  bool _updatingStatus = false;
  bool _openingChat = false;

  Map<String, dynamic> get _cv =>
      (widget.data['cvSnapshot'] as Map<String, dynamic>?) ?? {};

  @override
  Widget build(BuildContext context) {
    final status = widget.data['status'] as String? ?? 'sent';
    final applicantUid = widget.data['applicantUid'] as String? ?? '';
    final nickname = _cv['nickname'] as String? ??
        widget.data['applicantName'] as String? ??
        'Υποψήφιος';
    final job = _cv['job'] as String? ?? '';
    final bio = _cv['bio'] as String? ?? '';
    final skills = (_cv['skills'] as List?)?.cast<String>() ?? [];
    final phone = _cv['phone'] as String? ?? '';
    final linkedin = _cv['linkedin'] as String? ?? '';
    final appliedAtRaw = widget.data['appliedAt'];
    final appliedAt =
        appliedAtRaw is String ? DateTime.tryParse(appliedAtRaw) : null;

    return Stack(
      children: [
        // ── Card body ────────────────────────────────────────────────────────
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: widget.compareMode && widget.isSelected
                  ? const Color(0xFF7C3AED)
                  : AppColors.border,
              width: widget.compareMode && widget.isSelected ? 2 : 1,
            ),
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
              // Header row
              InkWell(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                onTap: () {
                  if (widget.compareMode) {
                    if (widget.canSelect) {
                      widget.onSelectToggle?.call();
                    }
                  } else {
                    setState(() => _expanded = !_expanded);
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                  child: Row(
                    children: [
                      // Avatar
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: AppColors.accent2,
                        child: Text(
                          nickname.isNotEmpty
                              ? nickname[0].toUpperCase()
                              : '?',
                          style: GoogleFonts.sora(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nickname,
                              style: GoogleFonts.sora(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.text,
                              ),
                            ),
                            if (job.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(job,
                                  style: GoogleFonts.dmSans(
                                      fontSize: 12, color: AppColors.sub)),
                            ],
                            if (appliedAt != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                _formatDate(appliedAt),
                                style: GoogleFonts.dmSans(
                                    fontSize: 10, color: AppColors.sub),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: (widget.statusColor[status] ??
                                      AppColors.primary)
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              widget.statusLabel[status] ?? status,
                              style: GoogleFonts.dmSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: widget.statusColor[status] ??
                                    AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          // Show expand arrow only when NOT in compare mode
                          if (!widget.compareMode)
                            Icon(
                              _expanded
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              color: AppColors.sub,
                              size: 18,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              if (!widget.compareMode && _expanded) ...[
                const Divider(height: 1, color: AppColors.border),

                // CV details
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (bio.isNotEmpty) ...[
                        Text(
                          bio,
                          style: GoogleFonts.dmSans(
                              fontSize: 13,
                              color: AppColors.text,
                              height: 1.4),
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (skills.isNotEmpty) ...[
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: skills
                              .map((s) => Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.accent2,
                                      borderRadius:
                                          BorderRadius.circular(20),
                                    ),
                                    child: Text(s,
                                        style: GoogleFonts.dmSans(
                                            fontSize: 11,
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w500)),
                                  ))
                              .toList(),
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (phone.isNotEmpty)
                        _infoRow(Icons.phone_outlined, phone),
                      if (linkedin.isNotEmpty)
                        _infoRow(Icons.link, linkedin),
                    ],
                  ),
                ),

                // Status change buttons
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Αλλαγή κατάστασης:',
                          style: GoogleFonts.dmSans(
                              fontSize: 11, color: AppColors.sub)),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: widget.statusOrder.map((s) {
                          final isActive = s == status;
                          final color =
                              widget.statusColor[s] ?? AppColors.primary;
                          return GestureDetector(
                            onTap: isActive || _updatingStatus
                                ? null
                                : () async {
                                    setState(
                                        () => _updatingStatus = true);
                                    HapticFeedback.mediumImpact();
                                    await ApplicationRepo.updateStatus(
                                      applicantUid: applicantUid,
                                      jobId: widget.jobId,
                                      status: s,
                                    );
                                    if (s == 'accepted' ||
                                        s == 'rejected') {
                                      try {
                                        final chatRepo = ChatRepo();
                                        final chatId = await chatRepo
                                            .getOrCreateChat(applicantUid);
                                        final jobTitle =
                                            widget.data['jobTitle']
                                                    as String? ??
                                                'τη θέση';
                                        final msg = s == 'accepted'
                                            ? '✅ Η αίτησή σας για "$jobTitle" έγινε δεκτή! Θα επικοινωνήσουμε σύντομα.'
                                            : '❌ Η αίτησή σας για "$jobTitle" δεν προχωράει αυτή τη φορά. Ευχαριστούμε για το ενδιαφέρον σας.';
                                        await chatRepo.sendMessage(
                                            chatId, msg);
                                      } catch (_) {}
                                    }
                                    if (mounted) {
                                      setState(
                                          () => _updatingStatus = false);
                                    }
                                  },
                            child: AnimatedContainer(
                              duration:
                                  const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: isActive
                                    ? color
                                    : color.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                widget.statusLabel[s] ?? s,
                                style: GoogleFonts.dmSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color:
                                      isActive ? Colors.white : color,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),

                // Message button
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _openingChat
                          ? null
                          : () async {
                              setState(() => _openingChat = true);
                              final nav = Navigator.of(context);
                              final chatId = await ChatRepo()
                                  .getOrCreateChat(applicantUid);
                              if (!mounted) return;
                              setState(() => _openingChat = false);
                              nav.push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ChatRoomScreen(chatId: chatId),
                                ),
                              );
                            },
                      icon: _openingChat
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2),
                            )
                          : const Icon(Icons.chat_bubble_outline,
                              size: 16),
                      label: Text('Στείλε μήνυμα',
                          style: GoogleFonts.dmSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side:
                            const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        padding:
                            const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ),

                // Employer private note section
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                  child: Builder(builder: (context) {
                    final employerNote =
                        (widget.data['employerNote'] ?? '').toString().trim();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(height: 1),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.sticky_note_2_outlined,
                                size: 14, color: Color(0xFF7C3AED)),
                            const SizedBox(width: 4),
                            Text(
                              'Ιδιωτική σημείωση',
                              style: GoogleFonts.dmSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF7C3AED),
                                letterSpacing: 0.3,
                              ),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => _editNote(
                                  context, widget.appId, employerNote),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF5F3FF),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                      color: const Color(0xFF7C3AED)
                                          .withValues(alpha: 0.3)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.edit_outlined,
                                        size: 12,
                                        color: Color(0xFF7C3AED)),
                                    const SizedBox(width: 3),
                                    Text(
                                      employerNote.isEmpty
                                          ? 'Προσθήκη'
                                          : 'Επεξεργασία',
                                      style: GoogleFonts.dmSans(
                                          fontSize: 11,
                                          color: const Color(0xFF7C3AED),
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (employerNote.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F3FF),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: const Color(0xFF7C3AED)
                                      .withValues(alpha: 0.2)),
                            ),
                            child: Text(
                              '"$employerNote"',
                              style: GoogleFonts.dmSans(
                                fontSize: 12,
                                color: const Color(0xFF5B21B6),
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ] else
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              'Προσθήκη ιδιωτικής σημείωσης...',
                              style: GoogleFonts.dmSans(
                                  fontSize: 12,
                                  color: AppColors.sub,
                                  fontStyle: FontStyle.italic),
                            ),
                          ),
                      ],
                    );
                  }),
                ),
              ],
            ],
          ),
        ),

        // ── Compare-mode selection indicator ─────────────────────────────────
        if (widget.compareMode)
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: widget.canSelect
                  ? () => widget.onSelectToggle?.call()
                  : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.isSelected
                      ? const Color(0xFF7C3AED)
                      : Colors.white,
                  border: Border.all(
                    color: widget.canSelect
                        ? const Color(0xFF7C3AED)
                        : Colors.grey[400]!,
                    width: 2,
                  ),
                ),
                child: widget.isSelected
                    ? const Icon(Icons.check, size: 14, color: Colors.white)
                    : null,
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _editNote(
      BuildContext context, String appId, String currentNote) async {
    final ctrl = TextEditingController(text: currentNote);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.sticky_note_2_outlined,
                color: Color(0xFF7C3AED), size: 20),
            const SizedBox(width: 8),
            Text('Ιδιωτική σημείωση',
                style: GoogleFonts.sora(
                    fontSize: 16, fontWeight: FontWeight.w700)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Μόνο εσύ βλέπεις αυτή τη σημείωση.',
              style:
                  GoogleFonts.dmSans(fontSize: 12, color: AppColors.sub),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              maxLines: 4,
              maxLength: 300,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'π.χ. Καλή εντύπωση, να καλέσω Παρασκευή...',
                hintStyle:
                    GoogleFonts.dmSans(fontSize: 13, color: AppColors.sub),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide:
                      const BorderSide(color: Color(0xFF7C3AED), width: 1.5),
                ),
              ),
            ),
          ],
        ),
        actions: [
          if (currentNote.isNotEmpty)
            TextButton(
              onPressed: () => Navigator.pop(ctx, ''),
              child:
                  const Text('Διαγραφή', style: TextStyle(color: Colors.red)),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, null),
            child: const Text('Άκυρο'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7C3AED),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Αποθήκευση'),
          ),
        ],
      ),
    );
    ctrl.dispose();

    if (result == null || !context.mounted) return; // cancelled

    try {
      await LocalStore.instance
          .update('applications', appId, {'employerNote': result});
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Σφάλμα: $e')));
      }
    }
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.sub),
          const SizedBox(width: 6),
          Expanded(
            child: Text(text,
                style:
                    GoogleFonts.dmSans(fontSize: 12, color: AppColors.sub)),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    const months = [
      '', 'Ιαν', 'Φεβ', 'Μαρ', 'Απρ', 'Μαΐ', 'Ιουν',
      'Ιουλ', 'Αυγ', 'Σεπ', 'Οκτ', 'Νοε', 'Δεκ'
    ];
    return '${dt.day} ${months[dt.month]} ${dt.year}';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Comparison sheet widgets
// ─────────────────────────────────────────────────────────────────────────────

class _CompareView extends StatelessWidget {
  const _CompareView({
    required this.uid1,
    required this.uid2,
    required this.data1,
    required this.data2,
  });

  final String uid1;
  final String uid2;
  final Map<String, dynamic> data1;
  final Map<String, dynamic> data2;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _CandidateColumn(
            data: data1,
            color: const Color(0xFFC8524A),
          ),
        ),
        Container(width: 1, color: const Color(0xFFE7E5E4)),
        Expanded(
          child: _CandidateColumn(
            data: data2,
            color: const Color(0xFF7C3AED),
          ),
        ),
      ],
    );
  }
}

class _CandidateColumn extends StatelessWidget {
  const _CandidateColumn({required this.data, required this.color});

  final Map<String, dynamic> data;
  final Color color;

  Map<String, dynamic> get _cv =>
      (data['cvSnapshot'] as Map<String, dynamic>?) ?? {};

  @override
  Widget build(BuildContext context) {
    final name = (_cv['nickname'] as String? ??
            data['applicantName'] as String? ??
            'Χρήστης')
        .toString();
    final ratingRaw = data['rating'] ?? _cv['rating'] ?? 0.0;
    final ratingNum =
        ratingRaw is num ? ratingRaw.toDouble() : 0.0;
    final city = (_cv['city'] as String? ?? '').toString();
    final bio = (_cv['bio'] as String? ??
            data['note'] as String? ??
            '')
        .toString();
    final skills =
        (_cv['skills'] as List?)?.cast<String>() ?? <String>[];
    final phone = (_cv['phone'] as String? ?? '').toString();
    final linkedin = (_cv['linkedin'] as String? ?? '').toString();
    final status =
        (data['status'] as String? ?? 'sent').toString();
    final job = (_cv['job'] as String? ?? '').toString();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Name header with color accent
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: color.withValues(alpha: 0.15),
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: GoogleFonts.sora(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  name,
                  style: GoogleFonts.sora(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (job.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    job,
                    style: GoogleFonts.dmSans(
                        fontSize: 11, color: AppColors.sub),
                    textAlign: TextAlign.center,
                  ),
                ],
                if (city.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    '📍 $city',
                    style: GoogleFonts.dmSans(
                        fontSize: 11, color: AppColors.sub),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),

          _row('⭐ Rating',
              ratingNum > 0 ? ratingNum.toStringAsFixed(1) : '-'),
          _row('📋 Κατάσταση', _statusLabel(status)),
          if (phone.isNotEmpty)
            _row('📞 Τηλέφωνο', phone),
          if (linkedin.isNotEmpty)
            _row('🔗 LinkedIn', linkedin),

          if (bio.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Σχετικά',
              style: GoogleFonts.dmSans(
                  fontSize: 11,
                  color: AppColors.sub,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              bio,
              style: GoogleFonts.dmSans(fontSize: 12, height: 1.4),
              maxLines: 6,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (skills.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Δεξιότητες',
              style: GoogleFonts.dmSans(
                  fontSize: 11,
                  color: AppColors.sub,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: skills
                  .map((s) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                              color: color.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          s,
                          style: GoogleFonts.dmSans(
                            fontSize: 11,
                            color: color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.dmSans(
                    fontSize: 11, color: AppColors.sub),
              ),
            ),
            const SizedBox(width: 4),
            Text(
              value,
              style: GoogleFonts.dmSans(
                  fontSize: 11, fontWeight: FontWeight.w700),
              textAlign: TextAlign.end,
            ),
          ],
        ),
      );

  String _statusLabel(String s) => switch (s) {
        'accepted' => '✅ Δεκτή',
        'rejected' => '❌ Απορρίφθηκε',
        'interview' => '🗓 Συνέντευξη',
        'seen' => '👁 Είδαν',
        _ => '⏳ Αναμονή',
      };
}
