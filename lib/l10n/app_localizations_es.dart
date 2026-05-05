// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Repose';

  @override
  String get home => 'Inicio';

  @override
  String get jobs => 'Empleos';

  @override
  String get chat => 'Chat';

  @override
  String get profile => 'Perfil';

  @override
  String get settings => 'Ajustes';

  @override
  String get language => 'Idioma';

  @override
  String get dash => '—';

  @override
  String get open => 'Abierto';

  @override
  String get newJobs => 'Nuevas ofertas de trabajo';

  @override
  String get seeAll => 'Ver todo';

  @override
  String get newGeneric => 'Nuevo';

  @override
  String newJobSnack(String title) {
    return 'Nueva oferta de trabajo: $title';
  }

  @override
  String jobsNoAccess(String error) {
    return 'No tengo acceso a las ofertas de trabajo (reglas): $error';
  }

  @override
  String get noTitle => '(Sin título)';

  @override
  String get filterCountry => 'País de origen';

  @override
  String get filterJob => 'Empleo';

  @override
  String get allFem => 'Todas';

  @override
  String get allNeut => 'Todos';

  @override
  String get clearFilters => 'Limpiar';

  @override
  String usersCount(int count) {
    return '$count usuarios';
  }

  @override
  String get noUsersFoundWithFilters =>
      'No se encontraron usuarios con estos filtros.';

  @override
  String get userGeneric => 'Usuario';

  @override
  String get jobTypeHiring => '📢 Contratando';

  @override
  String get jobTypeJobSeeking => '🔍 Buscando empleo';

  @override
  String get statusPrivate => '🔒 Privado';

  @override
  String get statusHiring => '📢 Contratando';

  @override
  String get statusOpenToWork => '🔍 Abierto a trabajar';

  @override
  String get statusOpenToOpportunities => '🤝 Abierto a propuestas';

  @override
  String get statusNewInMarket => '🧭 Nuevo en el mercado laboral';

  @override
  String get ctaSendMessage => 'Enviar mensaje';

  @override
  String get ctaHiring => 'Contratando';

  @override
  String get ctaLookingForJob => 'Buscando trabajo';

  @override
  String get ctaNewInMarket => 'Nuevo en el mercado';

  @override
  String get ctaOpenToOpportunities => 'Abierto a oportunidades';

  @override
  String get timeJustNow => 'ahora mismo';

  @override
  String timeMinutesAgo(int minutes) {
    return 'hace $minutes min';
  }

  @override
  String timeHoursAgo(int hours) {
    return 'hace $hours horas';
  }

  @override
  String timeDaysAgo(int days) {
    return 'hace $days días';
  }

  @override
  String timeWeeksAgo(int weeks) {
    return 'hace $weeks semanas';
  }

  @override
  String get notLoggedIn => 'No has iniciado sesión';

  @override
  String profileCompletion(int percent) {
    return '$percent% completo';
  }

  @override
  String get email => 'Correo electrónico';

  @override
  String get nickname => 'Apodo';

  @override
  String get age => 'Edad';

  @override
  String get country => 'País de origen';

  @override
  String get work => 'Trabajo';

  @override
  String get changeAvatar => 'Cambiar avatar';

  @override
  String get editProfile => 'Editar perfil';

  @override
  String get logout => 'Cerrar sesión';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get helpSupport => 'Ayuda / Soporte';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get deleteAccountSubtitle => 'Esta acción es permanente.';

  @override
  String get deleteAccountConfirm =>
      '¿Estás seguro de que quieres eliminar tu cuenta? Esto no se puede deshacer.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get accountDeleted => 'Cuenta eliminada.';

  @override
  String get deleteNeedsRecentLogin =>
      'Por razones de seguridad, inicia sesión de nuevo e inténtalo otra vez.';

  @override
  String get error => 'Error';

  @override
  String get supportTitle => 'Soporte';

  @override
  String get supportBody =>
      'Si necesitas ayuda, puedes contactarnos o leer la guía aquí.';

  @override
  String get supportDeleteHintTitle => '¿Problemas para eliminar tu cuenta?';

  @override
  String get supportDeleteHintBody =>
      'Si ves un mensaje sobre la necesidad de un inicio de sesión reciente, cierra sesión, vuelve a iniciar sesión e intenta eliminar la cuenta.';

  @override
  String get supportPrivacyTitle => 'Privacidad y datos';

  @override
  String get supportPrivacyBody =>
      'Tus datos están almacenados de forma segura. Puedes eliminar tu cuenta desde Ajustes.';

  @override
  String get tapToCopy => 'toca para copiar';

  @override
  String get copiedToClipboard => 'Copiado al portapapeles';

  @override
  String get mapTitle => 'Mapa';

  @override
  String get refresh => 'Actualizar';

  @override
  String get distance => 'Distancia';

  @override
  String get me => 'Tú';

  @override
  String mapHeaderSubtitle(int count, String km) {
    return '$count usuarios cerca • hasta ${km}km';
  }

  @override
  String mapRadiusHint(int km, int maxKm) {
    return 'Muestra usuarios hasta $km km (máx $maxKm km)';
  }

  @override
  String get statusPrivateShort => '🔒 Privado';

  @override
  String get statusOpenShort => '🌍 Abierto';

  @override
  String get statusAvailableShort => '🔍 Disponible';

  @override
  String get statusNewShort => '🧭 Nuevo';

  @override
  String get statusHiringShort => '📢 Contratando';

  @override
  String get tapForProfileHint =>
      'Toca para ver perfil • El pin tiene jitter de privacidad ✅';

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
  String get enterNickname => 'Ingresa tu apodo';

  @override
  String get nicknameTooShort => 'Al menos 2 caracteres';

  @override
  String get enterAge => 'Ingresa tu edad';

  @override
  String get ageMustBeNumber => 'La edad debe ser un número';

  @override
  String get ageMustBe18 => 'Debes tener 18 años o más';

  @override
  String get ageInvalid => 'Ingresa una edad válida';

  @override
  String get errNicknameRequired => 'Ingresa tu apodo';

  @override
  String get errNicknameMin2 => 'Al menos 2 caracteres';

  @override
  String get errAgeRequired => 'Ingresa tu edad';

  @override
  String get errAgeMustBeNumber => 'La edad debe ser un número';

  @override
  String get errAge18plus => 'Debes tener 18 años o más';

  @override
  String get errAgeInvalid => 'Ingresa una edad válida';

  @override
  String get selectJob => 'Selecciona empleo';

  @override
  String get selectCountry => 'Selecciona país';

  @override
  String get selectGender => 'Selecciona género';

  @override
  String get selectLanguages => 'Selecciona idiomas';

  @override
  String get errPickJob => 'Selecciona empleo';

  @override
  String get errPickCountry => 'Selecciona país';

  @override
  String get errPickResidence => 'Selecciona país de residencia';

  @override
  String get errPickGender => 'Selecciona género';

  @override
  String get errPickLanguages => 'Selecciona al menos un idioma';

  @override
  String get errPickWorkCountry => 'Selecciona país de trabajo';

  @override
  String get errWorkCityRequired => 'Ingresa la ciudad de trabajo';

  @override
  String get errCompanyRequired => 'Ingresa el nombre de la empresa';

  @override
  String get editProfileTitle => 'Editar perfil';

  @override
  String get otherDots => 'Otro…';

  @override
  String get customJob => 'Empleo personalizado';

  @override
  String get customJobHint => 'Escribe tu empleo';

  @override
  String get customJobRequired => 'Escribe tu empleo';

  @override
  String get customCountry => 'País personalizado';

  @override
  String get customCountryHint => 'Escribe tu país';

  @override
  String get customCountryRequired => 'Escribe tu país';

  @override
  String get statusPickOne => 'Estado (elige 1)';

  @override
  String get statusNone => '— Ninguno';

  @override
  String get statusPrivateSubtitle => 'Tu estado está oculto para los demás';

  @override
  String get searchNicknameOrEmail => 'Buscar apodo o correo…';

  @override
  String get gender => 'Género';

  @override
  String get genderMale => 'Masculino';

  @override
  String get genderFemale => 'Femenino';

  @override
  String get genderOther => 'Otro';

  @override
  String get languages => 'Idiomas';

  @override
  String get spokenLanguages => 'Idiomas hablados';

  @override
  String get workSection => 'Trabajo';

  @override
  String get worksNow => 'Trabajando actualmente';

  @override
  String get companyHint => 'p. ej. Google, IKEA…';

  @override
  String get workCountryOptional => 'País de trabajo';

  @override
  String get selectWorkCountry => 'Selecciona país de trabajo';

  @override
  String get workCityOptional => 'Ciudad / área de trabajo';

  @override
  String get pastJobsTitle => 'Empleos anteriores (máx 3)';

  @override
  String get pastJobsEmpty => 'Sin empleos anteriores aún.';

  @override
  String pastJobsAddCount(int count) {
    return 'Añadir ($count/3)';
  }

  @override
  String get pastJobAddTitle => 'Añadir empleo anterior';

  @override
  String get pastJobEditTitle => 'Editar empleo anterior';

  @override
  String get pastJobFieldTitle => 'Título';

  @override
  String get pastJobHintTitle => 'p. ej. Barista';

  @override
  String get pastJobFieldSector => 'Sector';

  @override
  String get pastJobHintSector => 'p. ej. Hostelería';

  @override
  String get pastJobFieldCountry => 'País';

  @override
  String get pastJobFieldCity => 'Ciudad';

  @override
  String get pastJobHintCity => 'p. ej. Atenas';

  @override
  String get company => 'Empresa';

  @override
  String languagesPickerTitle(int count, int max) {
    return 'Idiomas ($count/$max)';
  }

  @override
  String get noChatsYet => 'Aún no tienes mensajes.';

  @override
  String get chatDeleteTitle => 'Eliminar chat';

  @override
  String get chatDeleteBody => '¿Quieres eliminarlo solo para ti o para todos?';

  @override
  String get chatDeleteOnlyMe => 'Solo para mí';

  @override
  String get chatDeleteForAll => 'Para todos';

  @override
  String get confirmTitle => '¿Estás seguro?';

  @override
  String get chatDeleteForAllConfirmBody =>
      'Esto eliminará el chat para todos (permanentemente).';

  @override
  String get jobMarketplace => 'Mercado de trabajo';

  @override
  String jobMarketplaceCount(int count) {
    return '$count publicaciones • Mercado de trabajo';
  }

  @override
  String get jobsFilterAll => 'Todos';

  @override
  String get jobsFilterHiring => '📢 Contratando';

  @override
  String get jobsFilterJobSeek => '🔍 Busco empleo';

  @override
  String get jobsCategoryAll => 'Todos';

  @override
  String get jobCategoryJobs => '💼 Empleos';

  @override
  String get jobCategoryCollaboration => '🤝 Colaboración';

  @override
  String get jobCategoryTasks => '✅ Tareas';

  @override
  String get jobCategoryMiniJobs => '⚡ Mini empleos';

  @override
  String get jobsEmpty => 'Sin publicaciones aún.';

  @override
  String get jobDeleteTitle => '¿Eliminar publicación?';

  @override
  String get jobDeleteBody => '¿Estás seguro de que quieres eliminarlo?';

  @override
  String jobsByAuthor(String name) {
    return 'Por: $name';
  }

  @override
  String get jobsMineBadge => 'Tuya';

  @override
  String get selectCountryOptional => 'Selecciona país (opcional)';

  @override
  String get workCityAreaOptional => 'Ciudad/área de trabajo (opcional)';

  @override
  String get notifyJobPosts => 'Notificaciones de ofertas';

  @override
  String get howItWorksBtn => 'Cómo funciona';

  @override
  String get termsOfService => 'Términos de uso';

  @override
  String get completeProfileTitle => 'Completa tu perfil';

  @override
  String get completeProfileSubtitle =>
      'Completa los campos obligatorios para aparecer en la comunidad.';

  @override
  String get other => 'Otro…';

  @override
  String get searchCountry => 'Buscar país…';

  @override
  String get pickCountry => 'Elige un país';

  @override
  String get searchJob => 'Buscar trabajo…';

  @override
  String get pickJob => 'Elige un trabajo';

  @override
  String get job => 'Trabajo';

  @override
  String get loginTitle => 'Iniciar sesión';

  @override
  String get password => 'Contraseña';

  @override
  String get loginButton => 'Iniciar sesión';

  @override
  String get googleSignIn => 'Continuar con Google';

  @override
  String get captchaWrong => 'Respuesta incorrecta';

  @override
  String get captchaRefresh => 'Nueva pregunta';

  @override
  String get noAccount => '¿No tienes cuenta?';

  @override
  String get registerBtn => 'Registrarse';

  @override
  String get registerTitle => 'Crear cuenta';

  @override
  String get infoDemo => 'Info / Demo';

  @override
  String get welcomeTitle => '¡Bienvenido!';

  @override
  String get demoChatTitle => 'Ejemplo de chat';

  @override
  String get continueBtn => 'Continuar';

  @override
  String get closeBtn => 'Cerrar';

  @override
  String get jobsBannerTitle => '¿Buscas trabajo?';

  @override
  String get jobsBannerSubtitle => 'Ver las ofertas ahora →';

  @override
  String get jobsBannerButton => 'Ofertas';

  @override
  String get lastSeenOffline => 'desconectado';

  @override
  String get lastSeenJustNow => 'última vez: justo ahora';

  @override
  String lastSeenMinutes(int minutes) => 'última vez: hace $minutes min';

  @override
  String lastSeenHours(int hours) => 'última vez: hace $hours horas';

  @override
  String lastSeenDays(int days) => 'última vez: hace $days días';

  @override
  String get chatTyping => 'escribiendo…';

  @override
  String get chatToday => 'Hoy';

  @override
  String get chatYesterday => 'Ayer';
  @override
  String get filterResidence => 'País de residencia';

  @override
  String get workModeLabel => 'Modalidad de trabajo';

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
  String get jobTimerRefresh => 'Se renueva en';


  @override
  String get msgActionsTitle => 'Mensaje';

  @override
  String get msgActionsSubtitle => '¿Qué quieres hacer?';

  @override
  String get msgDeleteForMe => 'Eliminar para mí';

  @override
  String get msgDeleteForAll => 'Eliminar para todos';

  @override
  String get msgDeleteForAllTitle => '¿Eliminar para todos?';

  @override
  String get msgDeleteForAllBody => 'Esto eliminará el mensaje para todos de forma permanente.';

  @override
  String get msgReportMessage => 'Reportar mensaje';

  @override
  String get reportUserAction => 'Reportar usuario';

  @override
  String get reportTitle => 'Reportar';

  @override
  String get reportReasonLabel => 'Motivo';

  @override
  String get reportDetailsLabel => 'Detalles (opcional)';

  @override
  String get reportSend => 'Enviar';

  @override
  String get reportSent => 'Reporte enviado.';

  @override
  String get errAlreadyReported => 'Ya has enviado un reporte.';

  @override
  String get errReportLimit => 'Has alcanzado el límite de reportes por hoy (3).';

  @override
  String get errPermissionDenied => 'Esta acción no está permitida.';

  @override
  String get errGeneric => 'Algo salió mal. Por favor, inténtalo de nuevo.';

  @override
  String get chatMessageHint => 'Escribe un mensaje...';

  @override
  String get reportReasonSpam => 'Spam/Estafa';

  @override
  String get reportReasonHarassment => 'Acoso';

  @override
  String get reportReasonHate => 'Discurso de odio/Racismo';

  @override
  String get reportReasonSexual => 'Contenido sexual';

  @override
  String get reportReasonThreat => 'Amenazas/Violencia';

  @override
  String get reportReasonFake => 'Perfil falso';

  @override
  String get reportReasonOther => 'Otro';


  @override
  String get memberSince => 'Miembro desde';

  @override
  String get fullName => 'Nombre de usuario';

  @override
  String get businessOwnerBannerTitle => '👑 Propietario de Negocio';

  @override
  String get businessOwnerBannerSubtitle => 'Tu perfil está marcado como propietario de negocio.';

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
