# RePose — Συμμόρφωση GDPR & Ασφάλεια

**Εφαρμογή**: RePose (στο App Store ως "RePose Finder")
**Bundle ID**: com.repose.app
**Έκδοση**: 1.0.21 (build 133)
**Έκδοση εγγράφου**: 1.1
**Τελευταία ενημέρωση**: 2026-05-21
**Owner**: Μιχάλης Τσαπατσής
**Brand**: RePose
**Επικοινωνία**: michalis.tsapatsis@gmail.com

---

## 1. Επισκόπηση

Η RePose είναι μια κοινοτική εφαρμογή κινητών που συνδέει υποψηφίους και
εργαζομένους, με έμφαση στη διαφάνεια και την αλληλοβοήθεια στην αγορά
εργασίας. Το παρόν έγγραφο συνοψίζει τα μέτρα συμμόρφωσης GDPR και
ασφάλειας που έχουν υλοποιηθεί στην εφαρμογή.

---

## 2. Νομική Βάση & Συγκατάθεση Χρήστη (Άρθρα 6 & 7 GDPR)

| Απαίτηση | Υλοποίηση |
|---|---|
| Πολιτική Απορρήτου | Φιλοξενείται στο **Iubenda**, εμφανίζεται μέσα στην εφαρμογή σε WebView, τοπικοποιημένη στη γλώσσα του χρήστη |
| Όροι Χρήσης | Φιλοξενούνται στο **Iubenda**, εμφανίζονται μέσα στην εφαρμογή σε WebView, τοπικοποιημένοι |
| Ρητή συγκατάθεση κατά την εγγραφή | Υποχρεωτικό checkbox: *«Συμφωνώ με τους Όρους Χρήσης και την Πολιτική Απορρήτου»* — η εγγραφή μπλοκάρεται αν δεν επιλεγεί |
| Απόδειξη συγκατάθεσης | Σε κάθε user document στο Firestore αποθηκεύεται map `consent` με: `acceptedAt` (server timestamp), `tosVersion`, `ppVersion`, `tosId`, `ppId`, `locale`, `acceptedTerms: true`, `acceptedPrivacy: true` |
| Δικαίωμα ανάκλησης συγκατάθεσης | Διακόπτης στις Ρυθμίσεις > «Στατιστικά & Σφάλματα» — απενεργοποιεί άμεσα Firebase Analytics, Crashlytics και Performance |

### Συγκατάθεση για analytics (Άρθρο 7 GDPR — ελεύθερα δοθείσα συγκατάθεση)

- Στην πρώτη εκκίνηση, ο χρήστης βλέπει ξεχωριστό dialog συγκατάθεσης για
  **ανώνυμα στατιστικά χρήσης και αναφορές σφαλμάτων**.
- Όλες οι υπηρεσίες telemetry του Firebase (Analytics, Crashlytics,
  Performance) είναι **απενεργοποιημένες by default** και ενεργοποιούνται
  μόνο μετά από ρητή αποδοχή.
- Η επιλογή αποθηκεύεται σε `SharedPreferences` και αντιγράφεται στο
  Firestore (`consent.analyticsOptIn`) για συνέπεια μεταξύ συσκευών.

---

## 3. Ελαχιστοποίηση Δεδομένων (Άρθρο 5(1)(γ) GDPR)

Η εφαρμογή συλλέγει μόνο τα δεδομένα που είναι απαραίτητα για την βασική
λειτουργία της.

### Δεδομένα που συλλέγονται κατά την εγγραφή

| Πεδίο | Σκοπός | Υποχρεωτικό; |
|---|---|---|
| Email | Ταυτοποίηση, ανάκτηση λογαριασμού | Ναι |
| Κωδικός (κρυπτογραφημένος από Firebase) | Ταυτοποίηση | Ναι |
| Όνομα / Όνομα χρήστη | Όνομα εμφάνισης στην εφαρμογή | Ναι |
| Ηλικία | Ταίριασμα κατά ηλικία, επιβεβαίωση 13+ | Ναι |
| Χώρα & πόλη διαμονής | Geolocation matching | Ναι |
| Επάγγελμα (και προαιρετική ειδικότητα) | Job-market matching | Ναι |
| Φύλο | Στατιστικά / matching | Προαιρετικό |
| Ομιλούμενες γλώσσες | Language matching | Ναι (≥1) |
| Επιλογή avatar | Εμφάνιση | Ναι |
| Status (looking/hiring/private/κτλ) | Έλεγχος ορατότητας | Ναι |
| Στοιχεία εργασίας (προαιρετικά) | Job-market context | Προαιρετικό |
| FCM token (push) | Ειδοποιήσεις | Αυτόματα, διαγράφεται |

