import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_language_id/google_mlkit_language_id.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:mixalis_app/features/chat/data/chat_repo.dart';
import 'package:mixalis_app/features/chat/ui/chat_room_screen.dart';
import 'package:mixalis_app/core/widgets/job_timer_widget.dart';
import 'package:mixalis_app/features/job/ui/create_job_post_screen.dart';
import 'package:mixalis_app/app/theme.dart';
import 'package:mixalis_app/core/utils/flags.dart';
import 'package:mixalis_app/l10n/app_localizations.dart';

class JobPostDetailsScreen extends StatefulWidget {
  final DocumentSnapshot<Map<String, dynamic>> doc;
  const JobPostDetailsScreen({super.key, required this.doc});

  @override
  State<JobPostDetailsScreen> createState() => _JobPostDetailsScreenState();
}

class _JobPostDetailsScreenState extends State<JobPostDetailsScreen> {
  String? _translatedTitle;
  String? _translatedDesc;
  bool _isTranslating = false;
  bool _showTranslation = false;

  String s(dynamic v) => (v ?? '').toString().trim();

  String typeLabel(String t) {
    final x = t.trim().toLowerCase();
    if (x == 'hiring') return '📢 Hiring';
    if (x == 'job_seek') return '🔍 Job Seeking';
    return '—';
  }

  String timeAgoFrom(Timestamp? ts, AppLocalizations l10n) {
    if (ts == null) return '';
    final dt = ts.toDate();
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
    final country = s(p['country']);
    final createdBy = s(p['createdBy']);

    final createdAt = p['createdAt'] is Timestamp ? p['createdAt'] as Timestamp : null;
    final timerEnabled = p['timerEnabled'] == true;
    final showTimer = type == 'hiring' && timerEnabled && createdAt != null;

    final location = [
      if (city.isNotEmpty) city,
      if (country.isNotEmpty) country,
    ].join(', ');

    final myUid = FirebaseAuth.instance.currentUser?.uid ?? '';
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
        await widget.doc.reference.delete();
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

          if (showTimer) ...[
            const SizedBox(height: 10),
            Container(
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
                    createdAt: createdAt,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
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
          child: SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: (isMine || myUid.isEmpty) ? null : openChat,
              icon: const Icon(Icons.chat_bubble_outline),
              label: Text(isMine ? 'Δική σου αγγελία' : 'Στείλε μήνυμα'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
    );
  }
}
