import 'package:flutter/material.dart';
import 'package:mixalis_app/l10n/app_localizations.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEl = Localizations.localeOf(context).languageCode == 'el';

    return Scaffold(
      appBar: AppBar(title: Text(l10n.privacyPolicy)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Text(
          isEl ? _textEl : _textEn,
          style: const TextStyle(fontSize: 14.5, height: 1.45),
        ),
      ),
    );
  }

  static const String _textEl = '''
ΠΡΟΣΤΑΣΙΑ ΠΡΟΣΩΠΙΚΩΝ ΔΕΔΟΜΕΝΩΝ ΚΑΙ ΠΟΛΙΤΙΚΗ ΑΠΟΡΡΗΤΟΥ

Τελευταία ενημέρωση: 2026-05-23 — Έκδοση 1.1.0

Η προστασία των προσωπικών δεδομένων αποτελεί πρωταρχικής σημασίας για την
εφαρμογή «RePose» και για αυτόν τον λόγο η εφαρμογή είναι εναρμονισμένη με
τον Γενικό Κανονισμό Προστασίας Δεδομένων της ΕΕ (ΕΕ) 2016/679 (GDPR) και
με τον ελληνικό Νόμο 4624/2019. Με τον όρο «προσωπικά δεδομένα» νοούνται
όλες οι πληροφορίες που οδηγούν σε ταυτοποίηση φυσικού προσώπου, όπως
ονοματεπώνυμο, όνομα χρήστη, ηλεκτρονικό ταχυδρομείο, στοιχεία
επικοινωνίας ή άλλες πληροφορίες που παρέχει ο χρήστης.

Η εφαρμογή λειτουργεί και υποστηρίζεται από τον Μιχάλη Τσαπατσή, με
ΑΦΜ [Συμπληρώνεται], κάτοικο Γερμανίας, διεύθυνση [Συμπληρώνεται], με
email επικοινωνίας michalis.tsapatsis@gmail.com.

Συλλογή & Επεξεργασία Προσωπικών Δεδομένων

Η εφαρμογή «RePose» επεξεργάζεται μόνο τα προσωπικά δεδομένα που ο ίδιος
ο χρήστης παρέχει με ρητή συγκατάθεση, κατά τη δημιουργία λογαριασμού και
την επεξεργασία του προφίλ του στην πλατφόρμα. Συγκεκριμένα, κατά την
εγγραφή, ζητούνται:

• διεύθυνση ηλεκτρονικού ταχυδρομείου και κωδικός πρόσβασης
  (ο κωδικός κρυπτογραφείται από τη Firebase Authentication — δεν τον
  βλέπουμε ποτέ σε plaintext)
• όνομα χρήστη, ηλικία, φύλο
• χώρα καταγωγής, χώρα και πόλη διαμονής
• ιδιότητα (αναζητώ εργασία / προσφέρω εργασία / ιδιωτικός), επάγγελμα,
  ομιλούμενες γλώσσες, avatar
• προαιρετικά: εταιρεία, χώρα και πόλη εργασίας
• τεχνικά αναγνωριστικά της συσκευής (FCM token) μόνο για push
  ειδοποιήσεις
• καταγραφή της συγκατάθεσης (χρονοσήμανση + έκδοση Όρων και Πολιτικής
  Απορρήτου) ως απόδειξη ότι ο χρήστης αποδέχτηκε τα παρόντα κείμενα

Κάθε χρήστης κατά την εγγραφή του δεσμεύεται ότι είναι άνω των 13 ετών.
Τα προσωπικά δεδομένα αποτελούν το προφίλ του χρήστη, μπορούν να
τροποποιηθούν οποτεδήποτε από τον ίδιο και είναι προσβάσιμα στους άλλους
χρήστες της πλατφόρμας. Νομική βάση επεξεργασίας: η συγκατάθεση του
χρήστη, κατ' άρθρο 6 παρ. 1 στοιχ. α' GDPR, και η εκτέλεση σύμβασης
παροχής υπηρεσιών, κατ' άρθρο 6 παρ. 1 στοιχ. β' GDPR. Η πλατφόρμα δεν
φέρει ευθύνη για την εγκυρότητα των πληροφοριών που οι χρήστες αναρτούν
για τον εαυτό τους ή για τις θέσεις εργασίας — δεν προβαίνει σε
επαλήθευση του περιεχομένου.

Σκοπός της συλλογής και επεξεργασίας των προσωπικών δεδομένων

Η εφαρμογή «RePose» έχει ως στόχο την ανταλλαγή πληροφοριών μεταξύ
χρηστών σχετικά με θέσεις εργασίας και επαγγελματικές ευκαιρίες ανά τον
κόσμο, ώστε οι χρήστες να λαμβάνουν γνώση των συνθηκών εργασίας και να
έχουν τη δυνατότητα να διεκδικήσουν στοχευμένα μια θέση. Για τον σκοπό
αυτό, τα προσωπικά δεδομένα που συλλέγονται είναι αυτά που είναι
απολύτως αναγκαία για τη λειτουργία της υπηρεσίας — αναζήτηση χρηστών
με βάση χώρα, ιδιότητα, ομιλούμενες γλώσσες, καθώς και αποστολή
μηνυμάτων και αξιολογήσεων μεταξύ τους.

Χρόνος διατήρησης των δεδομένων

Τα προσωπικά δεδομένα του χρήστη διατηρούνται για όσο χρονικό διάστημα
παραμένει ενεργός ο λογαριασμός του στην πλατφόρμα. Με τη διαγραφή του
λογαριασμού (Ρυθμίσεις → Διαγραφή Λογαριασμού) διαγράφονται οριστικά
από τη Firebase Authentication και το Cloud Firestore: το προφίλ, οι
αγγελίες, τα μηνύματα, οι αξιολογήσεις και η λίστα αποκλεισμών. Σε
περίπτωση που εκκρεμεί δικαστική διένεξη ή υφίσταται νομική υποχρέωση
τήρησης (π.χ. φορολογικός έλεγχος), τα απολύτως αναγκαία δεδομένα για
την υπεράσπιση νομίμων αξιώσεων διατηρούνται μέχρι την οριστική λήξη
της διένεξης ή τη λήξη της νόμιμης υποχρέωσης — χωρίς να
χρησιμοποιούνται για άλλο σκοπό.

Διαβίβαση και αποθήκευση των προσωπικών δεδομένων

Όλα τα δεδομένα φιλοξενούνται στις υποδομές της Google (Firebase /
Google Cloud Platform), σε διακομιστές εντός Ευρωπαϊκής Ένωσης, στην
περιοχή multi-region «eur3» (Βέλγιο και Κάτω Χώρες), με Cloud Functions
στο «europe-west1». Η εφαρμογή δεν μεταβιβάζει προσωπικά δεδομένα σε
τρίτους για διαφημιστικούς ή εμπορικούς σκοπούς. Δεν χρησιμοποιεί
διαφημίσεις, ούτε εξατομικευμένη στόχευση χρηστών.

Εκτελούντες την επεξεργασία (υπεργολάβοι — Άρθρο 28 GDPR):

• Google Ireland Ltd. — Firebase Authentication, Cloud Firestore, Cloud
  Functions, Cloud Messaging (FCM), Cloud Storage, App Check,
  Crashlytics, Analytics, Performance Monitoring. Έδρα: Ιρλανδία.
  Συμβατικά τυπικά ρήτρες της ΕΕ ισχύουν για τυχόν μεταφορά εκτός ΕΕ.
• Apple Distribution International Ltd. — διανομή της εφαρμογής μέσω
  App Store (μόνο για χρήστες iOS) και πιστοποιητικά push (APNs).
  Έδρα: Ιρλανδία.
• Google Ireland Ltd. — διανομή της εφαρμογής μέσω Google Play (μόνο
  για χρήστες Android).

Τα ως άνω πρόσωπα ενεργούν ως εκτελούντες την επεξεργασία για
λογαριασμό μας, με βάση συμβατικές δεσμεύσεις και τα Standard
Contractual Clauses της ΕΕ.

Η εφαρμογή μπορεί να αποκαλύψει προσωπικά δεδομένα σε αρμόδιες
αστυνομικές ή δικαστικές αρχές, εφόσον αυτό απαιτηθεί από νόμιμη
απαίτηση ή δικαστική απόφαση.

Δικαιώματα του υποκειμένου των προσωπικών δεδομένων

Το υποκείμενο των προσωπικών δεδομένων έχει τα ακόλουθα δικαιώματα,
σύμφωνα με τα άρθρα 15-22 GDPR:

• Πρόσβαση — να ενημερωθεί ποιά δεδομένα τηρούμε γι' αυτό και πώς
  χρησιμοποιούνται. Τα βασικά δεδομένα είναι ορατά στο προφίλ του.
• Διόρθωση — να διορθώνει ή να επικαιροποιεί τα δεδομένα από την οθόνη
  Επεξεργασία Προφίλ.
• Διαγραφή («δικαίωμα στη λήθη») — με μία ενέργεια από Ρυθμίσεις →
  Διαγραφή Λογαριασμού.
• Περιορισμός επεξεργασίας — επιλέγοντας την ιδιότητα «Ιδιωτικός/ή»,
  ώστε να μην εμφανίζεται σε αναζητήσεις και να μην λαμβάνει μηνύματα.
• Φορητότητα δεδομένων (Άρθρο 20 GDPR) — με το πάτημα του κουμπιού
  «Κατέβασε τα δεδομένα μου» (Ρυθμίσεις) ο χρήστης λαμβάνει αμέσως
  πλήρες αντίγραφο του προφίλ, των αγγελιών, των μηνυμάτων, των
  αξιολογήσεων και της λίστας αποκλεισμών του, σε μορφή JSON. Η
  λειτουργία περιορίζεται σε 1 αίτημα ανά ώρα και 5 ανά 24 ώρες για
  αποφυγή κατάχρησης.
• Ανάκληση συγκατάθεσης — ανά πάσα στιγμή, χωρίς αυτό να επηρεάζει τη
  νομιμότητα της επεξεργασίας που έλαβε χώρα πριν την ανάκληση.
• Καταγγελία στην εποπτική αρχή — βλ. ενότητα «Δικαίωμα καταγγελίας».

Για οποιοδήποτε αίτημα που σχετίζεται με τα προσωπικά σου δεδομένα
μπορείς να επικοινωνήσεις στο michalis.tsapatsis@gmail.com ή μέσω της
επιλογής Ρυθμίσεις → Βοήθεια / Υποστήριξη. Τα δικαιώματα του υποκειμένου
μπορούν να περιορίζονται όταν προβλέπεται περιορισμός από το νόμο.

Στατιστικά χρήσης και αναφορές σφαλμάτων (προαιρετικά)

Εφόσον ο χρήστης δώσει ρητή συγκατάθεση κατά την πρώτη εκκίνηση ή
αργότερα από τις Ρυθμίσεις, η εφαρμογή στέλνει ανώνυμα στατιστικά
χρήσης και αναφορές σφαλμάτων στα Firebase Analytics, Crashlytics και
Performance Monitoring, αποκλειστικά για βελτίωση της εφαρμογής. Η
συγκατάθεση μπορεί να ανακληθεί οποτεδήποτε από τις Ρυθμίσεις →
Στατιστικά & Σφάλματα. Δεν χρησιμοποιούνται κανενός είδους διαφημιστικά
αναγνωριστικά (advertising ID), δεν γίνεται cross-app tracking, και δεν
γίνεται πώληση δεδομένων σε τρίτους.

Η εφαρμογή είναι αμιγώς εφαρμογή κινητού (Android / iOS) και δεν
χρησιμοποιεί cookies — δεν υπάρχει web-based περιήγηση εντός της
εφαρμογής.

Ασφάλεια δεδομένων (Άρθρο 32 GDPR)

Η εφαρμογή εφαρμόζει κατάλληλα τεχνικά και οργανωτικά μέτρα
ασφαλείας: κρυπτογράφηση των κωδικών πρόσβασης από τη Firebase
Authentication, κρυπτογράφηση κατά τη μεταφορά (TLS 1.2+),
κρυπτογράφηση κατά την ηρεμία (encrypted-at-rest στις υποδομές της
Google), Firebase App Check για αποκλεισμό μη εξουσιοδοτημένων
κλήσεων στο backend, και Firestore Security Rules ώστε κάθε χρήστης
να έχει πρόσβαση μόνο στα δικά του δεδομένα.

Δικαίωμα καταγγελίας

Εάν το υποκείμενο των προσωπικών δεδομένων θεωρεί ότι προσβάλλονται τα
δικαιώματά του, μπορεί να απευθυνθεί στην Αρχή Προστασίας Δεδομένων
Προσωπικού Χαρακτήρα και να υποβάλει καταγγελία. Η ΑΠΔΠΧ εδρεύει στη
Λεωφόρο Κηφισίας 1-3, Αθήνα ΤΚ 11523, τηλ.: +30 210 6475600, email:
contact@dpa.gr.

Εφόσον ο χρήστης διαμένει σε άλλο κράτος-μέλος της ΕΕ, μπορεί
εναλλακτικά να απευθυνθεί στην εθνική του εποπτική αρχή προστασίας
δεδομένων.

Αλλαγές στην παρούσα Πολιτική

Η παρούσα Πολιτική Απορρήτου ενδέχεται να επικαιροποιείται. Σε
ουσιώδεις αλλαγές, ο χρήστης θα ενημερωθεί εντός της εφαρμογής και θα
του ζητηθεί να αποδεχθεί εκ νέου την ενημερωμένη έκδοση πριν συνεχίσει
τη χρήση.
''';

  static const String _textEn = '''
PRIVACY POLICY — RePose

Last updated: 2026-05-23 — Version 1.1.0

Protection of personal data is of paramount importance for the «RePose»
mobile application. For this reason, the application is aligned with
the EU General Data Protection Regulation (EU) 2016/679 (GDPR) and
the Greek Law 4624/2019. «Personal data» means any information that
can identify a natural person, such as name, username, email address,
contact information or other information provided by the user.

The application is operated by Michalis Tsapatsis, VAT
[To be filled in], residing in Germany, address [To be filled in],
contact email: michalis.tsapatsis@gmail.com.

Collection & Processing of Personal Data

«RePose» processes only the personal data that the user provides with
explicit consent during account creation and profile editing.
Specifically, during sign-up we ask for:

• email address and password (the password is encrypted by Firebase
  Authentication — we never see it in plaintext)
• username, age, gender
• country of origin, country and city of residence
• status (looking for work / hiring / private), occupation, spoken
  languages, avatar
• optional: company, country and city of work
• device technical identifiers (FCM token) — used only to deliver push
  notifications
• consent record (timestamp + version of accepted Terms and Privacy
  Policy) as proof that the user accepted these documents

By signing up, each user confirms they are at least 13 years old.
Personal data forms the user's profile, can be modified by the user
at any time, and is visible to other users of the platform. Legal
basis of processing: the user's consent under Art. 6(1)(a) GDPR, and
performance of a service contract under Art. 6(1)(b) GDPR. The
platform does not verify the accuracy of information that users post
about themselves or their job listings.

Purpose of Collection and Processing

«RePose» enables users to exchange information about jobs and
professional opportunities worldwide, so that users can become aware
of working conditions and pursue specific positions in a targeted
way. For this purpose, the personal data we collect is what is
strictly necessary for the operation of the service — searching for
users by country, status, spoken languages, and exchanging messages
and ratings between them.

Data Retention

Personal data is retained for as long as the account remains active.
When the user deletes their account (Settings → Delete Account), all
data is permanently removed from Firebase Authentication and Cloud
Firestore: profile, listings, messages, ratings and the block list.
If a legal dispute is pending or there is a statutory obligation to
retain (e.g. tax audit), the minimum data necessary for the
establishment, exercise or defense of legal claims is retained until
the dispute or legal obligation is resolved — and is not used for
any other purpose.

Transfer and Storage of Personal Data

All data is hosted on Google (Firebase / Google Cloud Platform)
infrastructure, on servers within the European Union, in the
multi-region «eur3» (Belgium and the Netherlands), with Cloud
Functions in «europe-west1». The application does not transfer
personal data to third parties for advertising or commercial
purposes. The application does not display any advertising and does
not perform any personalized targeting.

Sub-processors (Art. 28 GDPR):

• Google Ireland Ltd. — Firebase Authentication, Cloud Firestore,
  Cloud Functions, Cloud Messaging (FCM), Cloud Storage, App Check,
  Crashlytics, Analytics, Performance Monitoring. Based in Ireland.
  EU Standard Contractual Clauses apply for any transfer outside the
  EU.
• Apple Distribution International Ltd. — distribution of the app
  through the App Store (iOS users only) and push notification
  certificates (APNs). Based in Ireland.
• Google Ireland Ltd. — distribution of the app through Google Play
  (Android users only).

The above act as data processors on our behalf, under contractual
obligations and EU Standard Contractual Clauses.

The application may disclose personal data to competent police or
judicial authorities, where required by lawful demand or court order.

Rights of the Data Subject

The data subject has the following rights under Articles 15-22 GDPR:

• Access — to know what data we hold about them and how it is used.
  Core data is visible on the user's profile.
• Rectification — through the Edit Profile screen.
• Erasure ("right to be forgotten") — in one step from Settings →
  Delete Account.
• Restriction of processing — by setting status to "Private", so the
  profile does not appear in searches and cannot receive messages.
• Data portability (Art. 20 GDPR) — by tapping "Download my data" in
  Settings, the user immediately receives a full copy of their
  profile, listings, messages, ratings and block list, as a JSON
  file. The feature is rate-limited to 1 request per hour and 5 per
  24 hours to prevent abuse.
• Withdraw consent — at any time, without affecting the lawfulness
  of processing carried out before withdrawal.
• Lodge a complaint with the supervisory authority — see the
  "Right to Lodge a Complaint" section.

For any data-related request, contact michalis.tsapatsis@gmail.com or
use Settings → Help / Support inside the app. Data subject rights can
be restricted where the law provides for such restriction.

Analytics and Crash Reports (optional)

With the user's explicit consent given on first launch or later from
Settings, the application sends anonymous usage analytics and crash
reports to Firebase Analytics, Crashlytics and Performance Monitoring,
solely to improve the app. Consent can be withdrawn at any time from
Settings → Analytics & Crash Reports. The app does not use any
advertising identifier, does not perform any cross-app tracking, and
does not sell data to third parties.

The application is a mobile app (Android / iOS) and does not use
cookies — there is no web-based browsing inside the app.

Data Security (Art. 32 GDPR)

The app applies appropriate technical and organizational security
measures: password encryption by Firebase Authentication, encryption
in transit (TLS 1.2+), encryption at rest on Google infrastructure,
Firebase App Check to block unauthorized backend calls, and Firestore
Security Rules so that each user can only access their own data.

Right to Lodge a Complaint

If the data subject considers that their rights are violated, they
may address the Hellenic Data Protection Authority and file a
complaint. The HDPA is located at 1-3 Kifisias Avenue, Athens 11523,
Greece, tel.: +30 210 6475600, email: contact@dpa.gr.

If the user resides in another EU member state, they may
alternatively address their own national data protection authority.

Changes to this Policy

This Privacy Policy may be updated. For material changes, the user
will be notified inside the app and will be asked to accept the
updated version before continuing to use the service.
''';
}
