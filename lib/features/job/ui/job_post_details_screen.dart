import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:ergasiagr/features/report/report_repo.dart';
import 'package:ergasiagr/services/local/local_auth_service.dart';
import 'package:ergasiagr/services/local/local_store.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mlkit_language_id/google_mlkit_language_id.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:ergasiagr/features/applications/data/application_repo.dart';
import 'package:ergasiagr/features/applications/ui/job_applicants_screen.dart';
import 'package:ergasiagr/features/chat/data/chat_repo.dart';
import 'package:ergasiagr/features/chat/ui/chat_room_screen.dart';
import 'package:ergasiagr/core/widgets/job_timer_widget.dart';
import 'package:ergasiagr/features/job/ui/create_job_post_screen.dart';
import 'package:ergasiagr/features/job/data/saved_jobs_repo.dart';
import 'package:ergasiagr/app/theme.dart';
import 'package:ergasiagr/core/utils/flags.dart';
import 'package:ergasiagr/l10n/app_localizations.dart';

class JobPostDetailsScreen extends StatefulWidget {
  final LocalDocSnapshot doc;
  const JobPostDetailsScreen({super.key, required this.doc});

  @override
  State<JobPostDetailsScreen> createState() => _JobPostDetailsScreenState();
}

class _JobPostDetailsScreenState extends State<JobPostDetailsScreen> {
  String? _translatedTitle;
  String? _translatedDesc;
  bool _isTranslating = false;
  bool _showTranslation = false;

  bool _applied = false;
  bool _checkingApplied = true;
  bool _applying = false;
  bool _saved = false;
  bool _checkingSaved = true;
  Map<String, dynamic>? _myUserData;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final uid = LocalAuthService.instance.currentUser?.uid;
    if (uid == null) {
      if (mounted) setState(() => _checkingApplied = false);
      return;
    }
    final jobId = widget.doc.id;
    final results = await Future.wait([
      ApplicationRepo.hasApplied(jobId),
      LocalStore.instance.get('users', uid),
      SavedJobsRepo.isSaved(jobId),
    ]);
    final applied = results[0] as bool;
    final userSnap = results[1] as LocalDocSnapshot;
    final saved = results[2] as bool;
    if (mounted) {
      setState(() {
        _applied = applied;
        _myUserData = userSnap.data();
        _checkingApplied = false;
        _saved = saved;
        _checkingSaved = false;
      });
    }

