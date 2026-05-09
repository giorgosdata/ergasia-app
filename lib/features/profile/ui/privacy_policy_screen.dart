import 'package:flutter/material.dart';
import 'package:mixalis_app/l10n/app_localizations.dart';
import 'package:mixalis_app/services/iubenda/iubenda_config.dart';
import 'package:mixalis_app/core/widgets/iubenda_webview.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.privacyPolicy)),
      body: IubendaConfig.isConfigured
          ? IubendaWebView(
              url: IubendaConfig.privacyPolicyUrl(localeCode: lang),
              configured: true,
            )
          : _StaticPrivacyPolicy(isEl: lang == 'el'),
    );
  }
}

class _StaticPrivacyPolicy extends StatelessWidget {
  const _StaticPrivacyPolicy({required this.isEl});

  final bool isEl;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Text(
        isEl ? _textEl : _textEn,
        style: const TextStyle(fontSize: 14.5, height: 1.45),
      ),
    );
  }

  static const String _textEl = '''
Πολιτική Απορρήτου — RePose

Τελευταία ενημέρωση: 2026-05-08

1. Ποιοι είμαστε
Η εφαρμογή RePose («RePose», «εμείς») ανήκει στον Μιχάλη Τσαπατσή.
Η παρούσα πολιτική περιγράφει ποια προσωπικά δεδομένα συλλέγουμε, γιατί,
πού αποθηκεύονται, και τα δικαιώματά σας σύμφωνα με τον GDPR.

2. Δεδομένα που συλλέγουμε
• Email & κωδικός: για ταυτοποίηση. Ο κωδικός δεν αποθηκεύεται ποτέ σε
  plaintext — η Firebase Authentication τον κρυπτογραφεί.
• Στοιχεία προφίλ: όνομα / όνομα χρήστη, ηλικία, χώρα/πόλη διαμονής, επάγγελμα,
  γλώσσες, φύλο, avatar, status (looking/hiring/private).
• Στοιχεία εργασίας (προαιρετικά): εταιρεία, χώρα/πόλη εργασίας.
• FCM token: μόνο για ειδοποιήσεις push.
• Συγκατάθεση: αποθηκεύουμε ότι αποδεχτήκατε τους Όρους και την Πολιτική
  Απορρήτου, μαζί με χρονοσήμανση και έκδοση εγγράφων.

3. Νομική βάση επεξεργασίας
• Συγκατάθεση (Άρθρο 6(1)(α) GDPR) — για την εγγραφή και τα προαιρετικά
  στατιστικά χρήσης.
• Εκτέλεση σύμβασης (Άρθρο 6(1)(β) GDPR) — για την παροχή της υπηρεσίας.

4. Πού αποθηκεύονται τα δεδομένα
Όλα τα δεδομένα φιλοξενούνται στις υποδομές Google Firebase (servers στην
Ευρώπη — multi-region eur3). Δεν πωλούμε και δεν μοιραζόμαστε δεδομένα με
τρίτους για διαφημιστικούς σκοπούς.

5. Στατιστικά χρήσης & αναφορές σφαλμάτων (προαιρετικά)
Αν δώσετε ρητή συγκατάθεση, μοιραζόμαστε ανώνυμα στατιστικά χρήσης και
αναφορές σφαλμάτων με Firebase Analytics, Crashlytics και Performance, για
βελτίωση της εφαρμογής. Μπορείτε να αλλάξετε επιλογή ανά πάσα στιγμή από
Ρυθμίσεις > Στατιστικά & Σφάλματα.

6. Τα δικαιώματά σας
• Πρόσβαση: προβολή των δεδομένων σας από το προφίλ.
• Διόρθωση: από την οθόνη Επεξεργασία Προφίλ.
• Διαγραφή («δικαίωμα στη λήθη»): Ρυθμίσεις > Διαγραφή Λογαριασμού.
• Περιορισμός: επιλέξτε status «Ιδιωτικός/ή» για να μη λαμβάνετε μηνύματα.
• Φορητότητα: διαθέσιμο κατόπιν αιτήματος.
• Ανάκληση συγκατάθεσης ανά πάσα στιγμή.
• Καταγγελία στην ΑΠΔΠΧ (Αρχή Προστασίας Δεδομένων Προσωπικού Χαρακτήρα).

7. Διατήρηση δεδομένων
Τα δεδομένα διατηρούνται μέχρι να διαγράψετε τον λογαριασμό σας. Μετά τη
διαγραφή, αφαιρούνται οριστικά από Firebase Authentication και Firestore.

8. Ανήλικοι
Η ελάχιστη ηλικία εγγραφής είναι 13 έτη.

9. Επικοινωνία
Για οποιοδήποτε αίτημα σχετικά με προσωπικά δεδομένα, χρησιμοποιήστε την
επιλογή Help / Support στις Ρυθμίσεις της εφαρμογής.

Σημείωση: Η παρούσα πολιτική είναι προσωρινή. Σύντομα θα αντικατασταθεί
από την επίσημη Πολιτική Απορρήτου που φιλοξενείται στο Iubenda.
''';

  static const String _textEn = '''
Privacy Policy — RePose

Last updated: 2026-05-08

1. Who we are
The RePose mobile application ("RePose", "we") is owned by Michalis
Tsapatsis. This policy explains what personal data we collect, why, where
it is stored, and your rights under GDPR.

2. Data we collect
• Email & password: for authentication. The password is never stored in
  plaintext — Firebase Authentication encrypts it.
• Profile data: name / username, age, country and city of residence, occupation,
  spoken languages, gender, avatar, status (looking/hiring/private).
• Work data (optional): company, work country and city.
• FCM token: for push notifications only.
• Consent: we record that you accepted the Terms and Privacy Policy, with
  timestamp and document version.

3. Legal basis
• Consent (GDPR Art. 6(1)(a)) — for registration and optional analytics.
• Performance of a contract (GDPR Art. 6(1)(b)) — to provide the service.

4. Where data is stored
All data is hosted on Google Firebase infrastructure (EU multi-region
eur3). We do not sell or share data with third parties for advertising.

5. Analytics & crash reports (optional)
If you opt in, we share anonymous usage analytics and crash reports with
Firebase Analytics, Crashlytics and Performance, to improve the app. You
can change your choice anytime in Settings > Analytics & Crash Reports.

6. Your rights
• Access — view your data from your profile.
• Rectification — through Edit Profile.
• Erasure ("right to be forgotten") — Settings > Delete Account.
• Restriction — set status to "Private" to stop receiving messages.
• Portability — available on request.
• Withdraw consent at any time.
• Lodge a complaint with your local data protection authority.

7. Data retention
Your data is retained until you delete your account. After deletion, it
is permanently removed from Firebase Authentication and Firestore.

8. Minors
The minimum age for registration is 13 years.

9. Contact
For any data-related request, please use the Help / Support option in
Settings.

Note: This policy is provisional. It will soon be replaced by the
official Privacy Policy hosted on Iubenda.
''';
}
