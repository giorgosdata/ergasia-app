// ignore_for_file: type=lint
// Translation maps for jobs and countries.
// Values are stored in Firestore as English keys.
// Display is translated based on the current locale.

class LocaleUtils {
  // ------------------------------------------------------------------ JOBS --

  static const Map<String, String> _jobsEl = {
    'Software Engineer': 'Μηχανικός Λογισμικού',
    'Mobile Developer': 'Προγραμματιστής Mobile',
    'Web Developer': 'Web Developer',
    'UI/UX Designer': 'Σχεδιαστής UI/UX',
    'Graphic Designer': 'Γραφίστας',
    'Product Manager': 'Product Manager',
    'Project Manager': 'Project Manager',
    'Data Analyst': 'Αναλυτής Δεδομένων',
    'Data Scientist': 'Επιστήμονας Δεδομένων',
    'DevOps Engineer': 'DevOps Engineer',
    'Cybersecurity Specialist': 'Ειδικός Κυβερνοασφάλειας',
    'QA Tester': 'QA Tester',
    'IT Support': 'Τεχνική Υποστήριξη IT',
    'Network Engineer': 'Μηχανικός Δικτύων',
    'Cloud Engineer': 'Cloud Engineer',
    'Doctor': 'Γιατρός',
    'Nurse': 'Νοσηλευτής/τρια',
    'Pharmacist': 'Φαρμακοποιός',
    'Dentist': 'Οδοντίατρος',
    'Physiotherapist': 'Φυσιοθεραπευτής/τρια',
    'Psychologist': 'Ψυχολόγος',
    'Veterinarian': 'Κτηνίατρος',
    'Teacher': 'Δάσκαλος/α',
    'Professor': 'Καθηγητής/τρια',
    'Tutor': 'Ιδιαίτερα',
    'Translator': 'Μεταφραστής/τρια',
    'Writer': 'Συγγραφέας',
    'Journalist': 'Δημοσιογράφος',
    'Lawyer': 'Δικηγόρος',
    'Accountant': 'Λογιστής/τρια',
    'Financial Analyst': 'Οικονομικός Αναλυτής',
    'Banker': 'Τραπεζικός/ή',
    'Real Estate Agent': 'Μεσίτης',
    'HR Specialist': 'Ειδικός Ανθρώπινου Δυναμικού',
    'Recruiter': 'Υπεύθυνος Προσλήψεων',
    'Sales Representative': 'Αντιπρόσωπος Πωλήσεων',
    'Marketing Specialist': 'Ειδικός Marketing',
    'Social Media Manager': 'Social Media Manager',
    'Customer Support': 'Εξυπηρέτηση Πελατών',
    'Chef': 'Σεφ',
    'Cook': 'Μάγειρας',
    'Barista': 'Barista',
    'Bartender': 'Bartender',
    'Waiter': 'Σερβιτόρος/α',
    'Hotel Receptionist': 'Ρεσεψιονίστ',
    'Tour Guide': 'Ξεναγός',
    'Electrician': 'Ηλεκτρολόγος',
    'Plumber': 'Υδραυλικός',
    'Carpenter': 'Μαραγκός',
    'Mechanic': 'Μηχανικός',
    'Construction Worker': 'Εργάτης Δόμησης',
    'Architect': 'Αρχιτέκτονας',
    'Civil Engineer': 'Πολιτικός Μηχανικός',
    'Painter': 'Βαφέας',
    'Welder': 'Συγκολλητής',
    'Driver': 'Οδηγός',
    'Taxi Driver': 'Ταξιτζής',
    'Bus Driver': 'Οδηγός Λεωφορείου',
    'Car Driver': 'Οδηγός ΙΧ',
    'Truck Driver': 'Οδηγός Φορτηγού',
    'Train Driver': 'Μηχανοδηγός',
    'Delivery Rider': 'Διανομέας',
    'Warehouse Worker': 'Εργάτης Αποθήκης',
    'Logistics Coordinator': 'Συντονιστής Logistics',
    'Fitness Coach': 'Προπονητής Γυμναστικής',
    'Personal Trainer': 'Personal Trainer',
    'Athlete': 'Αθλητής/τρια',
    'Photographer': 'Φωτογράφος',
    'Videographer': 'Βιντεογράφος',
    'Musician': 'Μουσικός',
    'Actor': 'Ηθοποιός',
    'Entrepreneur': 'Επιχειρηματίας',
    'Freelancer': 'Ελεύθερος Επαγγελματίας',
    'Consultant': 'Σύμβουλος',
  };