    // Increment view counter (only for non-owners)
    final createdBy = widget.doc.data()?['createdBy'] as String? ?? '';
    if (uid != createdBy) {
      try {
        await LocalStore.instance.update('job_posts', jobId, {
          'views': FieldValue.increment(1),
        });
      } catch (_) {}
    }
  }

  Future<void> _applyFlow(BuildContext context, String jobId,
      String jobTitle, String employerUid) async {
    HapticFeedback.mediumImpact();
    final cv = (_myUserData?['cv'] as Map<String, dynamic>?) ?? {};
    final skills =
        List<String>.from((cv['skills'] as List?)?.cast<String>() ?? []);
    final bio = cv['bio'] as String? ?? '';

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => _ApplyBottomSheet(
        nickname: _myUserData?['nickname'] as String? ?? 'Χρήστης',
        job: _myUserData?['job'] as String? ?? '',
        bio: bio,
        skills: skills,
        phone: cv['phone'] as String? ?? '',
        linkedin: cv['linkedin'] as String? ?? '',
      ),
    );

    if (confirmed != true) return;
    if (!mounted) return;

    setState(() => _applying = true);
    final snapshot = {
      'nickname': _myUserData?['nickname'] ?? '',
      'job': _myUserData?['job'] ?? '',
      'bio': bio,
      'skills': skills,
      'phone': cv['phone'] ?? '',
      'linkedin': cv['linkedin'] ?? '',
      'portfolio': cv['portfolio'] ?? '',
    };
    await ApplicationRepo.apply(
      jobId: jobId,
      jobTitle: jobTitle,
      employerUid: employerUid,
      cvSnapshot: snapshot,
    );
    if (mounted) {
      setState(() {
        _applying = false;
        _applied = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Η αίτησή σου στάλθηκε!')),
      );
    }
  }

  String s(dynamic v) => (v ?? '').toString().trim();

  Widget _buildBottomButton({
    required BuildContext context,
    required AppLocalizations l10n,
    required String type,
    required String jobId,
    required String jobTitle,
    required bool isMine,
    required String myUid,
    required String createdBy,
    required Future<void> Function() openChat,
  }) {
    // Employer viewing their own hiring post → show applicants
    if (type == 'hiring' && isMine) {
      return ElevatedButton.icon(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => JobApplicantsScreen(
              jobId: jobId,
              jobTitle: jobTitle,
            ),
          ),
        ),
        icon: const Icon(Icons.people_outline),
        label: const Text('Δες Αιτήσεις'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
        ),
      );
    }

    // Job seeker viewing a hiring post → apply button
    if (type == 'hiring' && !isMine && myUid.isNotEmpty) {
      if (_checkingApplied) {
        return ElevatedButton(
          onPressed: null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
          ),
          child: const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
                color: Colors.white, strokeWidth: 2),
          ),
        );
      }
      if (_applied) {
        return ElevatedButton.icon(
          onPressed: null,
          icon: const Icon(Icons.check_circle_outline),
          label: const Text('Αίτηση απεστάλη'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.green,
            foregroundColor: Colors.white,
            disabledBackgroundColor: AppColors.green,
            disabledForegroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
          ),
        );
      }
      // Two buttons: full apply + quick apply
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _applying
                  ? null
                  : () => _applyFlow(context, jobId, jobTitle, createdBy),
              icon: _applying
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.send_outlined),
              label: Text(_applying ? 'Αποστολή...' : 'Υποβολή Αίτησης'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.flash_on_rounded, size: 18),
              label: const Text('Γρήγορη αίτηση'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFC8524A),
                side: const BorderSide(color: Color(0xFFC8524A), width: 1.5),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () => _quickApply(jobId, jobTitle, createdBy),
            ),
          ),
        ],
      );
    }

    // Default: chat button (job_seek posts or guests)
    return ElevatedButton.icon(
      onPressed: (isMine || myUid.isEmpty) ? null : openChat,
      icon: const Icon(Icons.chat_bubble_outline),
      label: Text(isMine ? 'Δική σου αγγελία' : 'Στείλε μήνυμα'),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  Future<void> _quickApply(
      String jobId, String jobTitle, String employerUid) async {
    final uid = LocalAuthService.instance.currentUser?.uid ?? '';
    if (uid.isEmpty) return;

    // Use already-loaded user data (from _loadData)
    final cv = (_myUserData?['cv'] as Map<String, dynamic>?) ?? {};
    final nickname =
        (_myUserData?['nickname'] ?? '').toString();
    final bio = (cv['bio'] ?? '').toString();
    final job = (_myUserData?['job'] ?? '').toString();

    if (!mounted) return;

    // Show confirmation sheet
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDECEA),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.flash_on_rounded,
                      color: Color(0xFFC8524A)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Γρήγορη αίτηση',
                    style: GoogleFonts.sora(
                        fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Η αίτησή σου θα σταλεί με τα παρακάτω στοιχεία:',
              style:
                  GoogleFonts.dmSans(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFDF7F6),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE7E5E4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nickname.isNotEmpty ? nickname : 'Χρήστης',
                    style: GoogleFonts.sora(
                        fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  if (job.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(job,
                        style: GoogleFonts.dmSans(
                            fontSize: 13, color: Colors.black54)),
                  ],
                  if (bio.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      bio,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.dmSans(fontSize: 13),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC8524A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text('Αποστολή αίτησης',
                    style: GoogleFonts.sora(fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Άκυρο'),
              ),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true || !mounted) return;

    // Submit application with bio as note (via cv snapshot)
    try {
      setState(() => _applying = true);
      final snapshot = {
        'nickname': nickname,
        'job': job,
        'bio': bio.isNotEmpty ? bio : 'Αίτηση μέσω γρήγορης αίτησης',
        'skills': (cv['skills'] as List?)?.cast<String>() ?? [],
        'phone': cv['phone'] ?? '',
        'linkedin': cv['linkedin'] ?? '',
        'portfolio': cv['portfolio'] ?? '',
      };
      await ApplicationRepo.apply(
        jobId: jobId,
        jobTitle: jobTitle,
        employerUid: employerUid,
        cvSnapshot: snapshot,
      );
      if (!mounted) return;
      setState(() {
        _applying = false;
        _applied = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Η αίτησή σου στάλθηκε!'),
          backgroundColor: Color(0xFF16A34A),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _applying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Σφάλμα: $e')),
      );
    }
  }

  String typeLabel(String t) {
    final x = t.trim().toLowerCase();
    if (x == 'hiring') return '📢 Hiring';
    if (x == 'job_seek') return '🔍 Job Seeking';
    return '—';
  }

  String timeAgoFrom(String? tsStr, AppLocalizations l10n) {
    if (tsStr == null) return '';
    final dt = DateTime.tryParse(tsStr);
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt);

    if (diff.inMinutes < 1) return l10n.timeJustNow;
    if (diff.inMinutes < 60) return l10n.timeMinutesAgo(diff.inMinutes);
    if (diff.inHours < 24) return l10n.timeHoursAgo(diff.inHours);
    if (diff.inDays < 7) return l10n.timeDaysAgo(diff.inDays);
    final weeks = (diff.inDays / 7).floor();
    if (weeks < 5) return l10n.timeWeeksAgo(weeks);
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  // Χαρτογράφηση locale → TranslateLanguage
  TranslateLanguage _targetLanguage(String langCode) {
    switch (langCode) {
      case 'el': return TranslateLanguage.greek;
      case 'de': return TranslateLanguage.german;
      case 'fr': return TranslateLanguage.french;
      case 'it': return TranslateLanguage.italian;
      case 'es': return TranslateLanguage.spanish;
      case 'pt': return TranslateLanguage.portuguese;
      case 'ru': return TranslateLanguage.russian;
      case 'tr': return TranslateLanguage.turkish;
      case 'ar': return TranslateLanguage.arabic;
      case 'sq': return TranslateLanguage.albanian;
      case 'bg': return TranslateLanguage.bulgarian;
      case 'ro': return TranslateLanguage.romanian;
      case 'en':
      default:   return TranslateLanguage.english;
    }
  }

  // BCP-47 tag → TranslateLanguage (για language identification)
  TranslateLanguage? _bcpToTranslate(String bcp) {
    switch (bcp) {
      case 'el': return TranslateLanguage.greek;
      case 'en': return TranslateLanguage.english;
      case 'de': return TranslateLanguage.german;
      case 'fr': return TranslateLanguage.french;
      case 'it': return TranslateLanguage.italian;
      case 'es': return TranslateLanguage.spanish;
      case 'pt': return TranslateLanguage.portuguese;
      case 'ru': return TranslateLanguage.russian;
      case 'tr': return TranslateLanguage.turkish;
      case 'ar': return TranslateLanguage.arabic;
      case 'sq': return TranslateLanguage.albanian;
      case 'bg': return TranslateLanguage.bulgarian;
      case 'ro': return TranslateLanguage.romanian;
      case 'uk': return TranslateLanguage.ukrainian;
      case 'nl': return TranslateLanguage.dutch;
      case 'pl': return TranslateLanguage.polish;
      case 'cs': return TranslateLanguage.czech;
      case 'hu': return TranslateLanguage.hungarian;
      case 'sv': return TranslateLanguage.swedish;
      case 'da': return TranslateLanguage.danish;
      case 'fi': return TranslateLanguage.finnish;
      case 'no': return TranslateLanguage.norwegian;
      default: return null;
    }
  }

  Future<void> _translate(String title, String desc) async {
    if (_isTranslating) return;

    // Αν ήδη δείχνουμε μετάφραση, επιστρέφουμε στο πρωτότυπο
    if (_showTranslation) {
      setState(() {
        _showTranslation = false;
        _translatedTitle = null;
        _translatedDesc = null;
      });
      return;
    }

    setState(() => _isTranslating = true);

    final appLangCode = Localizations.localeOf(context).languageCode;
    final targetLang = _targetLanguage(appLangCode);

    try {
      // 1. Ανίχνευση γλώσσας κειμένου
      final sampleText = (title.isNotEmpty ? title : desc).substring(
        0,
        (title.isNotEmpty ? title : desc).length.clamp(0, 200),
      );

      final languageIdentifier = LanguageIdentifier(confidenceThreshold: 0.5);
      final detectedBcp = await languageIdentifier.identifyLanguage(sampleText);
      await languageIdentifier.close();

      final sourceLang = _bcpToTranslate(detectedBcp);

      // 2. Αν δεν αναγνωρίστηκε γλώσσα, fallback σε English ως source
      final resolvedSource = sourceLang ?? TranslateLanguage.english;

      // 3. Αν το κείμενο είναι ήδη στη γλώσσα της app, δεν χρειάζεται μετάφραση
      if (resolvedSource == targetLang) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context)!.alreadyInAppLanguage),
              duration: const Duration(seconds: 2),
            ),
          );
          setState(() => _isTranslating = false);
        }
        return;
      }

      // 4. Μετάφραση
      final translator = OnDeviceTranslator(
        sourceLanguage: resolvedSource,
        targetLanguage: targetLang,
      );

      // Κατεβάζει το model αυτόματα αν δεν υπάρχει
      final modelManager = OnDeviceTranslatorModelManager();
      final sourceDownloaded = await modelManager.isModelDownloaded(resolvedSource.bcpCode);
      final targetDownloaded = await modelManager.isModelDownloaded(targetLang.bcpCode);
      if (!sourceDownloaded) {
        await modelManager.downloadModel(resolvedSource.bcpCode);
      }
      if (!targetDownloaded) {
        await modelManager.downloadModel(targetLang.bcpCode);
      }

      final tTitle = title.isNotEmpty ? await translator.translateText(title) : '';
      final tDesc = desc.isNotEmpty ? await translator.translateText(desc) : '';

      await translator.close();

      if (mounted) {
        setState(() {
          _translatedTitle = tTitle;
          _translatedDesc = tDesc;
          _isTranslating = false;
          _showTranslation = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isTranslating = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${AppLocalizations.of(context)!.errGeneric}: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = widget.doc.data() ?? {};

    final title = s(p['title']);
    final desc = s(p['description']);
    final type = s(p['type']).toLowerCase();
    final authorName = s(p['authorName']);
    final company = s(p['company']);
    final city = s(p['city']);
    final salary = s(p['salary']);
    final country = s(p['country']);
    final createdBy = s(p['createdBy']);

    final createdAt = p['createdAt'] is String ? p['createdAt'] as String : null;
    final expiresAtRaw = p['expiresAt'];
    final expiresAt = expiresAtRaw is String ? DateTime.tryParse(expiresAtRaw) : null;
    final nowDt = DateTime.now();
    final isExpired = expiresAt != null && expiresAt.isBefore(nowDt);
    final daysLeft = expiresAt != null ? expiresAt.difference(nowDt).inDays : null;
    final isExpiringSoon = daysLeft != null && daysLeft >= 0 && daysLeft <= 3 && !isExpired;
    final timerEnabled = p['timerEnabled'] == true;
    final showTimer = type == 'hiring' && timerEnabled && createdAt != null;

    final location = [
      if (city.isNotEmpty) city,
      if (country.isNotEmpty) country,
    ].join(', ');

    final views = (p['views'] as num?)?.toInt() ?? 0;

    final myUid = LocalAuthService.instance.currentUser?.uid ?? '';
    final isMine = myUid.isNotEmpty && createdBy.isNotEmpty && myUid == createdBy;

    final hasContent = title.isNotEmpty || desc.isNotEmpty;

    Future<void> openChat() async {
      if (createdBy.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.jobAuthorNotFound)),
        );
        return;
      }

      if (isMine) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.ownPost)),
        );
        return;
      }

      try {
        final chatId = await ChatRepo().getOrCreateChat(createdBy);
        if (!context.mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ChatRoomScreen(chatId: chatId)),
        );
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error opening chat: $e')),
        );
      }
    }

    Future<void> deletePost() async {
      final ok = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(l10n.jobDeleteTitle),
          content: Text(l10n.jobDeleteBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text(l10n.delete),
            ),
          ],
        ),
      );
      if (ok == true) {
        await LocalStore.instance.delete('job_posts', widget.doc.id);
        if (!context.mounted) return;
        Navigator.pop(context);
      }
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2A7B9B), Color(0xFF57C785)],
        ),
      ),
      child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(l10n.jobPost),
        actions: [
          if (isMine) ...[
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: l10n.edit,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CreateJobPostScreen(doc: widget.doc),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: l10n.delete,
              onPressed: deletePost,
            ),
          ],
          if (myUid.isNotEmpty && !isMine)
            IconButton(
              icon: Icon(_saved ? Icons.bookmark : Icons.bookmark_border_outlined),
              tooltip: _saved ? 'Αποθηκευμένο' : 'Αποθήκευση',
              color: _saved ? const Color(0xFFC8524A) : null,
              onPressed: () async {
                final jobId = widget.doc.id;
                final data = widget.doc.data() ?? {};
                if (_saved) {
                  await SavedJobsRepo.unsave(jobId);
                } else {
                  await SavedJobsRepo.save(jobId, data);
                }
                if (mounted) setState(() => _saved = !_saved);
              },
            ),
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Κοινοποίηση',
            onPressed: () async {
              HapticFeedback.lightImpact();
              final shareDesc = desc.length > 200
                  ? '${desc.substring(0, 200)}...'
                  : desc;
              final text =
                  '$title\n$company\n📍 $city\n\n$shareDesc\n\nΒρέθηκε στο ergasia.gr';
              await Share.share(text, subject: title);
            },
          ),
          if (!isMine && myUid.isNotEmpty)
            PopupMenuButton<String>(
              onSelected: (v) async {
                if (v == 'report') {
                  final reasons = [
                    'Παραπλανητικό περιεχόμενο',
                    'Spam',
                    'Δεν είναι αγγελία',
                    'Ανάρμοστο περιεχόμενο',
                    'Άλλο',
                  ];
                  String selectedReason = reasons.first;
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Αναφορά αγγελίας'),
                      content: StatefulBuilder(
                        builder: (ctx, setLocal) => DropdownButtonFormField<String>(
                          initialValue: selectedReason,
                          items: reasons.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                          onChanged: (v) { selectedReason = v ?? selectedReason; setLocal(() {}); },
                          decoration: const InputDecoration(labelText: 'Λόγος'),
                        ),
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Ακύρωση')),
                        TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Αποστολή')),
                      ],
                    ),
                  );
                  if (ok == true && context.mounted) {
                    try {
                      final repo = ReportRepo();
                      await repo.reportJobPost(
                        postId: widget.doc.id,
                        postOwnerUid: createdBy,
                        reason: selectedReason,
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Η αναφορά στάλθηκε. Ευχαριστούμε!')),
                      );
                    } catch (_) {}
                  }
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'report', child: Text('Αναφορά αγγελίας')),
              ],
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Type + date
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  typeLabel(type),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const Spacer(),
              if (createdAt != null)
                Text(
                  timeAgoFrom(createdAt, l10n),
                  style: TextStyle(color: Colors.black.withOpacity(0.6)),
                ),
            ],
          ),

          if (isExpired) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.timer_off_outlined, color: Colors.red, size: 18),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Η αγγελία έχει λήξει',
                      style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                  ),
                  if (isMine)
                    GestureDetector(
                      onTap: () async {
                        await LocalStore.instance.update('job_posts', widget.doc.id, {
                          'expiresAt': DateTime.now().add(const Duration(days: 30)).toIso8601String(),
                          'isActive': true,
                        });
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Η αγγελία ανανεώθηκε για 30 μέρες!')),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'Ανανέωση',
                          style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],

          if (isExpiringSoon && !isMine) ...[
            const SizedBox(height: 10),
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFF59E0B)),
              ),
              child: Row(
                children: [
                  const Text('⏰', style: TextStyle(fontSize: 18)),
                  const SizedBox(width: 8),
                  Text(
                    daysLeft == 0
                        ? 'Η αγγελία λήγει σήμερα!'
                        : 'Η αγγελία λήγει σε $daysLeft μέρ${daysLeft == 1 ? "α" : "ες"}',
                    style: GoogleFonts.dmSans(fontWeight: FontWeight.w600, color: const Color(0xFFB45309)),
                  ),
                ],
              ),
            ),
          ],

          if (showTimer) ...[
            const SizedBox(height: 10),
            Builder(builder: (context) {
              final createdAtDt = DateTime.tryParse(createdAt!);
              if (createdAtDt == null) return const SizedBox.shrink();
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B5E20),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.timer_outlined, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Επόμενη ανανέωση σε ',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ),
                    JobTimerWidget(
                      createdAt: createdAtDt,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],

          if (isMine) ...[
            const SizedBox(height: 10),
            _StatsBanner(
              jobId: widget.doc.id,
              views: views,
            ),
          ],

          const SizedBox(height: 14),

          // Title
          Text(
            title.isEmpty ? '(No title)' : title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),

          // Translated title
          if (_showTranslation && (_translatedTitle ?? '').isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              _translatedTitle!,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryBlue,
              ),
            ),
          ],

          const SizedBox(height: 10),

          if (authorName.isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                if (countryToFlagEmoji(country).isNotEmpty) ...[
                  Text(countryToFlagEmoji(country), style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    l10n.jobsByAuthor(authorName),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Colors.black.withOpacity(0.75),
                    ),
                  ),
                ),
              ],
            ),
          ],

          if (type == 'hiring' && company.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.business, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    company,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ],

          if (location.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    location,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ],

          if (salary.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.euro_outlined, size: 18),
                const SizedBox(width: 8),
                Text(
                  salary,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: Color(0xFFC8524A),
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),

          // Description
          Text(
            desc.isEmpty ? '—' : desc,
            style: const TextStyle(fontSize: 15.5, height: 1.35, fontWeight: FontWeight.w600),
          ),

          // Translated description
          if (_showTranslation && (_translatedDesc ?? '').isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.tint,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.accentGreen.withOpacity(0.30)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.translate, size: 14, color: AppColors.deepTeal),
                      const SizedBox(width: 4),
                      Text(
                        l10n.translate,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepTeal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _translatedDesc!,
                    style: const TextStyle(fontSize: 15.5, height: 1.35),
                  ),
                ],
              ),
            ),
          ],

          // Translate button
          if (hasContent) ...[
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: _isTranslating
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: 8),
                        Text(l10n.translating, style: const TextStyle(fontSize: 13)),
                      ],
                    )
                  : FilledButton.icon(
                      onPressed: () => _translate(title, desc),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      ),
                      icon: Icon(
                        _showTranslation ? Icons.close : Icons.translate,
                        size: 16,
                      ),
                      label: Text(
                        _showTranslation ? l10n.original : l10n.translate,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
            ),
          ],

          const SizedBox(height: 90),
        ],
      ),

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          child: _buildBottomButton(
            context: context,
            l10n: l10n,
            type: type,
            jobId: widget.doc.id,
            jobTitle: title,
            isMine: isMine,
            myUid: myUid,
            createdBy: createdBy,
            openChat: openChat,
          ),
        ),
      ),
    ),
    );
  }
}

