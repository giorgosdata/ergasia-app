import 'package:flutter/material.dart';
import 'package:mixalis_app/l10n/app_localizations.dart';
import 'package:mixalis_app/services/iubenda/iubenda_config.dart';
import 'package:mixalis_app/core/widgets/iubenda_webview.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.termsOfService)),
      body: IubendaConfig.isConfigured
          ? IubendaWebView(
              url: IubendaConfig.termsUrl(localeCode: lang),
              configured: true,
            )
          : _StaticTerms(isEl: lang == 'el'),
    );
  }
}

class _StaticTerms extends StatelessWidget {
  const _StaticTerms({required this.isEl});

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
Όροι Χρήσης — RePose

Τελευταία ενημέρωση: 2026-05-08

1. Αποδοχή Όρων
Χρησιμοποιώντας την εφαρμογή RePose, αποδέχεστε τους παρόντες Όρους
Χρήσης. Η εφαρμογή ανήκει και διαχειρίζεται από τον Μιχάλη Τσαπατσή.

2. Λογαριασμός
Είστε υπεύθυνος/η για τις πληροφορίες που καταχωρείτε και για την
ασφάλεια του λογαριασμού σας. Πρέπει να είστε τουλάχιστον 13 ετών.

3. Περιεχόμενο & Συμπεριφορά
Απαγορεύονται: spam, παρενόχληση, απειλές, παράνομο περιεχόμενο,
impersonation, scams. Διατηρούμε το δικαίωμα να περιορίσουμε ή να
αφαιρέσουμε λογαριασμούς που παραβιάζουν τους όρους.

4. Αγγελίες / Επικοινωνία
Η εφαρμογή λειτουργεί ως πλατφόρμα σύνδεσης χρηστών. Δεν εγγυόμαστε
την ακρίβεια αγγελιών ή την αξιοπιστία χρηστών. Συνιστάται προσοχή σε
συναλλαγές, ραντεβού ή οποιαδήποτε επικοινωνία εκτός εφαρμογής.

5. Διαγραφή Λογαριασμού
Μπορείτε να διαγράψετε τον λογαριασμό σας από τις Ρυθμίσεις. Η ενέργεια
είναι μόνιμη και μη αναστρέψιμη. Σε ορισμένες περιπτώσεις απαιτείται
πρόσφατη σύνδεση (re-authentication) για λόγους ασφαλείας.

6. Περιορισμός Ευθύνης
Η εφαρμογή παρέχεται «ως έχει». Δεν φέρουμε ευθύνη για ζημιές που
προκύπτουν από τη χρήση της πλατφόρμας ή τη συμπεριφορά τρίτων χρηστών.

7. Αλλαγές στους Όρους
Μπορούμε να ενημερώσουμε τους όρους ανά πάσα στιγμή. Η συνέχιση χρήσης
σημαίνει αποδοχή των νέων όρων.

8. Επικοινωνία
Για βοήθεια ή υποστήριξη χρησιμοποιήστε την επιλογή Help / Support
στις Ρυθμίσεις της εφαρμογής.

Σημείωση: Οι παρόντες Όροι είναι προσωρινοί. Σύντομα θα αντικατασταθούν
από τους επίσημους Όρους Χρήσης που φιλοξενούνται στο Iubenda.
''';

  static const String _textEn = '''
Terms of Service — RePose

Last updated: 2026-05-08

1. Acceptance of Terms
By using RePose, you agree to these Terms of Service. The application is
owned and operated by Michalis Tsapatsis.

2. Account
You are responsible for the information you provide and for keeping your
account secure. You must be at least 13 years old.

3. Content & Conduct
The following are prohibited: spam, harassment, threats, illegal content,
impersonation, scams. We reserve the right to restrict or remove accounts
that violate these terms.

4. Listings / Communication
RePose is a platform that connects users. We do not guarantee the
accuracy of listings or the reliability of users. Use caution when
meeting in person, making arrangements, or communicating outside the app.

5. Account Deletion
You can delete your account from Settings. This action is permanent and
irreversible. In some cases re-authentication is required for security.

6. Limitation of Liability
The app is provided "as is". We are not liable for damages arising from
the use of the platform or the conduct of other users.

7. Changes to Terms
We may update these terms at any time. Continued use means you accept
the updated terms.

8. Contact
For help or support, use the Help / Support option in Settings.

Note: These Terms are provisional. They will soon be replaced by the
official Terms of Service hosted on Iubenda.
''';
}