  // ---------------------------------------------------------------- COUNTRIES --

  static const Map<String, String> _countriesEl = {
    'Greece': 'Ελλάδα',
    'Germany': 'Γερμανία',
    'United Kingdom': 'Ηνωμένο Βασίλειο',
    'United States': 'Ηνωμένες Πολιτείες',
    'France': 'Γαλλία',
    'Italy': 'Ιταλία',
    'Spain': 'Ισπανία',
    'Portugal': 'Πορτογαλία',
    'Netherlands': 'Ολλανδία',
    'Belgium': 'Βέλγιο',
    'Switzerland': 'Ελβετία',
    'Austria': 'Αυστρία',
    'Sweden': 'Σουηδία',
    'Norway': 'Νορβηγία',
    'Denmark': 'Δανία',
    'Finland': 'Φινλανδία',
    'Ireland': 'Ιρλανδία',
    'Poland': 'Πολωνία',
    'Czechia': 'Τσεχία',
    'Slovakia': 'Σλοβακία',
    'Hungary': 'Ουγγαρία',
    'Romania': 'Ρουμανία',
    'Bulgaria': 'Βουλγαρία',
    'Serbia': 'Σερβία',
    'Croatia': 'Κροατία',
    'Slovenia': 'Σλοβενία',
    'Bosnia & Herzegovina': 'Βοσνία & Ερζεγοβίνη',
    'North Macedonia': 'Βόρεια Μακεδονία',
    'Albania': 'Αλβανία',
    'Turkey': 'Τουρκία',
    'Cyprus': 'Κύπρος',
    'Ukraine': 'Ουκρανία',
    'Georgia': 'Γεωργία',
    'Israel': 'Ισραήλ',
    'United Arab Emirates': 'Ηνωμένα Αραβικά Εμιράτα',
    'Saudi Arabia': 'Σαουδική Αραβία',
    'Qatar': 'Κατάρ',
    'Egypt': 'Αίγυπτος',
    'Morocco': 'Μαρόκο',
    'South Africa': 'Νότια Αφρική',
    'India': 'Ινδία',
    'China': 'Κίνα',
    'Japan': 'Ιαπωνία',
    'South Korea': 'Νότια Κορέα',
    'Thailand': 'Ταϊλάνδη',
    'Vietnam': 'Βιετνάμ',
    'Philippines': 'Φιλιππίνες',
    'Indonesia': 'Ινδονησία',
    'Malaysia': 'Μαλαισία',
    'Singapore': 'Σιγκαπούρη',
    'Australia': 'Αυστραλία',
    'New Zealand': 'Νέα Ζηλανδία',
    'Canada': 'Καναδάς',
    'Mexico': 'Μεξικό',
    'Brazil': 'Βραζιλία',
    'Argentina': 'Αργεντινή',
    'Chile': 'Χιλή',
  };

  // ---------------------------------------------------------------- GENDERS --

  static const Map<String, String> _gendersEl = {
    'Male': 'Άνδρας',
    'Female': 'Γυναίκα',
    'Other': 'Άλλο',
  };

  // ---------------------------------------------------------------- LANGUAGES --

  static const Map<String, String> _languagesEl = {
    'Greek': 'Ελληνικά',
    'English': 'Αγγλικά',
    'Albanian': 'Αλβανικά',
    'Arabic': 'Αραβικά',
    'Bulgarian': 'Βουλγαρικά',
    'French': 'Γαλλικά',
    'German': 'Γερμανικά',
    'Italian': 'Ιταλικά',
    'Romanian': 'Ρουμανικά',
    'Russian': 'Ρωσικά',
    'Spanish': 'Ισπανικά',
    'Turkish': 'Τουρκικά',
    'Ukrainian': 'Ουκρανικά',
  };

  // ---------------------------------------------------------------- PUBLIC API --

  static String job(String en, String locale) {
    if (en.isEmpty) return en;
    if (locale == 'el') return _jobsEl[en] ?? en;
    return en;
  }

  static String country(String en, String locale) {
    if (en.isEmpty) return en;
    if (locale == 'el') return _countriesEl[en] ?? en;
    return en;
  }

  static String gender(String en, String locale) {
    if (en.isEmpty) return en;
    if (locale == 'el') return _gendersEl[en] ?? en;
    return en;
  }

  static String language(String en, String locale) {
    if (en.isEmpty) return en;
    if (locale == 'el') return _languagesEl[en] ?? en;
    return en;
  }
}
