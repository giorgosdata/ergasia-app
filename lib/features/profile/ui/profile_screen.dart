import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:mixalis_app/features/auth/data/auth_repo.dart';
import 'package:mixalis_app/services/push_service.dart';
import 'package:mixalis_app/features/profile/ui/avatar_picker_screen.dart';
import 'package:mixalis_app/features/profile/ui/edit_profile_screen.dart';
import 'package:mixalis_app/features/profile/ui/settings_screen.dart';
import 'package:mixalis_app/l10n/app_localizations.dart';
import 'package:mixalis_app/core/utils/locale_utils.dart';
import 'package:mixalis_app/core/widgets/job_timer_widget.dart';
import 'package:mixalis_app/app/theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // ✅ λίγο μεγαλύτερα icons
  static const double _iconSize = 28;

  // -------------------- HOW IT WORKS DIALOG (with X) --------------------
  void _showHowItWorksDialog(BuildContext context, AppLocalizations l10n) {
    final locale = Localizations.localeOf(context).languageCode;
    final String welcomeText;
    final List<(String, bool, String)> messages;

    switch (locale) {
      case 'el':
        welcomeText =
            'Καλώς ήρθες στο RePose!\n\n'
            'Κανείς δεν πρέπει να πηγαίνει "στα τυφλά" σε μια δουλειά. Στο RePose, ό,τι σε απασχολεί για μια εταιρεία — συνθήκες, ωράρια, περιβάλλον, απολαβές — κάποιος άλλος το έχει ήδη ζήσει και μπορεί να σε καθοδηγήσει. Είναι ένα ανώνυμο εργαλείο πρόληψης, που σε βοηθά να παίρνεις ασφαλείς αποφάσεις για την εργασία σου.\n\n'
            'Αν ήδη εργάζεσαι, μπορείς να μοιραστείς την εμπειρία σου και να βοηθήσεις άλλους — όπως άλλοι έχουν βοηθήσει εσένα. Μπορείς επίσης να δημιουργήσεις ευκαιρίες:\n'
            '• Αν η εταιρεία που εργάζεσαι ζητάει προσωπικό, μπορείς να ενημερώσεις την κοινότητα και να επωφεληθείς από αυτό.\n'
            '• Αν δεν ξέρεις κανέναν, μπορείς να βρεις κόσμο που μιλάει την ίδια γλώσσα με εσένα στην πόλη που είσαι.\n'
            '• Αν σταματήσεις ξαφνικά τη δουλειά σου, μπες στο RePose και βρες άμεσα νέες ευκαιρίες από τις τόσες διαθέσιμες.\n\n'
            'Η κοινότητα βασίζεται στην αμοιβαία βοήθεια, χωρίς να κρίνει εργοδότες ή να στοχοποιεί εταιρείες. Με σεβασμό, υπευθυνότητα και αντικειμενικότητα, το RePose αυξάνει τη διαφάνεια στην αγορά εργασίας και επιτρέπει σε κάθε χρήστη να κινηθεί με ασφάλεια.\n\n'
            'Μίλα με ομοεθνείς σου στην γλώσσα σου, ακόμα και αν δεν ξέρεις την τοπική γλώσσα. Το RePose φέρνει ανθρώπους μαζί, ώστε να μοιράζεστε εμπειρίες, πληροφορίες και ευκαιρίες, δημιουργώντας ένα ζωντανό δίκτυο εργασίας που λειτουργεί για όλους.';
        messages = [
          ('Αλέξης', false, 'Γεια! Είδα ότι έχεις την ελληνική σημαία, κι εγώ από Ελλάδα είμαι. Μόλις ήρθα στη χώρα και ψάχνω δουλειά στον τομέα σου. Μου είπαν για το RePose, ευτυχώς γιατί δεν μιλάω καλά τη γλώσσα. Μέσα από το RePose μπορώ να βρω και άλλους από Ελλάδα να μιλήσω και να μάθω πληροφορίες. Βλέπω ότι η εταιρεία που δουλεύεις ζητάει προσωπικό. Πώς είναι εκεί;'),
          ('Ελένη', true, 'Γεια σου! Είναι καλή δουλειά, η ομάδα είναι φιλική και τα ωράρια σταθερά. Χαίρομαι που σε βλέπω εδώ! Μπορούμε να μιλήσουμε κι αν θέλεις, να σε φέρω σε επαφή για τη θέση. Θα σου πω και ό,τι χρειάζεσαι για να προσαρμοστείς.'),
          ('Αλέξης', false, 'Σούπερ, ευχαριστώ πολύ!'),
          ('Ελένη', true, 'Άλλο ένα πράγμα — αν θέλεις, μπορείς να φτιάξεις ένα βιογραφικό και να βάλεις και το όνομά μου επάνω. Έτσι, αν φέρουμε υποψήφιους σε συγκεκριμένες θέσεις στην εταιρεία, θα έχω όφελος μπόνους που δίνει η εταιρεία στους εργαζομένους.'),
          ('Αλέξης', false, 'Πολύ καλό! Ναι φυσικά. Δηλαδή, και εγώ αν εργαστώ στην εταιρεία και βρω κάποιον, παίρνω και εγώ μπόνους;'),
          ('Ελένη', true, 'Ναι, μα βέβαια!'),
          ('Αλέξης', false, 'Τέλεια! Ευχαριστώ πολύ για όλες τις πληροφορίες.'),
          ('Ελένη', true, 'Χαίρομαι! Και μιας και είσαι καινούριος εδώ, βρήκες σπίτι; Σε βολεύει η περιοχή;'),
          ('Αλέξης', false, 'Κάπως ναι, ακόμα ψάχνω μικρά πράγματα. Η περιοχή είναι κοντά στη δουλειά, οπότε εντάξει.'),
          ('Ελένη', true, 'Ωραία, χαίρομαι! Αν χρειαστείς κάτι άλλο για την προσαρμογή σου ή για δουλειά, στείλε μου μήνυμα όποτε θες.'),
          ('Αλέξης', false, 'Σίγουρα, ευχαριστώ πολύ!'),
        ];
      case 'sq':
        welcomeText =
            'Mirë se vini në RePose!\n\n'
            'Askush nuk duhet të hyjë "verbërisht" në një punë. Në RePose, çdo gjë që doni të dini për një kompani — kushtet, oraret, mjedisi, paga — dikush tjetër e ka përjetuar tashmë dhe mund t\'ju udhëzojë. Është një mjet anonim parandalimi që ju ndihmon të merrni vendime të sigurta për karrierën tuaj.\n\n'
            'Nëse tashmë punoni, mund të ndani përvojën tuaj dhe të ndihmoni të tjerët — ashtu si të tjerët ju kanë ndihmuar juve. Mund të krijoni mundësi:\n'
            '• Nëse kompania juaj kërkon punonjës, mund ta informoni komunitetin dhe të përfitoni.\n'
            '• Nëse nuk njihni askënd, mund të gjeni njerëz që flasin gjuhën tuaj në qytetin tuaj.\n'
            '• Nëse humbni papritur punën, hapni RePose dhe gjeni menjëherë mundësi të reja.\n\n'
            'Komuniteti bazohet në ndihmën reciproke, pa gjykuar punëdhënësit apo targetuar kompanitë. Me respekt, përgjegjësi dhe objektivitet, RePose rrit transparencën në tregun e punës.\n\n'
            'Flisni me bashkëkombësit tuaj në gjuhën tuaj, edhe nëse nuk e dini gjuhën lokale. RePose i bashkon njerëzit për të ndarë përvoja, informacione dhe mundësi.';
        messages = [
          ('Ardit', false, 'Përshëndetje! Pashë flamurin shqiptar dhe mendova të kontaktoja. Sapo mbërrita dhe po kërkoj punë. Si është kompania ku punoni?'),
          ('Elira', true, 'Mirë se erdhe! Kompania është e mirë, ekipi miqësor dhe oraret stabile. Mund të bisedojmë dhe nëse dëshiron, të të ndihmoj me pozicionin.'),
          ('Ardit', false, 'Fantastike, faleminderit shumë!'),
          ('Elira', true, 'Edhe diçka — nëse bën CV me emrin tim, kur sjellin kandidatë fitoj bonus referimi nga kompania.'),
          ('Ardit', false, 'Shumë mirë! Edhe unë do të fitoj bonus nëse referoj dikë?'),
          ('Elira', true, 'Po, sigurisht!'),
          ('Ardit', false, 'Perfekte! Faleminderit shumë.'),
        ];
      case 'bg':
        welcomeText =
            'Добре дошли в RePose!\n\n'
            'Никой не трябва да отива "на сляпо" на работа. В RePose всичко, което искате да знаете за дадена компания — условия, работно време, среда, заплащане — някой друг вече го е преживял и може да ви насочи. Това е анонимен инструмент за превенция, който ви помага да вземате безопасни решения за кариерата си.\n\n'
            'Ако вече работите, можете да споделите опита си и да помогнете на другите — точно както другите са помогнали на вас. Можете също да създавате възможности:\n'
            '• Ако компанията ви търси персонал, можете да информирате общността.\n'
            '• Ако не познавате никого, можете да намерите хора, говорещи вашия език.\n'
            '• Ако внезапно загубите работата си, влезте в RePose и намерете нови възможности.\n\n'
            'Общността се основава на взаимопомощ, без да осъжда работодатели. С уважение и обективност, RePose увеличава прозрачността на пазара на труда.\n\n'
            'Говорете със сънародниците си на родния си език, дори ако не знаете местния. RePose обединява хората за споделяне на опит, информация и възможности.';
        messages = [
          ('Александър', false, 'Здравей! Видях че си от България, и аз съм от там. Току-що пристигнах и търся работа. Как е в компанията ти?'),
          ('Елена', true, 'Здравей! Работата е добра — екипът е приятелски и графикът стабилен. Радвам се, че те виждам тук! Мога да те свържа с позицията.'),
          ('Александър', false, 'Страхотно, много благодаря!'),
          ('Елена', true, 'Още нещо — ако напишеш CV с моето име, когато наемат кандидати ще получа бонус за препоръка.'),
          ('Александър', false, 'Чудесно! И аз ли ще получа бонус ако работя там и препоръчам някого?'),
          ('Елена', true, 'Да, разбира се!'),
          ('Александър', false, 'Перфектно! Много благодаря за всичко.'),
        ];
      case 'fr':
        welcomeText =
            'Bienvenue sur RePose !\n\n'
            'Personne ne devrait accepter un emploi "les yeux fermés". Sur RePose, tout ce que vous voulez savoir sur une entreprise — conditions, horaires, ambiance, salaire — quelqu\'un d\'autre l\'a déjà vécu et peut vous guider. C\'est un outil de prévention anonyme qui vous aide à prendre des décisions éclairées pour votre carrière.\n\n'
            'Si vous travaillez déjà, vous pouvez partager votre expérience et aider les autres — tout comme les autres vous ont aidé. Vous pouvez aussi créer des opportunités :\n'
            '• Si votre entreprise recrute, vous pouvez en informer la communauté et en bénéficier.\n'
            '• Si vous ne connaissez personne, vous pouvez trouver des personnes qui parlent votre langue.\n'
            '• Si vous perdez soudainement votre emploi, connectez-vous à RePose et trouvez de nouvelles opportunités.\n\n'
            'La communauté repose sur l\'entraide, sans juger les employeurs. Avec respect et objectivité, RePose accroît la transparence du marché du travail.\n\n'
            'Parlez à vos compatriotes dans votre langue, même si vous ne parlez pas la langue locale. RePose rassemble les gens pour partager expériences, informations et opportunités.';
        messages = [
          ('Alex', false, 'Bonjour ! J\'ai vu que tu travailles dans mon domaine. Je viens d\'arriver dans cette ville et je cherche un emploi. Comment est ton entreprise ?'),
          ('Elena', true, 'Salut ! C\'est un bon travail — l\'équipe est sympa et les horaires stables. Je suis content(e) de te voir ici ! Je peux te mettre en contact pour le poste.'),
          ('Alex', false, 'Super, merci beaucoup !'),
          ('Elena', true, 'Une dernière chose — si tu fais un CV avec mon nom, je toucherai une prime de parrainage quand des candidats sont recrutés.'),
          ('Alex', false, 'Excellent ! Et moi aussi j\'aurai une prime si je travaille là-bas et que je recommande quelqu\'un ?'),
          ('Elena', true, 'Oui, bien sûr !'),
          ('Alex', false, 'Parfait ! Merci beaucoup pour toutes ces infos.'),
        ];
      case 'de':
        welcomeText =
            'Willkommen bei RePose!\n\n'
            'Niemand sollte "blind" eine Stelle antreten. Auf RePose hat jemand anderes bereits erlebt, was Sie über ein Unternehmen wissen möchten — Arbeitsbedingungen, Arbeitszeiten, Umfeld, Gehalt — und kann Ihnen helfen. Es ist ein anonymes Präventionswerkzeug, das Ihnen hilft, sichere Entscheidungen für Ihre Karriere zu treffen.\n\n'
            'Wenn Sie bereits arbeiten, können Sie Ihre Erfahrungen teilen und anderen helfen — so wie andere Ihnen geholfen haben. Sie können auch Chancen schaffen:\n'
            '• Wenn Ihr Unternehmen Personal sucht, können Sie die Community informieren und davon profitieren.\n'
            '• Wenn Sie niemanden kennen, finden Sie Menschen, die Ihre Sprache sprechen.\n'
            '• Wenn Sie plötzlich Ihren Job verlieren, melden Sie sich bei RePose an und finden Sie sofort neue Möglichkeiten.\n\n'
            'Die Community basiert auf gegenseitiger Unterstützung, ohne Arbeitgeber zu beurteilen. Mit Respekt und Objektivität erhöht RePose die Transparenz auf dem Arbeitsmarkt.\n\n'
            'Sprechen Sie mit Landsleuten in Ihrer Sprache, auch wenn Sie die Landessprache nicht beherrschen. RePose bringt Menschen zusammen, um Erfahrungen, Informationen und Möglichkeiten zu teilen.';
        messages = [
          ('Alex', false, 'Hallo! Ich habe gesehen, dass du in meinem Bereich arbeitest. Ich bin gerade erst angekommen und suche eine Stelle. Wie ist es bei deinem Unternehmen?'),
          ('Elena', true, 'Hi! Es ist eine gute Arbeit — das Team ist freundlich und die Arbeitszeiten sind stabil. Schön, dich hier zu sehen! Ich kann dich wegen der Stelle in Kontakt bringen.'),
          ('Alex', false, 'Toll, vielen Dank!'),
          ('Elena', true, 'Noch etwas — wenn du einen Lebenslauf mit meinem Namen einreichst, bekomme ich eine Empfehlungsprämie vom Unternehmen.'),
          ('Alex', false, 'Super! Bekomme ich auch eine Prämie, wenn ich dort arbeite und jemanden empfehle?'),
          ('Elena', true, 'Ja, natürlich!'),
          ('Alex', false, 'Perfekt! Vielen Dank für alle Informationen.'),
        ];
      case 'it':
        welcomeText =
            'Benvenuto su RePose!\n\n'
            'Nessuno dovrebbe accettare un lavoro "alla cieca". Su RePose, tutto ciò che vuoi sapere su un\'azienda — condizioni, orari, ambiente, stipendio — qualcun altro lo ha già vissuto e può guidarti. È uno strumento anonimo di prevenzione che ti aiuta a prendere decisioni sicure per la tua carriera.\n\n'
            'Se lavori già, puoi condividere la tua esperienza e aiutare gli altri — proprio come gli altri hanno aiutato te. Puoi anche creare opportunità:\n'
            '• Se la tua azienda cerca personale, puoi informare la comunità e trarne vantaggio.\n'
            '• Se non conosci nessuno, puoi trovare persone che parlano la tua lingua.\n'
            '• Se perdi improvvisamente il lavoro, accedi a RePose e trova subito nuove opportunità.\n\n'
            'La comunità si basa sul supporto reciproco, senza giudicare i datori di lavoro. Con rispetto e obiettività, RePose aumenta la trasparenza nel mercato del lavoro.\n\n'
            'Parla con tuoi connazionali nella tua lingua, anche se non parli la lingua locale. RePose unisce le persone per condividere esperienze, informazioni e opportunità.';
        messages = [
          ('Alex', false, 'Ciao! Ho visto che lavori nel mio settore. Sono appena arrivato in questa città e sto cercando lavoro. Com\'è la tua azienda?'),
          ('Elena', true, 'Ciao! È un buon lavoro — il team è amichevole e gli orari sono stabili. Sono felice di vederti qui! Posso metterti in contatto per la posizione.'),
          ('Alex', false, 'Fantastico, grazie mille!'),
          ('Elena', true, 'Un\'altra cosa — se fai un CV con il mio nome, riceverò un bonus di referral quando assumono candidati.'),
          ('Alex', false, 'Ottimo! Anche io riceverei un bonus se lavoro lì e segnalo qualcuno?'),
          ('Elena', true, 'Sì, certo!'),
          ('Alex', false, 'Perfetto! Grazie mille per tutte le informazioni.'),
        ];
      case 'pt':
        welcomeText =
            'Bem-vindo ao RePose!\n\n'
            'Ninguém deve aceitar um emprego "às cegas". No RePose, tudo o que você quer saber sobre uma empresa — condições, horários, ambiente, salário — alguém já viveu e pode orientá-lo. É uma ferramenta anônima de prevenção que ajuda a tomar decisões seguras para sua carreira.\n\n'
            'Se você já trabalha, pode compartilhar sua experiência e ajudar outros — assim como outros te ajudaram. Você também pode criar oportunidades:\n'
            '• Se sua empresa está contratando, pode informar a comunidade e se beneficiar disso.\n'
            '• Se não conhece ninguém, pode encontrar pessoas que falam o seu idioma.\n'
            '• Se perder o emprego repentinamente, entre no RePose e encontre novas oportunidades.\n\n'
            'A comunidade baseia-se na ajuda mútua, sem julgar empregadores. Com respeito e objetividade, o RePose aumenta a transparência no mercado de trabalho.\n\n'
            'Fale com compatriotas no seu idioma, mesmo que não conheça o idioma local. O RePose une pessoas para compartilhar experiências, informações e oportunidades.';
        messages = [
          ('Alex', false, 'Olá! Vi que você trabalha na minha área. Acabei de chegar e estou procurando emprego. Como é na sua empresa?'),
          ('Elena', true, 'Oi! É um bom trabalho — a equipe é amigável e os horários são estáveis. Fico feliz de te ver aqui! Posso te conectar para a vaga.'),
          ('Alex', false, 'Ótimo, muito obrigado!'),
          ('Elena', true, 'Mais uma coisa — se fizer um currículo com meu nome, recebo um bônus de indicação quando contratam candidatos.'),
          ('Alex', false, 'Legal! E eu também ganho bônus se trabalhar lá e indicar alguém?'),
          ('Elena', true, 'Sim, claro!'),
          ('Alex', false, 'Perfeito! Muito obrigado por todas as informações.'),
        ];
      case 'ro':
        welcomeText =
            'Bine ați venit la RePose!\n\n'
            'Nimeni nu ar trebui să accepte un job "orb". Pe RePose, tot ce doriți să știți despre o companie — condiții, program, mediu, salariu — altcineva a trăit deja și vă poate ghida. Este un instrument anonim de prevenție care vă ajută să luați decizii sigure pentru cariera dvs.\n\n'
            'Dacă lucrați deja, puteți împărtăși experiența și ajuta alții — la fel cum alții v-au ajutat pe dvs. Puteți crea și oportunități:\n'
            '• Dacă firma dvs. caută personal, puteți informa comunitatea.\n'
            '• Dacă nu cunoașteți pe nimeni, puteți găsi oameni care vorbesc limba dvs.\n'
            '• Dacă vă pierdeți brusc locul de muncă, intrați pe RePose și găsiți noi oportunități.\n\n'
            'Comunitatea se bazează pe ajutor reciproc, fără a judeca angajatorii. Cu respect și obiectivitate, RePose crește transparența pe piața muncii.\n\n'
            'Vorbiți cu compatrioți în limba dvs., chiar dacă nu cunoașteți limba locală. RePose unește oamenii pentru a împărtăși experiențe, informații și oportunități.';
        messages = [
          ('Alexandru', false, 'Salut! Am văzut că lucrezi în domeniul meu. Tocmai am ajuns și caut un loc de muncă. Cum este la firma ta?'),
          ('Elena', true, 'Bună! Este o muncă bună — echipa e prietenoasă și programul stabil. Mă bucur să te văd aici! Te pot pune în legătură pentru postul disponibil.'),
          ('Alexandru', false, 'Super, mulțumesc mult!'),
          ('Elena', true, 'Un lucru în plus — dacă faci un CV cu numele meu, voi primi un bonus de recomandare când angajează candidați.'),
          ('Alexandru', false, 'Grozav! Și eu primesc bonus dacă lucrez acolo și recomand pe cineva?'),
          ('Elena', true, 'Da, desigur!'),
          ('Alexandru', false, 'Perfect! Mulțumesc mult pentru toate informațiile.'),
        ];
      case 'ru':
        welcomeText =
            'Добро пожаловать в RePose!\n\n'
            'Никто не должен соглашаться на работу "вслепую". В RePose всё, что вы хотите знать о компании — условия, график, обстановка, зарплата — кто-то уже пережил это и может вас направить. Это анонимный инструмент, помогающий принимать взвешенные решения для карьеры.\n\n'
            'Если вы уже работаете, вы можете поделиться опытом и помочь другим — так же, как другие помогли вам. Вы также можете создавать возможности:\n'
            '• Если ваша компания ищет сотрудников, можно сообщить об этом сообществу.\n'
            '• Если вы никого не знаете, можно найти людей, говорящих на вашем языке.\n'
            '• Если вы внезапно потеряете работу, зайдите в RePose и сразу найдите новые возможности.\n\n'
            'Сообщество основано на взаимопомощи, без осуждения работодателей. С уважением и объективностью RePose повышает прозрачность на рынке труда.\n\n'
            'Общайтесь с соотечественниками на родном языке, даже если вы не знаете местного. RePose объединяет людей для обмена опытом, информацией и возможностями.';
        messages = [
          ('Александр', false, 'Привет! Вижу, ты работаешь в моей сфере. Я только что приехал и ищу работу. Как у вас в компании?'),
          ('Елена', true, 'Привет! Работа хорошая — команда дружелюбная, график стабильный. Рада видеть тебя здесь! Могу помочь с вакансией.'),
          ('Александр', false, 'Отлично, большое спасибо!'),
          ('Елена', true, 'Ещё момент — если напишешь резюме с моим именем, я получу реферальный бонус от компании.'),
          ('Александр', false, 'Здорово! А я тоже получу бонус, если буду работать там и кого-то порекомендую?'),
          ('Елена', true, 'Да, конечно!'),
          ('Александр', false, 'Отлично! Большое спасибо за всю информацию.'),
        ];
      case 'es':
        welcomeText =
            '¡Bienvenido a RePose!\n\n'
            'Nadie debería aceptar un trabajo "a ciegas". En RePose, todo lo que quieras saber sobre una empresa — condiciones, horarios, ambiente, salario — alguien ya lo ha vivido y puede orientarte. Es una herramienta anónima de prevención que te ayuda a tomar decisiones seguras para tu carrera.\n\n'
            'Si ya trabajas, puedes compartir tu experiencia y ayudar a otros — al igual que otros te han ayudado. También puedes crear oportunidades:\n'
            '• Si tu empresa busca personal, puedes informar a la comunidad y beneficiarte de ello.\n'
            '• Si no conoces a nadie, puedes encontrar personas que hablen tu idioma.\n'
            '• Si pierdes repentinamente tu trabajo, entra en RePose y encuentra nuevas oportunidades.\n\n'
            'La comunidad se basa en la ayuda mutua, sin juzgar a los empleadores. Con respeto y objetividad, RePose aumenta la transparencia en el mercado laboral.\n\n'
            'Habla con compatriotas en tu idioma, aunque no conozcas el idioma local. RePose une a las personas para compartir experiencias, información y oportunidades.';
        messages = [
          ('Alejandro', false, '¡Hola! Vi que trabajas en mi sector. Acabo de llegar y estoy buscando empleo. ¿Cómo es tu empresa?'),
          ('Elena', true, '¡Hola! Es un buen trabajo — el equipo es amable y los horarios estables. ¡Me alegra verte aquí! Puedo conectarte para el puesto.'),
          ('Alejandro', false, '¡Genial, muchas gracias!'),
          ('Elena', true, 'Una cosa más — si haces un CV con mi nombre, recibiré una bonificación por recomendación cuando contraten candidatos.'),
          ('Alejandro', false, '¡Estupendo! ¿Yo también recibiré un bono si trabajo allí y recomiendo a alguien?'),
          ('Elena', true, '¡Sí, por supuesto!'),
          ('Alejandro', false, '¡Perfecto! Muchas gracias por toda la información.'),
        ];
      case 'tr':
        welcomeText =
            'RePose\'a Hoş Geldiniz!\n\n'
            'Kimse bir işe "kör" gitmemelidir. RePose\'da bir şirket hakkında bilmek istediğiniz her şey — koşullar, saatler, ortam, maaş — başka biri zaten yaşadı ve size rehberlik edebilir. Bu, kariyeriniz için güvenli kararlar almanıza yardımcı olan anonim bir önleme aracıdır.\n\n'
            'Halihazırda çalışıyorsanız, deneyiminizi paylaşabilir ve başkalarına yardım edebilirsiniz — tıpkı başkalarının size yardım ettiği gibi. Aynı zamanda fırsatlar yaratabilirsiniz:\n'
            '• Şirketiniz personel arıyorsa topluluğu bilgilendirebilir ve bundan faydalanabilirsiniz.\n'
            '• Kimseyi tanımıyorsanız bulunduğunuz şehirde kendi dilinizi konuşan insanlar bulabilirsiniz.\n'
            '• İşinizi aniden kaybederseniz RePose\'a girin ve anında yeni fırsatlar bulun.\n\n'
            'Topluluk, işverenleri yargılamadan karşılıklı yardıma dayanmaktadır. Saygı ve tarafsızlıkla RePose, iş piyasasında şeffaflığı artırır.\n\n'
            'Yerel dili bilmeseniz bile hem şehrinizdeki hem de ülkenizdeki insanlarla kendi dilinizde konuşun. RePose, insanları deneyim, bilgi ve fırsatları paylaşmak için bir araya getirir.';
        messages = [
          ('Ali', false, 'Merhaba! Benim alanımda çalıştığını gördüm. Yeni geldim ve iş arıyorum. Şirketin nasıl?'),
          ('Ayşe', true, 'Merhaba! İyi bir iş — ekip dostane ve saatler istikrarlı. Seni burada görmek güzel! Pozisyon için seni bağlantıya geçirebilirim.'),
          ('Ali', false, 'Harika, çok teşekkürler!'),
          ('Ayşe', true, 'Bir şey daha — adımla CV yaparsan, aday alındığında şirketten tavsiye bonusu alırım.'),
          ('Ali', false, 'Süper! Ben de orada çalışıp birini tavsiye edersem bonus alır mıyım?'),
          ('Ayşe', true, 'Evet, tabii ki!'),
          ('Ali', false, 'Mükemmel! Tüm bilgiler için çok teşekkürler.'),
        ];
      case 'ar':
        welcomeText =
            'مرحباً بك في RePose!\n\n'
            'لا ينبغي لأحد أن يقبل وظيفة "بشكل أعمى". في RePose، كل ما تريد معرفته عن شركة ما — ظروف العمل، المواعيد، البيئة، الراتب — شخص آخر عاشه بالفعل ويمكنه إرشادك. إنها أداة وقاية مجهولة تساعدك على اتخاذ قرارات آمنة لمسيرتك المهنية.\n\n'
            'إذا كنت تعمل بالفعل، يمكنك مشاركة تجربتك ومساعدة الآخرين — كما ساعدك الآخرون. يمكنك أيضاً إنشاء الفرص:\n'
            '• إذا كانت شركتك تبحث عن موظفين، يمكنك إعلام المجتمع والاستفادة من ذلك.\n'
            '• إذا كنت لا تعرف أحداً، يمكنك إيجاد أشخاص يتحدثون لغتك في مدينتك.\n'
            '• إذا فقدت وظيفتك فجأة، ادخل إلى RePose وابحث فوراً عن فرص جديدة.\n\n'
            'يعتمد المجتمع على المساعدة المتبادلة دون الحكم على أصحاب العمل. باحترام وموضوعية، يزيد RePose من الشفافية في سوق العمل.\n\n'
            'تحدث مع مواطنيك بلغتك حتى لو لم تتقن اللغة المحلية. يجمع RePose الناس لتبادل الخبرات والمعلومات والفرص.';
        messages = [
          ('علي', false, 'مرحباً! رأيت أنك تعمل في مجالي. لقد وصلت للتو وأبحث عن عمل. كيف حال شركتك؟'),
          ('ليلى', true, 'مرحباً! إنه عمل جيد — الفريق ودود والمواعيد مستقرة. سعيدة برؤيتك هنا! يمكنني ربطك بالوظيفة المتاحة.'),
          ('علي', false, 'رائع، شكراً جزيلاً!'),
          ('ليلى', true, 'شيء آخر — إذا كتبت CV باسمي، سأحصل على مكافأة إحالة من الشركة عند توظيف المرشحين.'),
          ('علي', false, 'ممتاز! وهل سأحصل أنا أيضاً على مكافأة إذا عملت هناك وأحلت شخصاً ما؟'),
          ('ليلى', true, 'نعم، بالطبع!'),
          ('علي', false, 'مثالي! شكراً جزيلاً على كل المعلومات.'),
        ];
      default:
        welcomeText =
            'Welcome to RePose!\n\n'
            'No one should go into a job "blind." On RePose, whatever you want to know about a company — working conditions, hours, environment, pay — someone else has already experienced it and can guide you. It\'s an anonymous prevention tool that helps you make safe decisions about your career.\n\n'
            'If you\'re already working, you can share your experience and help others — just as others have helped you. You can also create opportunities:\n'
            '• If the company you work for is hiring, you can inform the community and benefit from it.\n'
            '• If you don\'t know anyone, you can find people who speak your language in the city where you are.\n'
            '• If you suddenly lose your job, log into RePose and instantly find new opportunities from the many available.\n\n'
            'The community is built on mutual support, without judging employers or targeting companies. With respect, responsibility, and objectivity, RePose increases transparency in the job market and allows every user to move forward with confidence.\n\n'
            'Talk to fellow nationals in your own language, even if you don\'t speak the local language. RePose brings people together to share experiences, information, and opportunities — building a living job network that works for everyone.';
        messages = [
          ('Alex', false, 'Hey! I saw you work in my field. I just arrived and I\'m looking for work. What\'s the company like?'),
          ('Elena', true, 'Hi! It\'s a good job — the team is friendly and the hours are stable. So glad to see you here! I can connect you about the position.'),
          ('Alex', false, 'That\'s awesome, thanks a lot!'),
          ('Elena', true, 'One more thing — if you put together a CV with my name on it, I\'ll earn a referral bonus from the company.'),
          ('Alex', false, 'Nice! Would I also get a bonus if I work there and refer someone?'),
          ('Elena', true, 'Yes, of course!'),
          ('Alex', false, 'Perfect! Thanks so much for all the info.'),
        ];
    }

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.welcomeTitle,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 10),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              welcomeText,
                              style: const TextStyle(fontSize: 14.5, height: 1.35),
                            ),
                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 12),
                            Text(
                              l10n.demoChatTitle,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 10),
                            for (final msg in messages) ...[
                              Align(
                                alignment: msg.$2 ? Alignment.centerRight : Alignment.centerLeft,
                                child: Column(
                                  crossAxisAlignment: msg.$2
                                      ? CrossAxisAlignment.end
                                      : CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 3, left: 4, right: 4),
                                      child: Text(
                                        msg.$1,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.black54,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      constraints: const BoxConstraints(maxWidth: 260),
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                      decoration: BoxDecoration(
                                        color: msg.$2
                                            ? const Color(0xFF2E7D32)
                                            : Colors.grey.shade200,
                                        borderRadius: BorderRadius.only(
                                          topLeft: const Radius.circular(16),
                                          topRight: const Radius.circular(16),
                                          bottomLeft: Radius.circular(msg.$2 ? 16 : 4),
                                          bottomRight: Radius.circular(msg.$2 ? 4 : 16),
                                        ),
                                      ),
                                      child: Text(
                                        msg.$3,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          height: 1.4,
                                          color: msg.$2 ? Colors.white : Colors.black87,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],
                            const SizedBox(height: 6),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(l10n.closeBtn),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 6,
                top: 6,
                child: IconButton(
                  icon: const Icon(Icons.close, size: 30),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // -------------------- participation helpers --------------------
  Map<String, dynamic> _pMap(Map<String, dynamic>? u) {
    final p = u?['participation'];
    if (p is Map) return Map<String, dynamic>.from(p);
    return <String, dynamic>{};
  }

  Map<String, dynamic> _asMap(dynamic v) {
    if (v is Map) return Map<String, dynamic>.from(v);
    return <String, dynamic>{};
  }

  String _s(dynamic v) => (v ?? '').toString().trim();
  int _toInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return 0;
  }

  Color _badgeColor(String badge) {
    switch (badge.toLowerCase()) {
      case 'elite':    return AppColors.ratingElite;
      case 'active':   return AppColors.ratingActive;
      case 'regular':  return AppColors.ratingRegular;
      case 'rookie':   return AppColors.ratingRookie;
      default:         return AppColors.ratingInactive;
    }
  }

  void _showRatingInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.star_outline, size: 20),
            SizedBox(width: 8),
            Text(
              'Τι είναι το Rating;',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
            ),
          ],
        ),
        content: const Text(
          'Το Rating αντικατοπτρίζει πόσο ενεργός και αξιόπιστος είναι ένας χρήστης στην κοινότητα του RePose.\n\n'
          'Όσο υψηλότερο το Rating, τόσο πιο αξιόπιστες οι πληροφορίες και οι συστάσεις που δίνει.\n\n'
          'Αυξάνεται όταν ο χρήστης:\n'
          '• Μοιράζεται πληροφορίες και εμπειρίες\n'
          '• Βοηθά άλλους μέσω chat\n'
          '• Δημοσιεύει αγγελίες ή ενημερώνει το προφίλ του\n\n'
          'Επίπεδα:\n'
          '🔴 Inactive — Νέος ή ανενεργός\n'
          '🟠 Rookie — Αρχίζει να συμμετέχει\n'
          '🔵 Regular — Τακτικό μέλος\n'
          '🟢 Active — Ενεργό μέλος\n'
          '🟣 Elite — Κορυφαία συμμετοχή',
          style: TextStyle(fontSize: 13.5, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _participationMiniCard({
    required Map<String, dynamic>? data,
    required Widget Function({required Widget child}) glassCard,
    required BuildContext context,
  }) {
    final p = _pMap(data);
    final badge = (p['badge'] ?? 'Inactive').toString();
    final score = _toInt(p['score100']);
    final color = _badgeColor(badge);

    return glassCard(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Rating',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => _showRatingInfo(context),
                  child: const Icon(
                    Icons.info_outline,
                    size: 15,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$score/100',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // -------------------- completion --------------------
  double _completion(Map<String, dynamic>? data) {
    if (data == null) return 0;

    bool ok(dynamic v) => (v ?? '').toString().trim().isNotEmpty;

    final checks = <bool>[
      ok(data['nickname']),
      ok(data['age']),
      ok(data['job']),
      ok(data['country']),
    ];

    final done = checks.where((x) => x).length;
    return done / checks.length;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;

    final authRepo = AuthRepo();
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Center(child: Text(l10n.notLoggedIn));
    }

    final uid = user.uid;
    final safeTop = MediaQuery.of(context).padding.top;

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = snap.data?.data();
        final work = _asMap(data?['work']);
        final company = _s(work['company']);
        final workCity = _s(work['city']);
        final workCountry = _s(work['country']);

        final workLine = [
          if (company.isNotEmpty) company,
          if (workCity.isNotEmpty) workCity,
          if (workCountry.isNotEmpty) workCountry,
        ].join(' • ');

        final completion = _completion(data);
        final percent = (completion * 100).round();

        final email = (data?['email'] ?? user.email ?? '').toString();
        final nickname = (data?['nickname'] ?? '').toString();
        final age = (data?['age'] ?? '').toString();
        final job = (data?['job'] ?? '').toString();
        final jobSpecialty = (data?['jobSpecialty'] ?? '').toString();
        final country = (data?['country'] ?? '').toString();
        final residence = (data?['residence'] ?? '').toString();
        final city = (data?['city'] ?? '').toString();
        final avatar = (data?['avatar'] ?? '').toString();
        final isBusinessOwner = data?['isBusinessOwner'] == true;

        final createdAtTs = data?['createdAt'];
        String memberSinceText = '';
        if (createdAtTs is Timestamp) {
          final dt = createdAtTs.toDate();
          final months = [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
            'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
          ];
          memberSinceText = '${months[dt.month - 1]} ${dt.year}';
        }

        Widget avatarWidget() {
          if (avatar.startsWith('assets/')) {
            return CircleAvatar(radius: 34, backgroundImage: AssetImage(avatar));
          }
          if (avatar.startsWith('http')) {
            return CircleAvatar(
              radius: 34,
              backgroundImage: CachedNetworkImageProvider(avatar),
            );
          }
          return const CircleAvatar(radius: 34, child: Icon(Icons.person));
        }

        Widget glassCard({required Widget child}) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
            ),
            child: child,
          );
        }

        TextStyle labelStyle() => TextStyle(
          color: Colors.white.withValues(alpha: 0.80),
          fontWeight: FontWeight.w700,
          fontSize: 12.5,
        );

        TextStyle valueStyle() => const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 14.5,
        );

        Widget rowField(String label, String value) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                SizedBox(width: 92, child: Text(label, style: labelStyle())),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    value.isEmpty ? l10n.dash : value,
                    style: valueStyle(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(14, safeTop + 6, 14, 120),
            child: Column(
              children: [
                glassCard(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Stack(
                      children: [
                        Row(
                          children: [
                            avatarWidget(),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          nickname.isEmpty ? l10n.userGeneric : nickname,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 18,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (isBusinessOwner) ...[
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFB300),
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: const Text(
                                        '👑 Επιχείρηση',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(999),
                                    child: LinearProgressIndicator(
                                      value: completion.clamp(0.0, 1.0),
                                      minHeight: 10,
                                      backgroundColor: Colors.white.withValues(alpha: 0.20),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    l10n.profileCompletion(percent),
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.85),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                _participationMiniCard(data: data, glassCard: glassCard, context: context),

                const SizedBox(height: 12),

                // -------- Timer αγγελίας --------
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance
                      .collection('job_posts')
                      .where('createdBy', isEqualTo: uid)
                      .where('type', isEqualTo: 'hiring')
                      .orderBy('createdAt', descending: true)
                      .limit(1)
                      .snapshots(),
                  builder: (context, jobSnap) {
                    if (!jobSnap.hasData || jobSnap.data!.docs.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    final jobDoc = jobSnap.data!.docs.first;
                    final jobData = jobDoc.data();
                    final timerEnabled = jobData['timerEnabled'] == true;
                    final createdAt = jobData['createdAt'] is Timestamp
                        ? jobData['createdAt'] as Timestamp
                        : null;
                    final title = (jobData['title'] ?? '').toString().trim();

                    if (createdAt == null) return const SizedBox.shrink();

                    return Column(
                      children: [
                        glassCard(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.timer_outlined,
                                        color: Colors.white, size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      l10n.jobTimerTitle,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const Spacer(),
                                    Switch(
                                      value: timerEnabled,
                                      activeThumbColor: Colors.greenAccent,
                                      onChanged: (val) async {
                                        await FirebaseFirestore.instance
                                            .collection('job_posts')
                                            .doc(jobDoc.id)
                                            .update({'timerEnabled': val});
                                      },
                                    ),
                                  ],
                                ),
                                if (title.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.75),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                                if (timerEnabled) ...[
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      const Icon(Icons.access_time,
                                          color: Colors.white70, size: 16),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${l10n.jobTimerRefresh} ',
                                        style: TextStyle(
                                          color: Colors.white.withValues(alpha: 0.75),
                                          fontSize: 13,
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
                                ] else ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    l10n.jobTimerDisabled,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.55),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    );
                  },
                ),

                glassCard(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        rowField(l10n.email, email),
                        rowField(l10n.nickname, nickname),
                        rowField(l10n.age, age),
                        rowField(l10n.job, LocaleUtils.job(job, locale)),
                        if (jobSpecialty.isNotEmpty)
                          rowField(locale == 'el' ? 'Ειδικότητα' : 'Specialty', LocaleUtils.specialty(jobSpecialty, locale)),
                        rowField(l10n.country, LocaleUtils.country(country, locale)),
                        if (residence.isNotEmpty)
                          rowField(l10n.filterResidence, LocaleUtils.country(residence, locale)),
                        if (city.isNotEmpty)
                          rowField('📍 ${locale == 'el' ? 'Πόλη' : 'City'}', city),
                        if (workLine.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          rowField(l10n.work, workLine),
                        ],
                        if (memberSinceText.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          rowField(l10n.memberSince, memberSinceText),
                        ]
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                glassCard(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const AvatarPickerScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.image_outlined, size: 24),
                            label: Text(l10n.changeAvatar),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => EditProfileScreen(userData: data ?? {}),
                                ),
                              );
                            },
                            icon: const Icon(Icons.edit_outlined, size: 24),
                            label: Text(l10n.editProfile),
                          ),
                        ),

                        // ✅ Notification toggle for job posts
                        const SizedBox(height: 10),
                        StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                          stream: FirebaseFirestore.instance
                              .collection('users')
                              .doc(FirebaseAuth.instance.currentUser?.uid ?? '')
                              .snapshots(),
                          builder: (context, snap) {
                            final notifyJobs = snap.data?.data()?['notifyJobPosts'] != false;
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.work_outline, color: Colors.white, size: 22),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      l10n.notifyJobPosts,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  Switch(
                                    value: notifyJobs,
                                    activeThumbColor: Colors.greenAccent,
                                    onChanged: (val) async {
                                      final uid = FirebaseAuth.instance.currentUser?.uid;
                                      if (uid == null) return;
                                      await FirebaseFirestore.instance
                                          .collection('users')
                                          .doc(uid)
                                          .set({'notifyJobPosts': val}, SetOptions(merge: true));
                                      // Keep the FCM topic subscription in sync
                                      // immediately — otherwise toggling off
                                      // wouldn't take effect until the next app
                                      // launch.
                                      final fm = FirebaseMessaging.instance;
                                      if (val) {
                                        await fm.subscribeToTopic(PushService.topicJobPosts);
                                      } else {
                                        await fm.unsubscribeFromTopic(PushService.topicJobPosts);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),

                        // ✅ NEW: how it works button under profile
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: OutlinedButton.icon(
                            onPressed: () => _showHowItWorksDialog(context, l10n),
                            icon: const Icon(Icons.info_outline, size: 24),
                            label: Text(l10n.howItWorksBtn),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const SettingsScreen()),
                            ),
                            icon: const Icon(Icons.settings_outlined, size: 24),
                            label: Text(l10n.settings),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: ElevatedButton.icon(
                            onPressed: authRepo.signOut,
                            icon: const Icon(Icons.logout, size: 24),
                            label: Text(l10n.logout),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}