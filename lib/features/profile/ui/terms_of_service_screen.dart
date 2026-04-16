import 'package:flutter/material.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  String _textFor(String lang) {
    if (lang == 'el') {
      return '''
Τελευταία ενημέρωση: 2026-02-22

1. Αποδοχή Όρων
Χρησιμοποιώντας την εφαρμογή Repose, αποδέχεσαι τους παρόντες Όρους Χρήσης.

2. Λογαριασμός
Είσαι υπεύθυνος για τις πληροφορίες που καταχωρείς και για την ασφάλεια του λογαριασμού σου.

3. Περιεχόμενο & Συμπεριφορά
Απαγορεύονται: spam, παρενόχληση, απειλές, παράνομο περιεχόμενο, impersonation, scams.
Μπορούμε να περιορίσουμε ή να αφαιρέσουμε λογαριασμούς που παραβιάζουν τους όρους.

4. Αγγελίες / Επικοινωνία
Η εφαρμογή λειτουργεί ως πλατφόρμα σύνδεσης χρηστών. Δεν εγγυόμαστε την ακρίβεια αγγελιών ή την αξιοπιστία χρηστών.
Συνιστάται προσοχή σε συναλλαγές/ραντεβού.

5. Διαγραφή Λογαριασμού
Μπορείς να διαγράψεις τον λογαριασμό σου από τις Ρυθμίσεις. Η ενέργεια είναι μόνιμη.
Σε ορισμένες περιπτώσεις απαιτείται πρόσφατη σύνδεση (για λόγους ασφαλείας).

6. Περιορισμός Ευθύνης
Η εφαρμογή παρέχεται “ως έχει”. Δεν φέρουμε ευθύνη για ζημιές που προκύπτουν από χρήση της πλατφόρμας.

7. Αλλαγές στους Όρους
Μπορούμε να ενημερώνουμε τους όρους. Η συνέχιση χρήσης σημαίνει αποδοχή των νέων όρων.

8. Επικοινωνία
Για βοήθεια/υποστήριξη χρησιμοποίησε την επιλογή Help/Support στις Ρυθμίσεις.
''';
    }

    // EN
    return '''
Last updated: 2026-02-22

1. Acceptance of Terms
By using Repose, you agree to these Terms of Service.

2. Account
You are responsible for the information you provide and for keeping your account secure.

3. Content & Conduct
No spam, harassment, threats, illegal content, impersonation, or scams.
We may restrict or remove accounts that violate these terms.

4. Listings / Communication
Repose is a platform that connects users. We do not guarantee the accuracy of listings or the reliability of users.
Use caution when meeting or making arrangements.

5. Account Deletion
You can delete your account from Settings. This action is permanent.
In some cases, a recent login is required for security.

6. Limitation of Liability
The app is provided “as is”. We are not liable for damages arising from the use of the platform.

7. Changes to Terms
We may update these terms. Continued use means you accept the updated terms.

8. Contact
For help/support, use the Help/Support option in Settings.
''';
  }

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(title: const Text('Terms of Service')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Text(
          _textFor(lang),
          style: const TextStyle(fontSize: 14.5, height: 1.35),
        ),
      ),
    );
  }
}