class Validators {
  static String? email(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Βάλε email';
    if (!v.contains('@')) return 'Μη έγκυρο email';
    return null;
  }

  static String? password(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Βάλε κωδικό';
    if (v.length < 6) return 'Τουλάχιστον 6 χαρακτήρες';
    return null;
  }

  static String? requiredField(String? value, {String label = 'Πεδίο'}) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Συμπλήρωσε: $label';
    return null;
  }

  static String? age(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Βάλε ηλικία';
    final n = int.tryParse(v);
    if (n == null) return 'Η ηλικία πρέπει να είναι αριθμός';
    if (n < 18) return 'Πρέπει να είσαι 18+';
    if (n > 99) return 'Βάλε έγκυρη ηλικία';
    return null;
  }

  static String? job(String? value) => requiredField(value, label: 'Job');

  static String? country(String? value) =>
      requiredField(value, label: 'Country');
}
