import 'package:flutter/material.dart';
import 'package:mixalis_app/l10n/app_localizations.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.privacyPolicy),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Text(
            'Privacy Policy\n',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          Text(
            'Βάλε εδώ το κείμενο του Privacy Policy.\n\n'
                'Πρόχειρο template (θα το φτιάξουμε σωστά μετά):\n'
                '- Τι δεδομένα συλλέγεις (email, nickname, location αν έχεις κλπ)\n'
                '- Γιατί τα συλλέγεις\n'
                '- Πώς τα αποθηκεύεις (Firebase)\n'
                '- Με ποιους τα μοιράζεσαι (αν δεν μοιράζεσαι: το γράφεις)\n'
                '- Δικαιώματα χρήστη (διαγραφή λογαριασμού)\n'
                '- Επικοινωνία\n',
            style: TextStyle(fontSize: 14, height: 1.4),
          ),
        ],
      ),
    );
  }
}