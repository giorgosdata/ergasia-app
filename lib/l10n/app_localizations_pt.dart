// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Repose';

  @override
  String get home => 'Início';

  @override
  String get jobs => 'Empregos';

  @override
  String get chat => 'Chat';

  @override
  String get profile => 'Perfil';

  @override
  String get settings => 'Configurações';

  @override
  String get language => 'Idioma';

  @override
  String get dash => '—';

  @override
  String get open => 'Aberto';

  @override
  String get newJobs => 'Novas vagas de emprego';

  @override
  String get seeAll => 'Ver tudo';

  @override
  String get newGeneric => 'Novo';

  @override
  String newJobSnack(String title) {
    return 'Nova vaga de emprego: $title';
  }

  @override
  String jobsNoAccess(String error) {
    return 'Não tenho acesso às vagas de emprego (regras): $error';
  }

  @override
  String get noTitle => '(Sem título)';

  @override
  String get filterCountry => 'País de origem';

  @override
  String get filterJob => 'Emprego';

  @override
  String get allFem => 'Todas';

  @override
  String get allNeut => 'Todos';

  @override
  String get clearFilters => 'Limpar';

  @override
  String usersCount(int count) {
    return '$count utilizadores';
  }

  @override
  String get noUsersFoundWithFilters =>
      'Nenhum utilizador encontrado com estes filtros.';

  @override
  String get userGeneric => 'Utilizador';

  @override
  String get jobTypeHiring => '📢 Contratando';

  @override
  String get jobTypeJobSeeking => '🔍 À procura de emprego';

  @override
  String get statusPrivate => '🔒 Privado';

  @override
  String get statusHiring => '📢 Contratando';

  @override
  String get statusOpenToWork => '🔍 Disponível para trabalhar';

  @override
  String get statusOpenToOpportunities => '🤝 Aberto a propostas';

  @override
  String get statusNewInMarket => '🧭 Novo no mercado de trabalho';

  @override
  String get ctaSendMessage => 'Enviar mensagem';

  @override
  String get ctaHiring => 'Contratando';

  @override
  String get ctaLookingForJob => 'À procura de emprego';

  @override
  String get ctaNewInMarket => 'Novo no mercado';

  @override
  String get ctaOpenToOpportunities => 'Aberto a oportunidades';

  @override
  String get timeJustNow => 'agora mesmo';

  @override
  String timeMinutesAgo(int minutes) {
    return 'há $minutes min';
  }

  @override
  String timeHoursAgo(int hours) {
    return 'há $hours horas';
  }

  @override
  String timeDaysAgo(int days) {
    return 'há $days dias';
  }

  @override
  String timeWeeksAgo(int weeks) {
    return 'há $weeks semanas';
  }

  @override
  String get notLoggedIn => 'Não autenticado';

  @override
  String profileCompletion(int percent) {
    return '$percent% completo';
  }

  @override
  String get email => 'E-mail';

  @override
  String get nickname => 'Alcunha';

  @override
  String get age => 'Idade';

  @override
  String get country => 'País de origem';

  @override
  String get work => 'Trabalho';

  @override
  String get changeAvatar => 'Alterar avatar';

  @override
  String get editProfile => 'Editar perfil';

  @override
  String get logout => 'Terminar sessão';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get helpSupport => 'Ajuda / Suporte';

  @override
  String get deleteAccount => 'Eliminar conta';

  @override
  String get deleteAccountSubtitle => 'Esta ação é permanente.';

  @override
  String get deleteAccountConfirm =>
      'Tem certeza que deseja eliminar a sua conta? Isto não pode ser desfeito.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get accountDeleted => 'Conta eliminada.';

  @override
  String get deleteNeedsRecentLogin =>
      'Por razões de segurança, inicie sessão novamente e tente outra vez.';

  @override
  String get error => 'Erro';

  @override
  String get supportTitle => 'Suporte';

  @override
  String get supportBody =>
      'Se precisar de ajuda, pode contactar-nos ou ler a orientação aqui.';

  @override
  String get supportDeleteHintTitle => 'Problemas ao eliminar a sua conta?';

  @override
  String get supportDeleteHintBody =>
      'Se vir uma mensagem sobre a necessidade de um início de sessão recente, encerre a sessão, inicie novamente e depois tente eliminar a conta.';

  @override
  String get supportPrivacyTitle => 'Privacidade e dados';

  @override
  String get supportPrivacyBody =>
      'Os seus dados são armazenados em segurança. Pode eliminar a sua conta nas Configurações.';

  @override
  String get tapToCopy => 'toque para copiar';

  @override
  String get copiedToClipboard => 'Copiado para a área de transferência';

  @override
  String get mapTitle => 'Mapa';

  @override
  String get refresh => 'Atualizar';

  @override
  String get distance => 'Distância';

  @override
  String get me => 'Você';

  @override
  String mapHeaderSubtitle(int count, String km) {
    return '$count utilizadores próximos • até ${km}km';
  }

  @override
  String mapRadiusHint(int km, int maxKm) {
    return 'Mostra utilizadores até $km km (máx $maxKm km)';
  }

  @override
  String get statusPrivateShort => '🔒 Privado';

  @override
  String get statusOpenShort => '🌍 Aberto';

  @override
  String get statusAvailableShort => '🔍 Disponível';

  @override
  String get statusNewShort => '🧭 Novo';

  @override
  String get statusHiringShort => '📢 Contratando';

  @override
  String get tapForProfileHint =>
      'Toque para ver perfil • O pin tem jitter de privacidade ✅';

  @override
  String languageLabel(String lang) {
    return 'Idioma: $lang';
  }

  @override
  String get saveUpper => 'GUARDAR';

  @override
  String get save => 'Guardar';

  @override
  String get ok => 'OK';

  @override
  String get edit => 'Editar';

  @override
  String get maxShort => 'MÁX';

  @override
  String get enterNickname => 'Insira alcunha';

  @override
  String get nicknameTooShort => 'Pelo menos 2 caracteres';

  @override
  String get enterAge => 'Insira a idade';

  @override
  String get ageMustBeNumber => 'A idade deve ser um número';

  @override
  String get ageMustBe18 => 'Deve ter 18 anos ou mais';

  @override
  String get ageInvalid => 'Insira uma idade válida';

  @override
  String get errNicknameRequired => 'Insira alcunha';

  @override
  String get errNicknameMin2 => 'Pelo menos 2 caracteres';

  @override
  String get errAgeRequired => 'Insira a idade';

  @override
  String get errAgeMustBeNumber => 'A idade deve ser um número';

  @override
  String get errAge18plus => 'Deve ter 18 anos ou mais';

  @override
  String get errAgeInvalid => 'Insira uma idade válida';

  @override
  String get selectJob => 'Selecionar emprego';

  @override
  String get selectCountry => 'Selecionar país';

  @override
  String get selectGender => 'Selecionar género';

  @override
  String get selectLanguages => 'Selecionar idiomas';

  @override
  String get errPickJob => 'Selecionar emprego';

  @override
  String get errPickCountry => 'Selecionar país';

  @override
  String get errPickResidence => 'Selecionar país de residência';

  @override
  String get errPickGender => 'Selecionar género';

  @override
  String get errPickLanguages => 'Selecionar pelo menos um idioma';

  @override
  String get errPickWorkCountry => 'Selecionar país de trabalho';

  @override
  String get errWorkCityRequired => 'Insira a cidade de trabalho';

  @override
  String get errCompanyRequired => 'Insira o nome da empresa';

  @override
  String get editProfileTitle => 'Editar perfil';

  @override
  String get otherDots => 'Outro…';

  @override
  String get customJob => 'Emprego personalizado';

  @override
  String get customJobHint => 'Escreva o seu emprego';

  @override
  String get customJobRequired => 'Escreva o seu emprego';

  @override
  String get customCountry => 'País personalizado';

  @override
  String get customCountryHint => 'Escreva o seu país';

  @override
  String get customCountryRequired => 'Escreva o seu país';

  @override
  String get statusPickOne => 'Estado (escolha 1)';

  @override
  String get statusNone => '— Nenhum';

  @override
  String get statusPrivateSubtitle => 'O seu estado está oculto para os outros';

  @override
  String get searchNicknameOrEmail => 'Pesquisar alcunha ou e-mail…';

  @override
  String get gender => 'Género';

  @override
  String get genderMale => 'Masculino';

  @override
  String get genderFemale => 'Feminino';

  @override
  String get genderOther => 'Outro';

  @override
  String get languages => 'Idiomas';

  @override
  String get spokenLanguages => 'Idiomas falados';

  @override
  String get workSection => 'Trabalho';

  @override
  String get worksNow => 'A trabalhar atualmente';

  @override
  String get companyHint => 'ex. Google, IKEA…';

  @override
  String get workCountryOptional => 'País de trabalho';

  @override
  String get selectWorkCountry => 'Selecionar país de trabalho';

  @override
  String get workCityOptional => 'Cidade / área de trabalho';

  @override
  String get pastJobsTitle => 'Empregos anteriores (máx 3)';

  @override
  String get pastJobsEmpty => 'Sem empregos anteriores ainda.';

  @override
  String pastJobsAddCount(int count) {
    return 'Adicionar ($count/3)';
  }

  @override
  String get pastJobAddTitle => 'Adicionar emprego anterior';

  @override
  String get pastJobEditTitle => 'Editar emprego anterior';

  @override
  String get pastJobFieldTitle => 'Título';

  @override
  String get pastJobHintTitle => 'ex. Barista';

  @override
  String get pastJobFieldSector => 'Setor';

  @override
  String get pastJobHintSector => 'ex. Hotelaria';

  @override
  String get pastJobFieldCountry => 'País';

  @override
  String get pastJobFieldCity => 'Cidade';

  @override
  String get pastJobHintCity => 'ex. Atenas';

  @override
  String get company => 'Empresa';

  @override
  String languagesPickerTitle(int count, int max) {
    return 'Idiomas ($count/$max)';
  }

  @override
  String get noChatsYet => 'Ainda não tem mensagens.';

  @override
  String get chatDeleteTitle => 'Eliminar chat';

  @override
  String get chatDeleteBody =>
      'Deseja eliminá-lo apenas para si ou para todos?';

  @override
  String get chatDeleteOnlyMe => 'Apenas para mim';

  @override
  String get chatDeleteForAll => 'Para todos';

  @override
  String get confirmTitle => 'Tem a certeza?';

  @override
  String get chatDeleteForAllConfirmBody =>
      'Isto irá eliminar o chat para todos (permanentemente).';

  @override
  String get jobMarketplace => 'Mercado de emprego';

  @override
  String jobMarketplaceCount(int count) {
    return '$count publicações • Mercado de emprego';
  }

  @override
  String get jobsFilterAll => 'Todos';

  @override
  String get jobsFilterHiring => '📢 Contratando';

  @override
  String get jobsFilterJobSeek => '🔍 Procura emprego';

  @override
  String get jobsCategoryAll => 'Todos';

  @override
  String get jobCategoryJobs => '💼 Empregos';

  @override
  String get jobCategoryCollaboration => '🤝 Colaboração';

  @override
  String get jobCategoryTasks => '✅ Tarefas';

  @override
  String get jobCategoryMiniJobs => '⚡ Mini empregos';

  @override
  String get jobsEmpty => 'Sem publicações ainda.';

  @override
  String get jobDeleteTitle => 'Eliminar publicação?';

  @override
  String get jobDeleteBody => 'Tem a certeza de que deseja eliminá-lo?';

  @override
  String jobsByAuthor(String name) {
    return 'Por: $name';
  }

  @override
  String get jobsMineBadge => 'Seu';

  @override
  String get selectCountryOptional => 'Selecionar país (opcional)';

  @override
  String get workCityAreaOptional => 'Cidade/área de trabalho (opcional)';

  @override
  String get notifyJobPosts => 'Notificações de vagas';

  @override
  String get howItWorksBtn => 'Como funciona';

  @override
  String get termsOfService => 'Termos de uso';

  @override
  String get completeProfileTitle => 'Complete o seu perfil';

  @override
  String get completeProfileSubtitle =>
      'Preencha os campos obrigatórios para aparecer na comunidade.';

  @override
  String get other => 'Outro…';

  @override
  String get searchCountry => 'Pesquisar país…';

  @override
  String get pickCountry => 'Escolha um país';

  @override
  String get searchJob => 'Pesquisar emprego…';

  @override
  String get pickJob => 'Escolha um emprego';

  @override
  String get job => 'Emprego';

  @override
  String get loginTitle => 'Entrar';

  @override
  String get password => 'Senha';

  @override
  String get loginButton => 'Entrar';

  @override
  String get googleSignIn => 'Continuar com Google';

  @override
  String get captchaWrong => 'Resposta errada';

  @override
  String get captchaRefresh => 'Nova pergunta';

  @override
  String get noAccount => 'Não tem conta?';

  @override
  String get registerBtn => 'Registar';

  @override
  String get registerTitle => 'Criar conta';

  @override
  String get infoDemo => 'Info / Demo';

  @override
  String get welcomeTitle => 'Bem-vindo!';

  @override
  String get demoChatTitle => 'Exemplo de chat';

  @override
  String get continueBtn => 'Continuar';

  @override
  String get closeBtn => 'Fechar';

  @override
  String get jobsBannerTitle => 'Procurando emprego?';

  @override
  String get jobsBannerSubtitle => 'Veja os anúncios agora →';

  @override
  String get jobsBannerButton => 'Vagas';

  @override
  String get lastSeenOffline => 'offline';

  @override
  String get lastSeenJustNow => 'visto: agora mesmo';

  @override
  String lastSeenMinutes(int minutes) => 'visto: há $minutes min';

  @override
  String lastSeenHours(int hours) => 'visto: há $hours horas';

  @override
  String lastSeenDays(int days) => 'visto: há $days dias';

  @override
  String get chatTyping => 'digitando…';

  @override
  String get chatToday => 'Hoje';

  @override
  String get chatYesterday => 'Ontem';
  @override
  String get filterResidence => 'País de residência';

  @override
  String get workModeLabel => 'Modalidade de trabalho';

  @override
  String get workModeRemote => 'Remoto';

  @override
  String get workModeHybrid => 'Híbrido';

  @override
  String get workModeOnsite => 'Presencial';

  @override
  String get jobTimerTitle => 'Job Ad Timer';

  @override
  String get jobTimerDisabled => 'Timer disabled';

  @override
  String get jobTimerRefresh => 'Renova em';


  @override
  String get msgActionsTitle => 'Mensagem';

  @override
  String get msgActionsSubtitle => 'O que você quer fazer?';

  @override
  String get msgDeleteForMe => 'Apagar para mim';

  @override
  String get msgDeleteForAll => 'Apagar para todos';

  @override
  String get msgDeleteForAllTitle => 'Apagar para todos?';

  @override
  String get msgDeleteForAllBody => 'Isso apagará a mensagem permanentemente para todos.';

  @override
  String get msgReportMessage => 'Denunciar mensagem';

  @override
  String get reportUserAction => 'Denunciar utilizador';

  @override
  String get reportTitle => 'Denúncia';

  @override
  String get reportReasonLabel => 'Motivo';

  @override
  String get reportDetailsLabel => 'Detalhes (opcional)';

  @override
  String get reportSend => 'Enviar';

  @override
  String get reportSent => 'Denúncia enviada.';

  @override
  String get errAlreadyReported => 'Você já enviou uma denúncia.';

  @override
  String get errReportLimit => 'Você atingiu o limite de denúncias para hoje (3).';

  @override
  String get errPermissionDenied => 'Esta ação não é permitida.';

  @override
  String get errGeneric => 'Algo correu mal. Por favor, tente novamente.';

  @override
  String get chatMessageHint => 'Escreva uma mensagem...';

  @override
  String get reportReasonSpam => 'Spam/Golpe';

  @override
  String get reportReasonHarassment => 'Assédio';

  @override
  String get reportReasonHate => 'Discurso de ódio/Racismo';

  @override
  String get reportReasonSexual => 'Conteúdo sexual';

  @override
  String get reportReasonThreat => 'Ameaças/Violência';

  @override
  String get reportReasonFake => 'Perfil falso';

  @override
  String get reportReasonOther => 'Outro';


  @override
  String get memberSince => 'Membro desde';

  @override
  String get fullName => 'Nome de usuário';

  @override
  String get businessOwnerBannerTitle => '👑 Proprietário de Negócio';

  @override
  String get businessOwnerBannerSubtitle => 'O seu perfil está marcado como proprietário de negócio.';

  @override
  String get filters => 'Filters';

  @override
  String get apply => 'Apply';
  @override
  String get onlineStatus => 'Online';

  @override
  String get offlineStatus => 'Offline';

  @override
  String get lastSeenLabel => 'Last seen';

  @override
  String get locationShort => 'Loc';

  @override
  String get viewPost => '📋 View post';


  @override
  String get newMessage => 'New message';

  @override
  String get userNotFound => 'User not found.';

  @override
  String get jobPost => 'Job Post';

  @override
  String get jobPostNoLongerExists => 'This job post no longer exists.';

  @override
  String get translate => 'Translate';

  @override
  String get translating => 'Translating…';

  @override
  String get original => 'Original';

  @override
  String get alreadyInAppLanguage => 'Text is already in the app language.';

  @override
  String get jobAuthorNotFound => 'Could not find the post creator.';

  @override
  String get ownPost => 'This is your own post.';

  @override
  String get usageInstructions => 'Usage Instructions';

  @override
  String get iconsGuide => 'Icons guide';

  @override
  String get errEmailRequired => 'Enter email';

  @override
  String get errEmailInvalid => 'Invalid email';

  @override
  String get errPasswordRequired => 'Enter password';

  @override
  String get errPasswordMin6 => 'At least 6 characters';

  @override
  String errFieldRequired(String label) => 'Fill in: \$label';

  @override
  String get helpUsersListTitle => 'User list';

  @override
  String get helpUsersListBody =>
      'You can see all registered users. Tap on a user to see their full profile.';

  @override
  String get helpFiltersTitle => 'Search filters';

  @override
  String get helpFiltersBody =>
      'Use the filters (country / job) at the top of the list to quickly find what you\'re looking for.';

  @override
  String get helpNewBadgeTitle => 'NEW badge';

  @override
  String get helpNewBadgeBody =>
      'The red "NEW" appears next to the contact button when the user has an active hiring post.';

  @override
  String get helpTimerTitle => 'Post timer';

  @override
  String get helpTimerBody =>
      'A 1-hour countdown timer appears below the contact button for Hiring posts — shows how long until the next renewal.';

  @override
  String get helpSendMsgTitle => 'Send message';

  @override
  String get helpSendMsgBody =>
      'Tap the button next to any user to send them a message. A red dot on the Chat tab means you have unread messages.';

  @override
  String get helpJobPostsTitle => 'Job posts';

  @override
  String get helpJobPostsBody =>
      'From the Job Posts tab you can see all active posts or publish your own. A red dot on the tab means a new post.';

  @override
  String get helpMapTitle => 'Map';

  @override
  String get helpMapBody =>
      'From the Map tab you can see nearby users geographically.';

  @override
  String get helpProfileTitle => 'Profile & Settings';

  @override
  String get helpProfileBody =>
      'From the Profile tab you can edit your info, publish a post (Hiring / Job Seeking), enable or disable the timer, and change your settings.';
}