**Δεν χρησιμοποιούνται tracking IDs, ούτε advertising IDs, ούτε τρίτου
μέρους trackers, ούτε άλλα third-party SDKs πέρα από το Firebase.**

---

## 4. Δικαιώματα Χρήστη (Άρθρα 15–22 GDPR)

| Δικαίωμα | Πώς το ασκεί ο χρήστης |
|---|---|
| Δικαίωμα πρόσβασης | Προβολή προφίλ μέσω Ρυθμίσεις > Προφίλ |
| Δικαίωμα διόρθωσης | Οθόνη Επεξεργασίας Προφίλ |
| **Δικαίωμα διαγραφής («δικαίωμα στη λήθη»)** | Ρυθμίσεις > **Διαγραφή Λογαριασμού** — dialog επιβεβαίωσης → reauthentication με κωδικό → οριστική διαγραφή auth user και Firestore documents |
| Δικαίωμα περιορισμού επεξεργασίας | Status mode «Ιδιωτικός/ή» κρύβει τον χρήστη από δημόσιες λίστες και μπλοκάρει εισερχόμενα μηνύματα (επιβολή server-side μέσω Firestore Security Rules) |
| Δικαίωμα φορητότητας | Ρυθμίσεις > **Κατέβασε τα δεδομένα μου** — η callable function `exportMyData` (europe-west1) συγκεντρώνει user doc, job posts, ratings (authored & received), inbox, blocked, chats + messages σε JSON και το αρχείο μοιράζεται μέσω του OS share sheet. Rate limit: 1/ώρα, 5/24ώρες |
| Δικαίωμα εναντίωσης | Διακόπτης opt-out στις Ρυθμίσεις |
| Δικαίωμα ανάκλησης συγκατάθεσης | Ίδιο — διακόπτης Ρυθμίσεων, εφαρμόζεται άμεσα |

### Υλοποίηση διαγραφής λογαριασμού

Στο `lib/features/profile/ui/settings_screen.dart` (`_deleteAccountFlow`):

1. Dialog επιβεβαίωσης — *«Είστε σίγουρος; Η ενέργεια είναι μη αναστρέψιμη.»*
2. Επανεισαγωγή κωδικού (απαίτηση ασφαλείας του Firebase Auth για
   recent-login operations).
3. Διαγραφή auth account + αφαίρεση Firestore user document.

---

## 5. Μέτρα Ασφαλείας (Άρθρο 32 GDPR)

| Μέτρο | Υλοποίηση |
|---|---|
| Authentication | Firebase Authentication (email/password, Google Sign-In, Sign in with Apple) |
| Αποθήκευση κωδικού | Hashed & salted από Firebase Authentication (ποτέ σε plaintext) |
| **Επιβεβαίωση email** | Νέοι λογαριασμοί email/password πρέπει να επιβεβαιώσουν το email — banner υπενθύμισης + κουμπί αποστολής μέχρι την επιβεβαίωση (`lib/app/router.dart:358-399`) |
| Κρυπτογράφηση μεταφοράς | Όλη η κίνηση μέσω HTTPS/TLS προς Firebase backends |
| App-side anti-abuse | **Firebase App Check** με Play Integrity (Android) και App Attest (iOS) — μόνο γνήσιες εγκαταστάσεις της app καλούν τα backends |
| Server-side authorisation | Firestore Security Rules περιορίζουν reads/writes σε authenticated owners και chat members· σε ιδιωτικά προφίλ μπλοκάρεται η αποστολή μηνυμάτων |
| CAPTCHA σε register & login | Αριθμητικό CAPTCHA αποτρέπει αυτοματοποιημένες εγγραφές |
| Reauthentication για destructive ops | Η διαγραφή λογαριασμού απαιτεί επανεισαγωγή κωδικού |
| Permission prompts συσκευής | Notification permission ζητείται στην πρώτη εκκίνηση (iOS / Android 13+) |
| Crash reporting | Firebase Crashlytics — **opt-in only** |

### Firestore Security Rules (απόσπασμα)

```
match /users/{uid} {
  allow read: if isSignedIn();
  allow create, update, delete: if isOwner(uid);
}

match /chats/{chatId} {
  allow read, update: if isSignedIn()
    && request.auth.uid in resource.data.members;
  allow create: if isSignedIn()
    && request.auth.uid in request.resource.data.members
    && request.resource.data.members.size() == 2;
  allow delete: if false;
  // Sub-collection messages: μόνο chat members κάνουν read/write,
  // ο sender πρέπει να είναι ίσος με request.auth.uid
}
```

(Πλήρεις κανόνες στο `firestore.rules`.)

---