// ── Stats banner (owner only) ─────────────────────────────────────────────────

class _StatsBanner extends StatefulWidget {
  final String jobId;
  final int views;
  const _StatsBanner({required this.jobId, required this.views});

  @override
  State<_StatsBanner> createState() => _StatsBannerState();
}

class _StatsBannerState extends State<_StatsBanner> {
  int _applications = 0;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final snap = await LocalStore.instance.query(
        'applications',
        whereField: 'jobId',
        whereValue: widget.jobId,
      );
      if (mounted) {
        setState(() {
          _applications = snap.docs.length;
          _loaded = true;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loaded = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFDECEA),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFED7AA), width: 1.5),
      ),
      child: Row(
        children: [
          _stat('👁', widget.views.toString(), 'Προβολές'),
          const SizedBox(width: 16),
          _stat('📩', _loaded ? _applications.toString() : '…', 'Αιτήσεις'),
        ],
      ),
    );
  }

  Widget _stat(String emoji, String value, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1C1917),
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: Color(0xFF78716C)),
            ),
          ],
        ),
      ],
    );
  }
}

// ── Apply confirmation bottom sheet ──────────────────────────────────────────

class _ApplyBottomSheet extends StatelessWidget {
  const _ApplyBottomSheet({
    required this.nickname,
    required this.job,
    required this.bio,
    required this.skills,
    required this.phone,
    required this.linkedin,
  });

  final String nickname;
  final String job;
  final String bio;
  final List<String> skills;
  final String phone;
  final String linkedin;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          Text(
            'Υποβολή Αίτησης',
            style: GoogleFonts.sora(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.text),
          ),
          const SizedBox(height: 4),
          Text(
            'Αυτά τα στοιχεία θα σταλούν στον εργοδότη:',
            style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.sub),
          ),
          const SizedBox(height: 14),

          // CV preview card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nickname,
                    style: GoogleFonts.sora(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text)),
                if (job.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(job,
                      style: GoogleFonts.dmSans(
                          fontSize: 12, color: AppColors.sub)),
                ],
                if (bio.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(bio,
                      style: GoogleFonts.dmSans(
                          fontSize: 12,
                          color: AppColors.text,
                          height: 1.4)),
                ],
                if (skills.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: skills
                        .map((s) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.accent2,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(s,
                                  style: GoogleFonts.dmSans(
                                      fontSize: 11,
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w500)),
                            ))
                        .toList(),
                  ),
                ],
                if (phone.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  _row(Icons.phone_outlined, phone),
                ],
                if (linkedin.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  _row(Icons.link, linkedin),
                ],
                if (bio.isEmpty && skills.isEmpty && phone.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Συμπλήρωσε το βιογραφικό σου στο Προφίλ για καλύτερα αποτελέσματα.',
                      style: GoogleFonts.dmSans(
                          fontSize: 11, color: AppColors.sub),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.sub,
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  child: Text('Ακύρωση',
                      style: GoogleFonts.dmSans(
                          fontSize: 14, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  child: Text('Υποβολή',
                      style: GoogleFonts.dmSans(
                          fontSize: 14, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String text) => Row(
        children: [
          Icon(icon, size: 13, color: AppColors.sub),
          const SizedBox(width: 5),
          Expanded(
            child: Text(text,
                style: GoogleFonts.dmSans(
                    fontSize: 11, color: AppColors.sub),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ),
        ],
      );
}