## 6. Υπεργολάβοι Επεξεργασίας (Sub-processors)

| Υπεργολάβος | Σκοπός | Περιοχή |
|---|---|---|
| Google Firebase (Authentication, Firestore, Cloud Functions, Storage, Messaging, App Check) | Backend / hosting | EU (eur3 multi-region) |
| Iubenda | Hosting Πολιτικής Απορρήτου & Όρων | EU |
| Apple Push Notification Service | iOS push delivery | Παγκόσμια |
| Firebase Cloud Messaging | Android push delivery | Παγκόσμια |
| Google Sign-In, Sign in with Apple | OAuth providers (μόνο όταν επιλέγει social login ο χρήστης) | Παγκόσμια |

---

## 7. Ανήλικοι (Άρθρο 8 GDPR)

Η ελάχιστη αποδεκτή ηλικία στην εγγραφή είναι **13 έτη** (έλεγχος client-side
στο `register_screen.dart` και ενίσχυση μέσω age ratings στο App Store /
Google Play).

---

## 8. Διατήρηση Δεδομένων

- Τα δεδομένα του λογαριασμού διατηρούνται **έως ότου ο χρήστης διαγράψει
  τον λογαριασμό του** μέσω Ρυθμίσεις > Διαγραφή Λογαριασμού.
- Μετά τη διαγραφή, τα δεδομένα αφαιρούνται οριστικά από το Firebase
  Authentication και το user document στο Firestore.
- Τα backups διαχειρίζονται από την Google Cloud Platform με τυπικά
  παράθυρα διατήρησης.

---

## 9. Ειδοποίηση Παραβίασης

Σε περίπτωση παραβίασης προσωπικών δεδομένων, ο developer θα:
- Ειδοποιήσει την Αρχή Προστασίας Δεδομένων Προσωπικού Χαρακτήρα εντός
  72 ωρών, όπου εφαρμόζεται (Άρθρο 33 GDPR).
- Ειδοποιήσει τους θιγόμενους χρήστες χωρίς αδικαιολόγητη καθυστέρηση
  εφόσον υπάρχει υψηλός κίνδυνος για τα δικαιώματα και τις ελευθερίες
  τους (Άρθρο 34 GDPR).

---

## 10. Στοιχεία Επικοινωνίας / Υπεύθυνος Επεξεργασίας

**Όνομα**: Μιχάλης Τσαπατσής
**Brand**: RePose
**Διεύθυνση**: Γερμανία
**Email**: michalis.tsapatsis@gmail.com

**Πολιτική Απορρήτου & Όροι Χρήσης (προσωρινό status)**:
Έως ότου ολοκληρωθεί η εγγραφή στο Iubenda, η Πολιτική Απορρήτου και οι
Όροι Χρήσης εμφανίζονται με ενσωματωμένο κείμενο μέσα στην εφαρμογή
(Ρυθμίσεις > Πολιτική Απορρήτου / Όροι Χρήσης). Μετά την εγγραφή στο
Iubenda, οι ίδιες οθόνες θα φορτώνουν αυτόματα τα φιλοξενούμενα έγγραφα:

- Πολιτική Απορρήτου: https://www.iubenda.com/privacy-policy/[YOUR_PRIVACY_POLICY_ID]
- Όροι Χρήσης: https://www.iubenda.com/terms-and-conditions/[YOUR_TERMS_ID]

---

## Παράρτημα — Λίστα Screenshots

Προτεινόμενα screenshots για επισύναψη στο παρόν έγγραφο:

1. Οθόνη εγγραφής με ορατό checkbox συγκατάθεσης (μη επιλεγμένο → εγγραφή μπλοκάρεται)
2. Οθόνη εγγραφής με checkbox επιλεγμένο + links «Όροι Χρήσης» / «Πολιτική Απορρήτου»
3. Πολιτική Απορρήτου σε WebView (Iubenda hosted)
4. Όροι Χρήσης σε WebView (Iubenda hosted)
5. Dialog συγκατάθεσης για analytics στην πρώτη εκκίνηση (Αποδοχή / Άρνηση)
6. Οθόνη Ρυθμίσεων όπου φαίνονται: Πολιτική Απορρήτου, Όροι Χρήσης, διακόπτης Στατιστικών, Διαγραφή Λογαριασμού
7. Ροή επιβεβαίωσης διαγραφής λογαριασμού
8. Banner επιβεβαίωσης email (εμφανίζεται μέχρι να επιβεβαιωθεί)
9. Ιδιωτικός χρήστης — η λίστα δείχνει «Ιδιωτικό» badge αντί για κουμπί μηνύματος
10. Firestore document (admin view) με το `consent` map σε χρήστη
