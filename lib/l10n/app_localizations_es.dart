// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get brandingTagline => 'Chat de voz y vídeo para tu comunidad';

  @override
  String get brandingSignIn => 'Iniciar sesión';

  @override
  String brandingSignInWith(String provider) {
    return 'Iniciar sesión con $provider';
  }

  @override
  String brandingHostedBy(String community) {
    return 'Alojado por $community.';
  }

  @override
  String get signInServers => 'Servidores';

  @override
  String get signInUnreachable => 'No se puede conectar con el servidor.';

  @override
  String get tryAgain => 'Reintentar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get signInInBrowser => 'Continúa en tu navegador…';

  @override
  String get signInAccountHelp =>
      'Tu nombre, tu avatar y las llamadas te acompañan a todas partes.';

  @override
  String get signInOr => 'o';

  @override
  String get signInGuest => 'Entrar como invitado';

  @override
  String get signInGuestName => 'Tu nombre';

  @override
  String get signInGuestHelp =>
      'Los invitados pueden hablar y escuchar. Solo comparten vídeo si su invitación lo permite, y no pueden recibir llamadas a un canal.';

  @override
  String get signInJoining => 'Entrando…';

  @override
  String get signInAsGuest => 'Continuar como invitado';

  @override
  String get signInNobody =>
      'Este servidor no deja entrar a nadie ahora mismo.';

  @override
  String get signInGuestsClosed =>
      'El acceso de invitados está cerrado por ahora.';

  @override
  String get signInEncrypted =>
      'Las llamadas están cifradas de extremo a extremo.';

  @override
  String get signInNameLength => 'Un nombre tiene de 1 a 32 caracteres.';

  @override
  String get callMute => 'Silenciar';

  @override
  String get callUnmute => 'Activar micrófono';

  @override
  String talkHold(String key) {
    return 'Mantén $key para hablar, haz clic para silenciar';
  }

  @override
  String get talkHoldHere => 'Mantén pulsado para hablar, toca para silenciar';

  @override
  String get talkTalking => 'Te están oyendo';

  @override
  String get callCameraOn => 'Activar cámara';

  @override
  String get callCameraOff => 'Desactivar cámara';

  @override
  String get callShareScreen => 'Compartir pantalla';

  @override
  String get callStopSharing => 'Dejar de compartir';

  @override
  String get callLeave => 'Salir';

  @override
  String get callServiceChannel => 'Llamadas';

  @override
  String get callServiceInCall => 'En una llamada de voz';

  @override
  String get callServiceSharing => 'Compartiendo tu pantalla';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsNicknames => 'Apodos en lugar de nombres';

  @override
  String get settingsNicknamesDetail => 'Solo tú ves así a los demás';

  @override
  String get settingsSystemDefault => 'Predeterminado del sistema';

  @override
  String get settingsDone => 'Listo';

  @override
  String chatTitle(String channel) {
    return 'Chat de $channel';
  }

  @override
  String get chatVanishes => 'Los mensajes desaparecen 4 h después del último';

  @override
  String chatClearsInHours(int hours, int minutes) {
    return 'Se borra en $hours h $minutes min si nadie escribe';
  }

  @override
  String chatClearsInMinutes(int minutes) {
    return 'Se borra en $minutes min si nadie escribe';
  }

  @override
  String get chatClose => 'Cerrar chat';

  @override
  String get chatEmpty => 'Aún no hay mensajes. ¡Saluda!';

  @override
  String get chatLoading => 'Cargando…';

  @override
  String get chatGettingKey => 'Obteniendo la clave del chat…';

  @override
  String get chatSendingPicture => 'Enviando la imagen…';

  @override
  String get chatPreparingPicture => 'Preparando la imagen…';

  @override
  String get chatAddPicture => 'Añadir imagen';

  @override
  String chatMessageTo(String channel) {
    return 'Escribe en $channel';
  }

  @override
  String get chatSend => 'Enviar';

  @override
  String get chatLocked =>
      'Cifrado con una clave que este dispositivo no tiene: se envió antes de que se uniera al chat.';

  @override
  String get chatGuest => 'invitado';

  @override
  String get chatDeleteMessage => 'Eliminar mensaje';

  @override
  String chatMessageOptions(String name) {
    return 'Opciones del mensaje de $name';
  }

  @override
  String get chatReply => 'Responder';

  @override
  String get chatCopyText => 'Copiar texto';

  @override
  String get chatOpenLink => 'Abrir enlace';

  @override
  String get chatCopyLink => 'Copiar enlace';

  @override
  String get chatCopied => 'Copiado.';

  @override
  String get chatPictureQuoted => 'una imagen';

  @override
  String get chatSavePicture => 'Guardar imagen';

  @override
  String get chatPictureSaved => 'Imagen guardada.';

  @override
  String get chatPictureNotSaved => 'No se pudo guardar la imagen.';

  @override
  String get chatPictures => 'Imágenes';

  @override
  String get chatInvalidMessage =>
      'Un mensaje tiene de 1 a 2000 caracteres, sin caracteres de control.';

  @override
  String chatPictureNotSent(String reason) {
    return 'La imagen no se envió: $reason';
  }

  @override
  String get pictureFailed => 'La imagen no se cargó';

  @override
  String get pictureTooLarge => 'Esta imagen es demasiado grande.';

  @override
  String get pictureUnreadable => 'No se puede leer esta imagen.';

  @override
  String trustNewDevice(String name) {
    return '$name se unió desde un dispositivo nuevo.';
  }

  @override
  String trustMineAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dispositivos nuevos iniciaron sesión en tu cuenta.',
      many: '$count dispositivos nuevos iniciaron sesión en tu cuenta.',
      one: 'Un dispositivo nuevo inició sesión en tu cuenta.',
    );
    return '$_temp0';
  }

  @override
  String get trustMineChanged =>
      'Cuidado: un dispositivo de tu cuenta llegó con otra clave.';

  @override
  String get personKeyChanged =>
      'Cuidado: la clave del dispositivo de esta persona ha cambiado.';

  @override
  String get notificationOpen => 'Abrir';

  @override
  String get notificationChannel => 'Mensajes y llamadas';

  @override
  String notificationSummonTitle(String caller) {
    return '$caller te está llamando';
  }

  @override
  String notificationSummonBody(String channel) {
    return 'Únete a $channel';
  }

  @override
  String get signInErrorRefused => 'Se canceló el inicio de sesión.';

  @override
  String get signInErrorExpired =>
      'El inicio de sesión tardó demasiado. Inténtalo de nuevo.';

  @override
  String get signInErrorBanned => 'Esta cuenta está baneada en este servidor.';

  @override
  String get signInErrorUnavailable =>
      'El inicio de sesión con cuenta no está disponible ahora.';

  @override
  String get signInErrorFailed =>
      'No se pudo iniciar sesión. Inténtalo de nuevo.';

  @override
  String get signInErrorProviderGone =>
      'Este método de inicio de sesión se desactivó en este servidor. Elige otro.';

  @override
  String get signInErrorLinkedElsewhere =>
      'Este inicio de sesión ya pertenece a otra cuenta. Inicia sesión con esa cuenta.';

  @override
  String get signInErrorLinkNeedsAccount =>
      'Inicia sesión primero y luego añade otro método en el cliente web.';

  @override
  String get signInErrorDisabled =>
      'Tu cuenta está desactivada en su proveedor de inicio de sesión. Pide a quien lo administra que la vuelva a activar.';

  @override
  String get signInNoBrowser =>
      'No se puede abrir el navegador para iniciar sesión.';

  @override
  String get signInBrowserDone =>
      'Has iniciado sesión. Puedes cerrar esta pestaña y volver a Wisetalk.';

  @override
  String get signInBrowserFailed =>
      'No se pudo iniciar sesión. Vuelve a Wisetalk para intentarlo de nuevo.';

  @override
  String get updatesNotSelfUpdating =>
      'Esta versión de Wisetalk no se actualiza sola.';

  @override
  String get updatesCannotCheck =>
      'No se pueden buscar actualizaciones. Inténtalo más tarde.';

  @override
  String updatesReady(String version) {
    return 'Wisetalk $version está listo: reinicia para actualizar.';
  }

  @override
  String updatesAvailable(String version) {
    return 'Ya salió Wisetalk $version: actualiza a $version.';
  }

  @override
  String updatesLatest(String version) {
    return 'Wisetalk $version es la versión más reciente.';
  }

  @override
  String get voiceMutedByModerator =>
      'Un moderador te silenció y solo él puede quitarlo.';

  @override
  String get voiceCameraUnavailable => 'Cámara no disponible.';

  @override
  String get voiceCannotSwitchCamera => 'No se pudo cambiar a esa cámara.';

  @override
  String get voiceScreenUnavailable => 'Compartir pantalla no está disponible.';

  @override
  String get voiceServerMuted => 'Un moderador te silenció.';

  @override
  String voiceServerMutedBy(String by) {
    return '$by te silenció.';
  }

  @override
  String get voiceServerUnmuted =>
      'Un moderador quitó tu silencio. Activa el micrófono cuando quieras.';

  @override
  String voiceServerUnmutedBy(String by) {
    return '$by te quitó el silencio. Activa el micrófono cuando quieras.';
  }

  @override
  String voiceKicked(String reason) {
    return 'Saliste del canal: $reason.';
  }

  @override
  String get voiceCannotConnect => 'No se pudo conectar al canal de voz.';

  @override
  String get voiceMicrophoneUnavailable =>
      'Micrófono no disponible: puedes escuchar, pero no hablar.';

  @override
  String get voiceCleaningFailed =>
      'La limpieza de voz no funciona en este ordenador. En su lugar se usa una supresión de ruido más sencilla.';

  @override
  String get voiceListenOnly => 'En este canal solo puedes escuchar.';

  @override
  String get videoYou => 'Tú';

  @override
  String connectionMilliseconds(int value) {
    return '$value ms';
  }

  @override
  String get connectionSignedOut => 'Se cerró tu sesión.';

  @override
  String get apiUnreachable => 'No se puede conectar con el servidor.';

  @override
  String get apiUnreachableCheck =>
      'No se puede conectar con el servidor. Revisa la dirección y tu conexión.';

  @override
  String get apiNotWisetalk => 'Eso no parece un servidor de Wisetalk.';

  @override
  String apiRefused(int status) {
    return 'El servidor lo rechazó ($status).';
  }

  @override
  String get desktopComment => 'Chat de voz y vídeo para una comunidad';

  @override
  String personYou(String name) {
    return '$name (tú)';
  }

  @override
  String get personAudioVideoSettings => 'Ajustes de audio y vídeo…';

  @override
  String personVolume(int percent) {
    return 'Volumen $percent %';
  }

  @override
  String get personMuteForMe => 'Silenciar para mí';

  @override
  String get personGuest => 'Invitado';

  @override
  String get personUnmuteForMe => 'Activar sonido para mí';

  @override
  String get moderationServerMute => 'Silenciar en el servidor';

  @override
  String get moderationLiftServerMute => 'Quitar silencio del servidor';

  @override
  String get moderationMove => 'Mover a…';

  @override
  String moderationMoveTitle(String name) {
    return 'Mover a $name a';
  }

  @override
  String moderationMovedYou(String by, String channel) {
    return '$by te ha movido a $channel.';
  }

  @override
  String get moderationKick => 'Expulsar del canal';

  @override
  String moderationKickGuestTitle(String name) {
    return '¿Expulsar a $name?';
  }

  @override
  String get moderationKickGuestMessage =>
      'Los invitados no tienen cuenta, así que durante un día nadie podrá entrar como invitado desde su dirección. Si otros comparten esa dirección, por ejemplo en una oficina, tampoco podrán. Solo un administrador puede quitar el bloqueo antes.';

  @override
  String get personMakeServerAdmin => 'Hacer administrador del servidor';

  @override
  String get personRemoveServerAdmin => 'Quitar administrador del servidor';

  @override
  String personNowAdmin(String name) {
    return '$name ahora es administrador del servidor.';
  }

  @override
  String personNowMember(String name) {
    return '$name ahora es miembro.';
  }

  @override
  String get moderationBan => 'Banear del servidor…';

  @override
  String moderationBanTitle(String name) {
    return '¿Banear a $name?';
  }

  @override
  String moderationBanConfirm(String name) {
    return '¿Banear a $name de este servidor? Sus sesiones terminan de inmediato.';
  }

  @override
  String get moderationBanAction => 'Banear';

  @override
  String moderationBanned(String name) {
    return '$name ha sido baneado.';
  }

  @override
  String get moderationBanGuest => 'Banear al invitado por un día…';

  @override
  String moderationBanGuestConfirm(String name) {
    return '¿Expulsar a $name y bloquear a los invitados desde su dirección durante un día?';
  }

  @override
  String moderationGuestBanned(String name) {
    return '$name está fuera; su dirección queda bloqueada por un día.';
  }

  @override
  String channelMakeOwner(String channel) {
    return 'Hacer propietario de $channel';
  }

  @override
  String channelRemoveOwner(String channel) {
    return 'Quitar como propietario de $channel';
  }

  @override
  String channelNewOwner(String name, String channel) {
    return '$name ahora es propietario de $channel.';
  }

  @override
  String channelNoOwner(String channel) {
    return '$channel ya no tiene propietario.';
  }

  @override
  String spaceMakeOwner(String space) {
    return 'Hacer propietario de $space';
  }

  @override
  String spaceRemoveOwner(String space) {
    return 'Quitar como propietario de $space';
  }

  @override
  String spaceNewOwner(String name, String space) {
    return '$name ahora es propietario de $space.';
  }

  @override
  String spaceNoOwner(String space) {
    return '$space ya no tiene propietario.';
  }

  @override
  String channelAudioStereo(int kbps) {
    return 'Audio de hasta $kbps kbps, estéreo';
  }

  @override
  String channelAudioMono(int kbps) {
    return 'Audio de hasta $kbps kbps, mono';
  }

  @override
  String get channelJoin => 'Unirse';

  @override
  String get channelOpenChat => 'Abrir chat';

  @override
  String get channelOpenSettings => 'Ajustes del canal…';

  @override
  String get channelCopyLink => 'Copiar enlace del canal';

  @override
  String channelLinkCopied(String channel) {
    return 'Enlace a $channel copiado.';
  }

  @override
  String get channelNotOpen => 'Ese canal no está abierto para ti.';

  @override
  String get linkLeaveTitle => '¿Salir de esta llamada?';

  @override
  String linkLeaveMessage(String channel) {
    return 'Un enlace lleva a otro sitio. Si lo sigues, saldrás de la llamada en $channel.';
  }

  @override
  String get inviteCopyLink => 'Copiar enlace de invitación';

  @override
  String inviteCopied(String channel) {
    return 'Enlace de invitación a $channel copiado.';
  }

  @override
  String inviteCopiedWithKey(String channel) {
    return 'Invitación a $channel copiada. Cuando alguien la use, dejará entrar a cualquiera durante 10 minutos; sin usar, dura un día.';
  }

  @override
  String inviteCopiedRestricted(String channel) {
    return 'Enlace de invitación a $channel copiado. Solo funciona para quienes el canal ya deja entrar.';
  }

  @override
  String get inviteCannotCreate => 'No se pudo crear la invitación.';

  @override
  String get inviteWithOptions => 'Invitación con opciones…';

  @override
  String inviteOptionsTitle(String channel) {
    return 'Invitación a $channel';
  }

  @override
  String get inviteWorks => 'Válida';

  @override
  String get inviteDay => 'Hasta que se use';

  @override
  String get inviteDayHint =>
      'El enlace funciona durante un día. Cuando alguien lo use, dejará entrar a cualquiera durante 10 minutos y después dejará de funcionar.';

  @override
  String inviteDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '$count día',
    );
    return '$_temp0';
  }

  @override
  String get inviteOpenHint =>
      'Hasta entonces entra cualquiera que tenga el enlace, lo usen cuantos lo usen. El cliente web muestra las invitaciones de un canal y permite revocarlas.';

  @override
  String get inviteCustom => 'Hasta el momento que elijas';

  @override
  String get inviteUntil => 'Hasta';

  @override
  String get inviteVideo => 'Cámara y pantalla para invitados';

  @override
  String get inviteOlderServer =>
      'Este servidor solo crea enlaces de un día: cuando alguien usa uno, deja entrar a cualquiera durante 10 minutos.';

  @override
  String inviteCopiedUntil(String channel, String when) {
    return 'Invitación a $channel copiada. Deja entrar a cualquiera hasta esta fecha: $when.';
  }

  @override
  String inviteJoined(String channel) {
    return 'Te uniste a $channel con el micrófono apagado.';
  }

  @override
  String get spaceNewChannel => 'Nuevo canal en el espacio…';

  @override
  String get spaceOpenSettings => 'Ajustes del espacio…';

  @override
  String get spaceDelete => 'Eliminar espacio…';

  @override
  String spaceDeleteConfirm(String space) {
    return '¿Eliminar el espacio $space? Sus canales pasan al nivel superior.';
  }

  @override
  String get workspaceMoveUp => 'Subir';

  @override
  String get workspaceMoveDown => 'Bajar';

  @override
  String get workspaceCannotReorder => 'No se pudo reordenar.';

  @override
  String channelSettingsKbps(int kbps) {
    return '$kbps kbps';
  }

  @override
  String channelSettingsKbpsSpeech(int kbps) {
    return '$kbps kbps (voz)';
  }

  @override
  String channelSettingsKbpsMusic(int kbps) {
    return '$kbps kbps (música)';
  }

  @override
  String get createNewChannel => 'Nuevo canal';

  @override
  String get createNewSpace => 'Nuevo espacio';

  @override
  String get createSubmit => 'Crear';

  @override
  String get createChannel => 'Canal';

  @override
  String get createSpace => 'Espacio';

  @override
  String get createChannelHint =>
      'Una sala de voz a la que se une la gente, con su propio chat.';

  @override
  String get createSpaceHint =>
      'Una carpeta que agrupa canales en la barra lateral.';

  @override
  String get createChannelPlaceholder => 'Equipo Azul';

  @override
  String get channelSettingsTitle => 'Ajustes del canal';

  @override
  String get channelSettingsOwnerHint =>
      'El propietario gestiona este canal. Solo los administradores eligen quién es el propietario.';

  @override
  String channelSettingsDeleteConfirm(String name) {
    return '¿Eliminar $name? Se desconectará a todos los que estén dentro.';
  }

  @override
  String get channelSettingsPeopleAndSound => 'Personas y sonido';

  @override
  String get channelSettingsMaxPeople => 'Máximo de personas';

  @override
  String get channelSettingsNoLimit => 'Sin límite';

  @override
  String get channelSettingsAudioQuality => 'Calidad de audio';

  @override
  String get channelSettingsStereo => 'Estéreo';

  @override
  String get channelSettingsDelete => 'Eliminar canal…';

  @override
  String get manageSpace => 'Espacio';

  @override
  String get manageOwner => 'Propietario';

  @override
  String get manageAccess => 'Acceso';

  @override
  String get spaceSettingsTitle => 'Ajustes del espacio';

  @override
  String get spaceSettingsOwnerHint =>
      'El propietario gestiona el espacio y todos sus canales. Solo los administradores eligen quién es el propietario.';

  @override
  String get accessAccountsOnly => 'Solo con cuenta';

  @override
  String get accessAccountsOnlyDetail =>
      'Cualquiera que tenga cuenta, también los invitados que la tengan. Para que no entren, usa «Solo lista de acceso».';

  @override
  String get accessWhitelistOnly => 'Solo lista de acceso';

  @override
  String get accessHidden => 'Oculto';

  @override
  String get accessHiddenDetail => 'Invisible para quien no puede entrar';

  @override
  String get accessFromSpace => 'Definido por el espacio';

  @override
  String summonsTitle(String channel) {
    return 'Llamar a $channel';
  }

  @override
  String get summonsSummon => 'Llamar';

  @override
  String get summonsNickname => 'Apodo';

  @override
  String get summonsNoMatch => 'Nadie que coincida puede entrar aquí.';

  @override
  String get summonsHint =>
      'Recibirá una notificación de que lo estás esperando. Una vez cada 5 minutos por persona.';

  @override
  String get summonsSearchFailed => 'No se pudo buscar.';

  @override
  String get manageDeviceKey => 'Clave del dispositivo';

  @override
  String manageDeleteTitle(String name) {
    return '¿Eliminar $name?';
  }

  @override
  String get manageDelete => 'Eliminar';

  @override
  String get manageSave => 'Guardar';

  @override
  String get manageName => 'Nombre';

  @override
  String get manageNone => 'Ninguno';

  @override
  String get manageNobody => 'Nadie';

  @override
  String get manageSomeoneElse => 'Otra persona';

  @override
  String get manageWhitelistInWeb =>
      'Por ahora, edita la lista de acceso en el cliente web.';

  @override
  String get channelSettingsLimitHint =>
      'Cuando el canal está lleno, solo pueden entrar quienes lo gestionan. De 1 a 99 personas, o sin límite.';

  @override
  String get spaceSettingsAccessHint =>
      'Estos límites se aplican a todos los canales del espacio; un canal solo puede añadir los suyos. Por ahora, edita la lista de acceso en el cliente web.';

  @override
  String get accessWhitelistOnlyListDetail =>
      'Solo las personas y roles de su lista';

  @override
  String get summonsWho => '¿A quién?';

  @override
  String get settingsPictures => 'Imágenes';

  @override
  String get profileAddPicture => 'Añadir foto…';

  @override
  String get profileChangePicture => 'Cambiar foto…';

  @override
  String get profileRemovePicture => 'Quitar foto';

  @override
  String get profileUploadFailed => 'No se pudo subir la foto.';

  @override
  String get profileRemoveFailed => 'No se pudo quitar la foto.';

  @override
  String get saveFailed => 'No se pudo guardar.';

  @override
  String get settingsAudioVideo => 'Audio y vídeo';

  @override
  String get settingsMicrophone => 'Micrófono';

  @override
  String get settingsCamera => 'Cámara';

  @override
  String get settingsOutput => 'Salida';

  @override
  String get settingsSpeakerphone => 'Altavoz';

  @override
  String get settingsSpeakerphoneDetail =>
      'Desactivado, las llamadas suenan por el auricular del teléfono. Unos cascos conectados siempre tienen prioridad.';

  @override
  String get microphoneMode => 'Modo del micrófono';

  @override
  String get microphoneOpen => 'Abierto';

  @override
  String get microphonePush => 'Pulsar para hablar';

  @override
  String get microphonePushHint =>
      'Mantén pulsada la tecla para hablar mientras hablas. Se elige en Atajos.';

  @override
  String get microphonePushHintTouch =>
      'Mantén pulsado el botón del micrófono mientras hablas. Un toque lo silencia.';

  @override
  String get settingsVoiceProcessing => 'Procesamiento de voz';

  @override
  String get settingsVoiceProcessingOff => 'Desactivado';

  @override
  String get settingsVoiceProcessingStandard => 'Estándar';

  @override
  String get settingsVoiceProcessingIsolation => 'Aislamiento de voz';

  @override
  String get settingsVoiceProcessingOffHint =>
      'El mejor sonido, pero usa auriculares: sin cancelación de eco, los demás se oyen a sí mismos por tus altavoces.';

  @override
  String get settingsVoiceProcessingStandardHint =>
      'Elimina el ruido de fondo y el eco.';

  @override
  String get settingsVoiceProcessingIsolationHint =>
      'Elimina el ruido y el eco, y contiene las voces cercanas mientras callas. Mientras hablas, todavía pueden oírse.';

  @override
  String get settingsCues => 'Sonidos del búho';

  @override
  String get settingsCuesDetail =>
      'Un búho ulula cuando alguien entra o sale y cuando pasa algo en un juego. Los atajos hacen clic';

  @override
  String get settingsHowly => 'Voz de Howly';

  @override
  String get settingsHowlyDetail =>
      'El búho que dirige los juegos. Sin la voz, solo lees lo que dice';

  @override
  String get settingsHowlyVolume => 'Volumen';

  @override
  String get settingsHowlyLanguage => 'Idioma';

  @override
  String get settingsHowlyFollows => 'Como la interfaz';

  @override
  String get aboutHowly =>
      'La voz de Howly es sintética, hecha con Qwen3-TTS (Apache-2.0). No es la voz de ninguna persona real.';

  @override
  String get gamesHowlyName => 'Howly';

  @override
  String get gamesHowlyOpen => 'Howly, la anfitriona';

  @override
  String get gamesHowlyRepeat => 'Repetir';

  @override
  String get gamesHowlyVoice => 'Voz';

  @override
  String get settingsPingAndLoss => 'Mostrar ping y pérdida';

  @override
  String get settingsPingAndLossDetail =>
      'Junto al icono de conexión durante una llamada';

  @override
  String get deviceTestMicrophone => 'Probar el micrófono';

  @override
  String get deviceTestMicrophoneDetail => 'Di algo y la barra se moverá';

  @override
  String get deviceTestLevel => 'Nivel del micrófono';

  @override
  String get deviceTestRecord => 'Grabar 5 segundos y escuchar';

  @override
  String get deviceTestRecording => 'Grabando, di algo…';

  @override
  String get deviceTestPlaying => 'Reproduciendo…';

  @override
  String get deviceTestSound => 'Reproducir sonido de prueba';

  @override
  String get deviceTestCamera => 'Probar la cámara';

  @override
  String get deviceTestPreview => 'Tu cámara';

  @override
  String get deviceTestHint =>
      'Nada de lo que digas o muestres aquí sale de este dispositivo, y la prueba termina al cerrar los ajustes.';

  @override
  String get deviceTestInCall =>
      'Sal de la llamada para probar el micrófono, los altavoces y la cámara.';

  @override
  String get deviceTestMicrophoneFailed =>
      'No se puede usar el micrófono. Comprueba que está conectado y que el sistema permite a Wisetalk usarlo.';

  @override
  String get deviceTestListenFailed =>
      'La grabación no funcionó. Inténtalo de nuevo o elige otra salida.';

  @override
  String get deviceTestSoundFailed =>
      'El sonido no se reprodujo. Elige otra salida.';

  @override
  String get deviceTestCameraFailed =>
      'No se puede usar la cámara. Comprueba que está conectada, que ninguna otra aplicación la usa y que el sistema permite a Wisetalk usarla.';

  @override
  String get settingsSignInMethods => 'Métodos de inicio de sesión';

  @override
  String get settingsSignInMethodsHint =>
      'Añádelos o quítalos en el cliente web.';

  @override
  String get summonsHeader => 'Llamadas a un canal';

  @override
  String get summonsAllow => 'Otros pueden llamarme';

  @override
  String get settingsNotificationsHere => 'Notificaciones en este dispositivo';

  @override
  String get settingsNotificationsHint =>
      'Aparecen mientras Wisetalk está en segundo plano.';

  @override
  String get settingsNotifyMessages => 'Mensajes nuevos';

  @override
  String get settingsNotifyMessagesDetail =>
      'En el chat de tu llamada y en los chats que abriste';

  @override
  String get settingsNotifySummons => 'Llamadas a un canal';

  @override
  String get settingsNotifySummonsDetail =>
      'Cuando alguien te llama a un canal';

  @override
  String get settingsStayConnected => 'Seguir conectado';

  @override
  String get settingsStayConnectedDetail =>
      'Las llamadas llegan aunque Wisetalk esté cerrado';

  @override
  String get settingsStayConnectedHint =>
      'Wisetalk mantiene una conexión discreta y una notificación propia. Algunos teléfonos lo duermen igualmente: en Samsung, quítalo de “Aplicaciones en suspensión”; en Xiaomi, activa el inicio automático.';

  @override
  String get settingsStayConnectedSteps => 'Pasos para este teléfono';

  @override
  String get settingsKeepRunning => 'Seguir en marcha al cerrar';

  @override
  String get settingsKeepRunningHint =>
      'Al cerrar la ventana, solo se oculta: las llamadas y las notificaciones siguen. Vuelve a abrir Wisetalk desde la bandeja o la lista de apps.';

  @override
  String get trayOpen => 'Abrir Wisetalk';

  @override
  String get trayQuit => 'Salir de Wisetalk';

  @override
  String get stayConnectedTitle => 'Wisetalk está conectado';

  @override
  String stayConnectedBody(String server) {
    return 'Esperando llamadas de $server';
  }

  @override
  String get stayConnectedChannel => 'Conexión activa';

  @override
  String get batteryTitle => '¿Dejar Wisetalk conectado?';

  @override
  String get batteryBody =>
      'Android duerme las aplicaciones para ahorrar batería, y una llamada esperaría hasta que abras Wisetalk. Exclúyelo de la optimización de batería: solo mantiene una conexión discreta, unos pocos kilobytes por hora.';

  @override
  String get batteryLater => 'Ahora no';

  @override
  String get batteryContinue => 'Continuar';

  @override
  String get settingsPrivacy => 'Privacidad';

  @override
  String get settingsCrashReports => 'Enviar informes de errores';

  @override
  String get settingsCrashReportsHint =>
      'Cuando algo falla en Wisetalk, avisa a sus desarrolladores de qué falló y dónde en el código. Nunca tus mensajes, nombres, claves ni servidores.';

  @override
  String get settingsAbout => 'Acerca de';

  @override
  String get settingsShortcuts => 'Atajos';

  @override
  String get settingsShortcutsRecording =>
      'Pulsa las nuevas teclas. Backspace quita el atajo, Esc lo mantiene.';

  @override
  String get settingsShortcutsGlobal =>
      'En una llamada funcionan sea cual sea la app en primer plano; si no, en la ventana de Wisetalk. Haz clic en uno para cambiarlo.';

  @override
  String get settingsShortcutsWayland =>
      'En Wayland solo funcionan mientras la ventana de Wisetalk está en primer plano. Haz clic en uno para cambiarlo.';

  @override
  String get settingsShortcutPressKeys => 'Pulsa teclas…';

  @override
  String get settingsShortcutNone => 'Ninguno';

  @override
  String settingsShortcutTaken(String keys, String action) {
    return '$keys ya es “$action”.';
  }

  @override
  String get settingsSystemShortcuts => 'Atajos en cualquier app';

  @override
  String get settingsSystemShortcutsHint =>
      'En una llamada funcionan sea cual sea la app en primer plano. El sistema asigna las teclas y las guarda en sus ajustes.';

  @override
  String get settingsSystemShortcutsTalk =>
      'En GNOME, cualquier otra tecla que pulses mientras mantienes la tecla para hablar cierra el micrófono.';

  @override
  String get settingsSystemShortcutsSetUp => 'Configurar…';

  @override
  String get settingsSystemShortcutsChange =>
      'Cambiar en los ajustes del sistema…';

  @override
  String get shortcutTalk => 'Tecla para hablar';

  @override
  String get shortcutToggleMute => 'Activar o silenciar micrófono';

  @override
  String get shortcutToggleAway => 'Ausente o de vuelta';

  @override
  String get shortcutMute => 'Silenciar micrófono';

  @override
  String get shortcutUnmute => 'Activar micrófono';

  @override
  String get shortcutUnusableKey => 'Esa tecla no se puede usar para un atajo.';

  @override
  String shortcutTyping(String first, String second) {
    return 'Añade $first o $second, o usa F1 a F24.';
  }

  @override
  String shortcutReserved(String keys) {
    return '$keys pertenece al sistema o a todas las apps.';
  }

  @override
  String get sheetDiscardTitle => '¿Descartar cambios?';

  @override
  String get sheetDiscardMessage =>
      'Lo que cambiaste aquí aún no está guardado.';

  @override
  String get sheetDiscard => 'Descartar';

  @override
  String get sheetKeepEditing => 'Seguir editando';

  @override
  String serversRemoveTitle(String server) {
    return '¿Quitar $server?';
  }

  @override
  String get serversRemoveMessage =>
      'Este dispositivo cierra sesión en él y lo olvida. Puedes volver a añadirlo con su dirección.';

  @override
  String get serversRemove => 'Quitar';

  @override
  String get serversAddressHelp =>
      'Pide la dirección a quien gestiona tu comunidad.';

  @override
  String get serversConnecting => 'Conectando…';

  @override
  String get serversConnect => 'Conectar';

  @override
  String get serversWhich => '¿En qué servidor está tu comunidad?';

  @override
  String get serversYours => 'Tus servidores';

  @override
  String get serversAddMenu => 'Añadir servidor…';

  @override
  String get serversAddTitle => 'Añadir servidor';

  @override
  String get serversBadAddress =>
      'Escribe la dirección de un servidor, como talk.example.com.';

  @override
  String get serversTooNew =>
      'Este servidor es más nuevo que esta app. Actualiza Wisetalk para unirte.';

  @override
  String get serversTooOld =>
      'Este servidor usa una versión antigua de Wisetalk. Pide a sus administradores que lo actualicen.';

  @override
  String serversTooOldVersion(String version) {
    return 'Este servidor usa una versión antigua de Wisetalk ($version). Pide a sus administradores que lo actualicen.';
  }

  @override
  String get serversAddress => 'Dirección';

  @override
  String get serversMore => 'Más';

  @override
  String get serversRemoveServer => 'Quitar servidor';

  @override
  String get channelSomeChannel => 'un canal';

  @override
  String workspaceMessageTitle(String name, String channel) {
    return '$name en $channel';
  }

  @override
  String get workspaceMessageEncrypted => 'Escribió un mensaje cifrado.';

  @override
  String get workspaceMessagePicture => 'Envió una imagen.';

  @override
  String summonPushed(String name) {
    return '$name recibió una notificación.';
  }

  @override
  String get summonPushedSomeone => 'Notificación enviada.';

  @override
  String summonNotPushed(String name) {
    return 'Llamaste a $name. Tiene las notificaciones desactivadas, así que solo lo verá si tiene Wisetalk abierto.';
  }

  @override
  String get summonNotPushedSomeone =>
      'Llamada enviada. Tiene las notificaciones desactivadas, así que solo lo verá si tiene Wisetalk abierto.';

  @override
  String summonReceived(String from, String channel) {
    return '$from te llama a $channel.';
  }

  @override
  String get workspaceRoleChangedOwner =>
      'Tu rol en el servidor ahora es propietario.';

  @override
  String get workspaceRoleChangedAdmin =>
      'Tu rol en el servidor ahora es administrador.';

  @override
  String get workspaceRoleChangedModerator =>
      'Tu rol en el servidor ahora es moderador.';

  @override
  String get workspaceRoleChangedMember =>
      'Tu rol en el servidor ahora es miembro.';

  @override
  String get workspaceRoleChangedGuest =>
      'Tu rol en el servidor ahora es invitado.';

  @override
  String get takeOverTitle => '¿Unirte desde este dispositivo?';

  @override
  String takeOverSameChannel(String channel) {
    return 'Ya estás en $channel en otro dispositivo o pestaña. Si te unes a $channel aquí, saldrás de la llamada allí.';
  }

  @override
  String takeOverOtherChannel(String there, String here) {
    return 'Estás en $there en otro dispositivo o pestaña. Si te unes a $here aquí, saldrás de la llamada allí.';
  }

  @override
  String get takeOverElsewhere =>
      'Estás en una llamada en otro dispositivo o pestaña. Si te unes aquí, saldrás de la llamada allí.';

  @override
  String get takeOverJoinHere => 'Unirme aquí';

  @override
  String get workspaceShowChannels => 'Mostrar canales';

  @override
  String get workspaceHideChannels => 'Ocultar canales';

  @override
  String workspaceInVoice(int count) {
    return '$count en voz';
  }

  @override
  String get workspaceCreateTitle => 'Nuevo canal o espacio';

  @override
  String get workspaceStatusConnecting => 'Conectando…';

  @override
  String get workspaceStatusOffline => 'Sin conexión…';

  @override
  String get workspaceEmptyAdmin =>
      'Aún no hay canales. Crea uno con el botón +.';

  @override
  String get workspaceEmpty =>
      'Aún no hay canales. Un administrador puede añadirlos.';

  @override
  String get workspaceMore => 'Más';

  @override
  String get workspaceCheckForUpdates => 'Buscar actualizaciones';

  @override
  String get workspaceChangeServer => 'Cambiar de servidor';

  @override
  String get workspaceSignOut => 'Cerrar sesión';

  @override
  String get personMutedForYou => 'Silenciado para ti';

  @override
  String get awayTitle => 'Ausente';

  @override
  String get awayDescription => 'Ausente: micrófono y sonido apagados';

  @override
  String get handRaise => 'Levantar la mano';

  @override
  String get handLower => 'Bajar la mano';

  @override
  String get handRaised => 'Mano levantada';

  @override
  String get callMutedByModerator => 'Silenciado por un moderador';

  @override
  String workspaceDrag(String name) {
    return 'Arrastrar $name';
  }

  @override
  String get workspaceDropEndHint =>
      'Suelta aquí para ponerlo al final de la lista';

  @override
  String workspaceUpdateDownloaded(String version) {
    return 'Wisetalk $version se ha descargado';
  }

  @override
  String workspaceUpdateOut(String version) {
    return 'Ya salió Wisetalk $version';
  }

  @override
  String get workspaceRestartToUpdate => 'Reiniciar para actualizar';

  @override
  String workspaceUpdateTo(String version) {
    return 'Actualizar a $version';
  }

  @override
  String get workspaceWelcomeTitle => 'Elige un canal de voz';

  @override
  String get workspaceWelcomeHint => 'Haz clic en un canal para unirte.';

  @override
  String get callJoining => 'Uniéndote…';

  @override
  String get callWaitingForKey => 'Esperando la clave de la llamada…';

  @override
  String get callEncrypted => 'Cifrado de extremo a extremo';

  @override
  String videoScreen(String name) {
    return '$name · pantalla';
  }

  @override
  String get videoSharing => 'Estás compartiendo la pantalla';

  @override
  String videoPage(int page, int pages) {
    return 'Página $page de $pages';
  }

  @override
  String get videoPagePrevious => 'Página anterior';

  @override
  String get videoPageNext => 'Página siguiente';

  @override
  String get videoFullScreen => 'Pantalla completa';

  @override
  String get videoExitFullScreen => 'Salir de pantalla completa';

  @override
  String get videoFloat => 'Mostrar sobre otras apps';

  @override
  String get videoDock => 'Volver a Wisetalk';

  @override
  String get videoFloatByHand =>
      'Para que quede por encima de las demás ventanas, haz clic derecho en la barra de título y activa «Siempre encima».';

  @override
  String get connectionExcellent => 'excelente';

  @override
  String get connectionGood => 'buena';

  @override
  String get connectionPoor => 'débil';

  @override
  String get connectionLost => 'perdida';

  @override
  String get connectionChecking => 'comprobando';

  @override
  String connectionStatus(String quality) {
    return 'Conexión: $quality';
  }

  @override
  String get connectionLabel => 'Conexión';

  @override
  String connectionShort(String ping, String loss) {
    return '$ping · $loss de pérdida';
  }

  @override
  String connectionPingLoss(String ping, String loss) {
    return 'Ping $ping, pérdida $loss';
  }

  @override
  String get connectionPing => 'Ping';

  @override
  String get connectionOutgoingLoss => 'Pérdida de salida';

  @override
  String get connectionIncomingLoss => 'Pérdida de entrada';

  @override
  String get connectionJitter => 'Jitter';

  @override
  String get connectionMicrophone => 'Micrófono';

  @override
  String get connectionNotSending => 'Sin enviar';

  @override
  String connectionKilobits(int value) {
    return '$value kbps';
  }

  @override
  String get screenShareTitle => 'Compartir tu pantalla';

  @override
  String get screenShareAction => 'Compartir';

  @override
  String get screenShareBestFor => 'Ideal para';

  @override
  String get screenShareAndroidHint =>
      'A continuación, Android te pregunta si quieres compartir toda la pantalla o una app.';

  @override
  String get screenShareWaylandHint =>
      'El sistema te pregunta qué pantalla o ventana compartir.';

  @override
  String get screenShareText => 'Texto y diapositivas';

  @override
  String get screenShareTextDetail =>
      'Nítido y ligero: pocos fotogramas por segundo.';

  @override
  String get screenShareMotion => 'Vídeos y juegos';

  @override
  String get screenShareMotionDetail =>
      'Fluido: 30 fotogramas por segundo, más pesado en ambos extremos.';

  @override
  String get screenShareSource => 'Pantalla o ventana';

  @override
  String get screenShareSound => 'Compartir sonido';

  @override
  String get screenShareSoundWindow => 'Solo la app de esta ventana.';

  @override
  String get screenShareSoundScreen => 'Todo lo que oyes, sin la llamada.';

  @override
  String get screenShareSoundAny =>
      'La app de una ventana o, para una pantalla, todo lo que oyes, sin la llamada.';

  @override
  String get screenShareSoundPhone =>
      'Todo lo que suena en el teléfono, sin la llamada. Algunas apps no lo permiten.';

  @override
  String get screenShareListFailed =>
      'No se pueden listar las pantallas y ventanas.';

  @override
  String get screenShareChooseTitle => 'Elige una pantalla';

  @override
  String get screenShareChooseHint =>
      'Elige la pantalla que quieres compartir en la ventana del sistema. Wisetalk la seguirá usando hasta que se reinicie. Para elegir cada vez y compartir ventanas sueltas, instala el complemento de PipeWire para GStreamer.';

  @override
  String get soundStream => 'Transmitir sonido…';

  @override
  String get soundStop => 'Dejar de transmitir sonido';

  @override
  String get soundEnd => 'Detener';

  @override
  String soundTaken(String name) {
    return '$name ya está transmitiendo sonido.';
  }

  @override
  String get soundTitle => 'Transmitir sonido';

  @override
  String get soundStart => 'Transmitir';

  @override
  String get soundPrograms => 'Sonando ahora';

  @override
  String get soundOpenPrograms => 'Programas abiertos';

  @override
  String get soundEverything => 'Todo menos Wisetalk';

  @override
  String get soundNothing =>
      'Ningún programa está sonando. Reproduce algo y aparecerá aquí.';

  @override
  String get soundHint =>
      'Usa auriculares; si no, tu micrófono volverá a captar el sonido. Los demás oyen el programa con el volumen que tenga puesto.';

  @override
  String get soundHintMac =>
      'En un Mac el sonido se transmite en mono. Mientras tu micrófono está activado, va mezclado con tu voz y los demás no pueden bajarlo por separado. macOS debe permitir que Wisetalk grabe la pantalla.';

  @override
  String get soundName => 'Qué suena';

  @override
  String get soundOptional => 'Opcional';

  @override
  String get soundScreenFirst =>
      'Tu pantalla ya se comparte con sonido. Deja de compartirla primero.';

  @override
  String get soundFailed => 'No se puede transmitir el sonido.';

  @override
  String get soundQuit =>
      'El programa se ha cerrado, así que tu transmisión de sonido ha terminado.';

  @override
  String get soundEnded => 'Tu transmisión de sonido ha terminado.';

  @override
  String get soundStrip => 'Transmisión de sonido';

  @override
  String soundStreams(String name) {
    return '$name transmite sonido';
  }

  @override
  String get soundYours => 'Estás transmitiendo sonido';

  @override
  String get soundMark => 'Transmite sonido';

  @override
  String get soundVolume => 'Volumen de la transmisión';

  @override
  String get soundMute => 'Silenciar la transmisión para mí';

  @override
  String get soundUnmute => 'Volver a oír la transmisión';

  @override
  String get problemOnlyManagersStreamSound =>
      'Solo quienes gestionan el canal pueden transmitir sonido en él.';

  @override
  String get problemSoundTitleLength =>
      'El título puede tener como máximo 60 caracteres.';

  @override
  String get problemNotSignedIn => 'No has iniciado sesión.';

  @override
  String get problemAccountRequired => 'Primero inicia sesión con una cuenta.';

  @override
  String get problemAccountBanned => 'Esta cuenta está baneada.';

  @override
  String get problemSignedOutByProvider =>
      'Tu proveedor de inicio de sesión cerró tu sesión. Vuelve a iniciar sesión.';

  @override
  String get problemServiceAccount =>
      'Este token pertenece a un servicio, no a una persona. Inicia sesión con tu propia cuenta.';

  @override
  String get problemSignInUnavailable =>
      'El proveedor de inicio de sesión no responde. Inténtalo de nuevo en un minuto.';

  @override
  String get problemLastIdentity =>
      'Es tu único método de inicio de sesión. Añade otro en el cliente web antes de quitarlo.';

  @override
  String get problemSignInCodeInvalid =>
      'Este código de inicio de sesión ya no es válido. Vuelve a iniciar sesión.';

  @override
  String get problemBrowserCheckMissing =>
      'Falta la comprobación del navegador. Recarga la página e inténtalo de nuevo.';

  @override
  String get problemBrowserCheckFailed =>
      'La comprobación del navegador falló. Recarga la página e inténtalo de nuevo.';

  @override
  String get problemBrowserCheckExpired =>
      'La comprobación del navegador caducó. Inténtalo de nuevo.';

  @override
  String get problemGuestSignInClosed =>
      'El acceso de invitados está cerrado ahora. Inicia sesión con una cuenta.';

  @override
  String get problemGuestAddressBlocked =>
      'Los invitados de esta dirección están bloqueados durante un tiempo.';

  @override
  String get problemTooManyGuests =>
      'Hay demasiados invitados ahora. Inténtalo más tarde o inicia sesión con una cuenta.';

  @override
  String get problemTooManyGuestSignIns =>
      'Demasiados accesos de invitado desde esta dirección. Inténtalo más tarde.';

  @override
  String get problemNameBelongsToAccount =>
      'Este nombre pertenece a una cuenta.';

  @override
  String get problemAccountsCantBeGuests =>
      'Con una cuenta no se puede entrar como invitado.';

  @override
  String get problemNoSuchAccount => 'Esta cuenta no existe.';

  @override
  String get problemNoSuchChannel => 'Este canal ya no existe.';

  @override
  String get problemNoSuchSpace => 'Este espacio ya no existe.';

  @override
  String get problemNoSuchEmoji => 'Este emoji no existe.';

  @override
  String get problemNoSuchGuest => 'Este invitado ya no está conectado.';

  @override
  String get problemNoSuchPicture => 'Esta imagen ya no existe.';

  @override
  String get problemNoSuchMessage => 'Este mensaje ya no existe.';

  @override
  String get problemNoAvatar => 'No hay avatar.';

  @override
  String get problemNotBanned => 'Esta cuenta no está baneada.';

  @override
  String get problemDisplayNameLength =>
      'Un nombre tiene de 1 a 32 caracteres.';

  @override
  String get problemChannelNameLength =>
      'Un nombre de canal tiene de 1 a 64 caracteres.';

  @override
  String get problemSpaceNameLength =>
      'Un nombre de espacio tiene de 1 a 64 caracteres.';

  @override
  String get problemEmojiNameInvalid =>
      'Un nombre de emoji tiene de 2 a 32 caracteres entre a–z, 0–9 y _.';

  @override
  String get problemIconInvalid =>
      'Un icono es un solo emoji o un :custom_emoji:.';

  @override
  String get problemBrandingInvalid =>
      'Los nombres tienen hasta 40 caracteres y el eslogan hasta 120, sin caracteres de control.';

  @override
  String get problemChannelLimitInvalid =>
      'Un canal admite de 1 a 99 personas, o no tiene límite.';

  @override
  String get problemBitrateInvalid =>
      'La tasa de bits del audio debe estar entre 6 y 510 kbit/s.';

  @override
  String get problemPictureType => 'La imagen debe ser PNG, JPEG o WebP.';

  @override
  String get problemAvatarTooLarge => 'La imagen pesa más de 256 KB.';

  @override
  String get problemEmojiTooLarge => 'La imagen pesa más de 128 KB.';

  @override
  String get problemChatPictureTooLarge =>
      'Una imagen puede pesar hasta 20 MB.';

  @override
  String get problemPictureIdTaken => 'Esta imagen ya está aquí.';

  @override
  String get problemChatFullOfPictures =>
      'Este chat tiene demasiadas imágenes. Espera a que se vacíe.';

  @override
  String get problemTooManyPictures => 'Son muchas imágenes. Espera un poco.';

  @override
  String get problemManageNotPerRole =>
      'La gestión no se puede conceder por rol.';

  @override
  String get problemOwnersHaveEveryPermission =>
      'Los propietarios y administradores siempre tienen todos los permisos.';

  @override
  String get problemOneOverridePerRole => 'Solo una regla por rol.';

  @override
  String get problemWhitelistUnknownAccount =>
      'La lista de acceso incluye una cuenta que no existe.';

  @override
  String get problemGuestsNeverWhitelisted =>
      'Los invitados nunca pasan una lista de acceso.';

  @override
  String get problemPushSubscriptionInvalid =>
      'El navegador envió una suscripción a notificaciones defectuosa.';

  @override
  String get problemPushEndpointNotPublic =>
      'La dirección de notificaciones debe ser una dirección HTTPS pública.';

  @override
  String get problemNotAllowedInChannel =>
      'No puedes hacer esto en este canal.';

  @override
  String get problemMayNotEnter => 'No puedes entrar en este canal.';

  @override
  String get problemTheyMayNotEnter =>
      'Esa persona no puede entrar en este canal.';

  @override
  String get problemMayNotModerate => 'No puedes moderar este canal.';

  @override
  String get problemCantModerateYourself => 'No puedes moderarte a ti mismo.';

  @override
  String get problemModerateRank =>
      'No puedes moderar a alguien de tu rango o superior.';

  @override
  String get problemBanRank =>
      'No puedes banear a alguien de tu rango o superior.';

  @override
  String get problemRoleRank =>
      'Solo puedes dar roles inferiores al tuyo, y solo a personas por debajo de ti.';

  @override
  String get problemOnlyAdminsManageServer =>
      'Solo los propietarios y administradores del servidor lo gestionan.';

  @override
  String get problemOnlyAdminsManageBans =>
      'Solo los propietarios y administradores del servidor gestionan los baneos.';

  @override
  String get problemOnlyAdminsManageEmoji =>
      'Solo los propietarios y administradores del servidor gestionan los emoji personalizados.';

  @override
  String get problemOnlyAdminsManageSpaces =>
      'Solo los propietarios y administradores del servidor gestionan los espacios.';

  @override
  String get problemOnlyAdminsChooseChannelOwners =>
      'Solo los propietarios y administradores del servidor eligen a los propietarios de los canales.';

  @override
  String get problemOnlyAdminsChooseSpaceOwners =>
      'Solo los propietarios y administradores del servidor eligen a los propietarios de los espacios.';

  @override
  String get problemOnlySpaceManagersManageSpace =>
      'Solo los administradores y el propietario del espacio pueden gestionarlo.';

  @override
  String get problemOnlySpaceManagersCreateChannels =>
      'Solo los administradores, y los propietarios de un espacio dentro de él, pueden crear canales.';

  @override
  String get problemMoveIntoOwnSpace =>
      'Solo puedes mover canales a un espacio que gestiones.';

  @override
  String get problemOnlyModeratorsInvite =>
      'Solo quien puede moderar el canal puede invitar.';

  @override
  String get problemGuestsCantCreateChannels =>
      'Los invitados no pueden crear canales.';

  @override
  String get problemGuestsCantInvite => 'Los invitados no pueden invitar.';

  @override
  String get problemGuestsCantBan => 'Los invitados no pueden banear.';

  @override
  String get problemGuestsCantGetNotifications =>
      'Los invitados no pueden recibir notificaciones.';

  @override
  String get problemGuestsHaveNoAvatar => 'Los invitados no tienen avatar.';

  @override
  String get problemNotYourDevice => 'Ese dispositivo no es tuyo.';

  @override
  String get problemDeviceOfAnotherAccount =>
      'Este dispositivo pertenece a otra cuenta.';

  @override
  String get problemOwnMessagesOnly =>
      'Solo puedes eliminar tus propios mensajes.';

  @override
  String get problemChannelFull => 'Este canal está lleno.';

  @override
  String get problemInviteUsed => 'Esta invitación ya no funciona. Pide otra.';

  @override
  String get problemTooManyInvites =>
      'Demasiadas invitaciones vigentes. Revoca algunas o espera a que caduquen.';

  @override
  String get problemInviteUntilInvalid =>
      'Una invitación puede durar como mucho 30 días a partir de ahora.';

  @override
  String get problemNoSuchInvite => 'Esta invitación ya no existe.';

  @override
  String get problemInviteRevoked =>
      'Se revocó la invitación con la que entraste.';

  @override
  String get problemJoinChannelFirst => 'Primero únete al canal.';

  @override
  String get problemNotInVoice => 'No estás en un canal de voz.';

  @override
  String get problemNotInThatChannel => 'No estás en ese canal.';

  @override
  String get problemPersonNotInYourChannel =>
      'Esa persona no está en tu canal.';

  @override
  String get problemPersonNotInCall =>
      'Esa persona no está en la llamada de este canal.';

  @override
  String get problemMoveUnsupported =>
      'La aplicación de esa persona no permite moverla: antes hay que actualizarla.';

  @override
  String get problemDeviceNotInChannel =>
      'Ese dispositivo no está en el canal.';

  @override
  String get problemDeviceNotOnline =>
      'Ese dispositivo no está conectado o no puede entrar.';

  @override
  String get problemVoiceNotConfigured =>
      'La voz no está configurada en este servidor.';

  @override
  String get problemSummonNeedsAccount =>
      'Inicia sesión con una cuenta para llamar a alguien.';

  @override
  String get problemCantSummonYourself => 'No puedes llamarte a ti mismo.';

  @override
  String get problemAlreadyHere => 'Esa persona ya está aquí.';

  @override
  String get problemSummonsOff => 'Esa persona desactivó las llamadas.';

  @override
  String get problemSummonedRecently =>
      'Ya llamaste a esa persona hace menos de 5 minutos.';

  @override
  String get problemMessageLength => 'Un mensaje tiene de 1 a 2000 caracteres.';

  @override
  String get problemUploadPictureFirst => 'La imagen no se subió.';

  @override
  String get problemPictureNotAccepted => 'Este chat no acepta esta imagen.';

  @override
  String get problemChatHasNoKey => 'Este chat aún no tiene clave.';

  @override
  String get problemNobodyHasChatKey =>
      'Nadie conectado tiene la clave de este chat.';

  @override
  String get problemNotCurrentChatKey => 'Esa no es la clave actual del chat.';

  @override
  String get problemChatKeyChanged =>
      'La clave del chat cambió. Inténtalo de nuevo.';

  @override
  String get problemEnvelopesForAnotherKey =>
      'Las claves se sellaron para otra clave del chat.';

  @override
  String get problemSealForYourself => 'Sella la clave también para ti.';

  @override
  String get problemSealDeviceCount =>
      'Una clave se sella para entre 1 y 1000 dispositivos.';

  @override
  String get problemNoLongerAllowed => 'Ya no tienes acceso a este canal.';

  @override
  String get problemJoinedElsewhere => 'Entraste desde otro dispositivo.';

  @override
  String problemKickedBy(String by) {
    return '$by te sacó del canal.';
  }

  @override
  String problemGuestRemovedBy(String by) {
    return '$by te sacó. Los invitados de tu dirección quedan bloqueados un día.';
  }

  @override
  String get problemBannedFromServer =>
      'Tu cuenta está baneada en este servidor.';

  @override
  String get problemGuestSignInClosedByAdmin =>
      'Un administrador cerró el acceso de invitados.';

  @override
  String get problemHelloFirst =>
      'La conexión no estaba lista. Recarga la página.';

  @override
  String get problemUnreadableCommand =>
      'El servidor no entendió eso. Recarga la página.';

  @override
  String get problemUnsupportedProtocol =>
      'Esta versión de Wisetalk es demasiado antigua para el servidor. Recarga la página.';

  @override
  String get problemSlowDown => 'Ve un poco más despacio.';

  @override
  String get problemTooManyCommands =>
      'Demasiadas acciones a la vez. Ve un poco más despacio.';

  @override
  String get problemGone => 'Eso ya no existe.';

  @override
  String get problemInternal => 'Algo salió mal en el servidor.';

  @override
  String get problemTooLarge => 'Es demasiado grande para enviarlo.';

  @override
  String get problemUnavailable =>
      'El servidor no responde. Inténtalo de nuevo en un minuto.';

  @override
  String get secretsUnavailable =>
      'Wisetalk no puede abrir el almacén de contraseñas de tu sistema, donde guarda tus servidores y claves. Desbloquéalo o reinicia el dispositivo y vuelve a intentarlo.';

  @override
  String get signOutFailed =>
      'Tu sesión sigue abierta aquí. Wisetalk no puede conectar con el servidor ni abrir el almacén de contraseñas de tu sistema. Revisa la conexión o desbloquea el almacén y vuelve a intentarlo.';

  @override
  String get gamesSpy => 'Espía';

  @override
  String get gamesSpyAbout =>
      'Todos tienen la misma palabra menos el espía, que disimula e intenta que condenéis a un inocente.';

  @override
  String get gamesMafia => 'Mafia';

  @override
  String get gamesMafiaAbout =>
      'De noche la mafia elige una víctima. De día todos hablan y votan quién es de la mafia.';

  @override
  String get gamesWhoAmI => '¿Quién soy?';

  @override
  String get gamesWhoAmIAbout =>
      'Ves el personaje de todos menos el tuyo, y averiguas quién eres con preguntas de sí o no.';

  @override
  String get gamesStart => 'Empezar un juego…';

  @override
  String get gamesEnd => 'Terminar el juego';

  @override
  String get gamesEndTitle => '¿Terminar el juego?';

  @override
  String get gamesEndMessage =>
      'La ronda se corta aquí para todos y nadie la gana.';

  @override
  String gamesPlayedHere(String game) {
    return 'Se está jugando: $game';
  }

  @override
  String get gamesHushed => 'El juego mantiene tu micrófono apagado por ahora';

  @override
  String gamesTable(String game) {
    return 'Mesa: $game';
  }

  @override
  String gamesRound(int count) {
    return 'Ronda $count';
  }

  @override
  String get gamesWatching =>
      'Estás mirando. Las cartas son secretas hasta que acabe la ronda; después podrás sentarte.';

  @override
  String gamesTimeLeft(String time) {
    return 'Tiempo restante: $time';
  }

  @override
  String get gamesTenSeconds => 'Quedan diez segundos';

  @override
  String gamesVotedBy(String names) {
    return 'Votos de $names';
  }

  @override
  String get gamesCardYours => 'Tu carta';

  @override
  String get gamesCardPeek =>
      'Mantén pulsado para mirar, toca para darle la vuelta';

  @override
  String get gamesCardCover => 'Toca para taparla otra vez';

  @override
  String get gamesCardSharing =>
      'Estás compartiendo la pantalla: otros pueden ver tu carta';

  @override
  String get gamesSeatYou => 'Tú';

  @override
  String get gamesSeatSeated => 'En la mesa';

  @override
  String get gamesSeatWatching => 'Mirando';

  @override
  String get gamesSeatDropped =>
      'Se cortó la conexión; el sitio se guarda un minuto';

  @override
  String get gamesSeatGone => 'Dejó el juego';

  @override
  String get gamesLobbyReady =>
      'Ya hay jugadores suficientes. Empieza cuando quieras.';

  @override
  String get gamesLobbyWait => 'Esperando a que empiece.';

  @override
  String get gamesLobbyStart => 'Empezar';

  @override
  String get gamesLobbySitDown => 'Sentarse';

  @override
  String get gamesLobbyGetUp => 'Levantarse';

  @override
  String get gamesLobbySitHere => 'Siéntate aquí';

  @override
  String get gamesLobbyFree => 'Libre';

  @override
  String get gamesLobbyFull => 'La mesa está completa.';

  @override
  String get gamesLobbyChange => 'Cambiar…';

  @override
  String get gamesFactsCommissioner => 'Con comisario';

  @override
  String get gamesFactsDoctor => 'Con médico';

  @override
  String gamesFactsNight(String time) {
    return 'La noche dura $time';
  }

  @override
  String get gamesFactsHush => 'De noche los micrófonos se apagan';

  @override
  String get gamesFactsDealPlayers => 'Cada uno elige un personaje para otro';

  @override
  String get gamesFactsDealRandom => 'Personajes al azar';

  @override
  String gamesFactsTurn(String time) {
    return '$time por pregunta';
  }

  @override
  String get gamesFactsNoLimit => 'Preguntas sin límite de tiempo';

  @override
  String get gamesPresetEverywhere => 'Todos los idiomas';

  @override
  String get gamesLaunchTitle => 'Empezar un juego';

  @override
  String get gamesLaunchChangeTitle => 'Cambiar el juego';

  @override
  String get gamesLaunchWhich => 'Juego';

  @override
  String gamesLaunchPlayers(int min, int max) {
    return 'De $min a $max jugadores';
  }

  @override
  String gamesLaunchMinutes(int min, int max) {
    return 'De $min a $max minutos';
  }

  @override
  String get gamesLaunchPreset => 'Plantilla';

  @override
  String get gamesLaunchSearch => 'Buscar';

  @override
  String get gamesLaunchNoMatch => 'No hay coincidencias.';

  @override
  String get gamesLaunchNoPresets =>
      'No hay plantillas activas para este juego. Un administrador puede añadirlas.';

  @override
  String get gamesLaunchLoadFailed => 'No se pueden cargar las plantillas.';

  @override
  String get gamesLaunchSettings => 'Ajustes';

  @override
  String get gamesLaunchOpen => 'Abrir la mesa';

  @override
  String get gamesLaunchChange => 'Cambiar';

  @override
  String get gamesSetupByPlayers => 'Según los jugadores';

  @override
  String get gamesSetupMinutes => 'Tiempo para todas las pistas';

  @override
  String get gamesSetupSpies => 'Espías';

  @override
  String get gamesSetupSpiesDetail => 'Dos solo a partir de 7 jugadores';

  @override
  String get gamesSetupMafia => 'Mafiosos';

  @override
  String get gamesSetupCommissioner => 'Comisario';

  @override
  String get gamesSetupCommissionerDetail =>
      'Investiga a una persona cada noche';

  @override
  String get gamesSetupDoctor => 'Médico';

  @override
  String get gamesSetupDoctorDetail => 'Protege a una persona cada noche';

  @override
  String get gamesSetupWith => 'Sí';

  @override
  String get gamesSetupWithout => 'No';

  @override
  String get gamesSetupNight => 'Noche';

  @override
  String get gamesSetupDay => 'Día';

  @override
  String get gamesSetupVote => 'Votación';

  @override
  String get gamesSetupHush => 'Apagar los micrófonos';

  @override
  String get gamesSetupHushDetail =>
      'De noche para todos y, para los eliminados, hasta el final';

  @override
  String get gamesSetupDeal => 'Quién elige los personajes';

  @override
  String get gamesSetupDealPlayers => 'Los jugadores, unos a otros';

  @override
  String get gamesSetupDealRandom => 'El azar';

  @override
  String get gamesSetupOwnWords => 'Personajes propios';

  @override
  String get gamesSetupOwnWordsDetail =>
      'Se puede escribir a cualquiera, aunque no esté en la plantilla';

  @override
  String get gamesSetupTurn => 'Tiempo por pregunta';

  @override
  String get gamesSetupNoLimit => 'Sin límite';

  @override
  String get gamesMenuTitle => 'Opciones del juego';

  @override
  String get gamesMenuChange => 'Cambiar el juego…';

  @override
  String get gamesMenuLeave => 'Dejar el juego';

  @override
  String get gamesMenuRemove => 'Quitar a un jugador';

  @override
  String get gamesResultsWinners => 'Ganadores';

  @override
  String get gamesResultsAgain => 'Jugar otra vez';

  @override
  String get gamesResultsWait =>
      'Quien dirige el juego puede empezar otra ronda.';

  @override
  String get gamesRulesOpen => 'Cómo se juega';

  @override
  String gamesRulesTitle(String game) {
    return 'Cómo se juega: $game';
  }

  @override
  String get gamesRulesSpy1 =>
      'Votad un tema. Todos reciben una carta con la misma palabra de ese tema; solo la del espía viene sin ella. En grupos grandes hay dos espías, que no saben el uno del otro.';

  @override
  String get gamesRulesSpy2 =>
      'Por turnos, dad en voz alta una pista sobre la palabra sin decirla. Si es muy vaga, pareces el espía; si es muy clara, el espía la adivina.';

  @override
  String get gamesRulesSpy3 =>
      'Cuando todos hayan dado una pista, puedes acusar a alguien, una vez por ronda. El reloj se para y los demás votan. Todos tienen que estar de acuerdo; con dos espías, uno puede no estarlo. Si condenáis a un inocente, gana el espía.';

  @override
  String get gamesRulesSpy4 =>
      'El espía también puede decir la palabra en cualquier momento: si acierta, gana; si falla, pierde. Cuando se acaba el tiempo hay una última votación. Si no da con un espía, gana él.';

  @override
  String get gamesRulesMafia1 =>
      'Cada uno recibe un papel secreto. La mafia se conoce entre sí. Los civiles solo saben quiénes son ellos mismos.';

  @override
  String get gamesRulesMafia2 =>
      'De noche la mafia elige una víctima, el comisario investiga a alguien y el médico protege a alguien. Los civiles también tocan a un sospechoso, para que nadie se delate. La primera noche no muere nadie.';

  @override
  String get gamesRulesMafia3 =>
      'De día todos hablan y luego votan quién tiene que irse. Si hay empate se vota otra vez. Si vuelve a haberlo, no se va nadie. Quien se va decide si enseña su carta.';

  @override
  String get gamesRulesMafia4 =>
      'El pueblo gana cuando no queda ningún mafioso. La mafia gana en cuanto son tantos como todos los demás.';

  @override
  String get gamesRulesWhoAmI1 =>
      'Cada uno lleva una nota con un personaje. Ves todas menos la tuya.';

  @override
  String get gamesRulesWhoAmI2 =>
      'En tu turno, pregunta en voz alta algo que se responda con sí o no. Los demás tocan su respuesta. Mientras la mayoría no diga que no, sigues preguntando.';

  @override
  String get gamesRulesWhoAmI3 =>
      'Cuando creas saberlo, adivina. Si aciertas, ves tu nota y te llevas tu puesto. Si fallas, pasa el turno.';

  @override
  String get gamesRulesWhoAmI4 =>
      'El primero en adivinarlo gana la ronda. El último tiene tres preguntas más antes de que se descubran todas las notas.';

  @override
  String gamesCharacters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personajes',
      one: '$count personaje',
    );
    return '$_temp0';
  }

  @override
  String gamesLobbyMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count jugadores.',
      one: 'Falta un jugador.',
    );
    return '$_temp0';
  }

  @override
  String gamesLobbySeated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en la mesa',
      one: '$count en la mesa',
    );
    return '$_temp0';
  }

  @override
  String gamesFactsSpies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count espías',
      one: 'Un espía',
    );
    return '$_temp0';
  }

  @override
  String gamesFactsMafia(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mafiosos',
      one: 'Un mafioso',
    );
    return '$_temp0';
  }

  @override
  String gamesSeatWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ganó $count rondas',
      one: 'Ganó $count ronda',
    );
    return '$_temp0';
  }

  @override
  String get problemGameTextInvalid =>
      'Escribe una sola línea de 60 caracteres como máximo.';

  @override
  String get gamesNewer =>
      'Este juego es más nuevo que tu aplicación. Actualízala para jugar.';

  @override
  String get problemNoSuchPreset => 'Esta plantilla ya no está en el servidor.';

  @override
  String get problemPresetBuiltIn =>
      'Esta plantilla viene con el servidor: solo se puede desactivar.';

  @override
  String problemPresetInvalid(String path, String detail) {
    return 'La plantilla no es válida: $path $detail';
  }

  @override
  String get problemTooManyPresets =>
      'Este servidor ya tiene el máximo de plantillas. Elimina una primero.';

  @override
  String get problemOnlyManagersRunGames =>
      'Solo quien gestiona el canal puede dirigir juegos en él.';

  @override
  String get problemGameOff => 'Este juego está desactivado en este servidor.';

  @override
  String get problemNoGame => 'No hay ningún juego en este canal.';

  @override
  String get problemGameAlreadyOpen => 'Ya hay un juego en este canal.';

  @override
  String get problemGameSetupInvalid =>
      'Estos ajustes no sirven para el juego.';

  @override
  String problemGameNeedsPlayers(int min) {
    return 'Aún faltan jugadores. Hacen falta al menos $min.';
  }

  @override
  String problemGameFull(int max) {
    return 'La mesa está completa. Este juego admite $max jugadores como máximo.';
  }

  @override
  String get problemNotAPlayer => 'Estás viendo la partida, no jugando.';

  @override
  String get problemNotNow =>
      'Eso no se puede hacer en este momento del juego.';

  @override
  String gamesMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      many: '$count minutos',
      one: '$count minuto',
    );
    return '$_temp0';
  }

  @override
  String gamesSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count segundos',
      many: '$count segundos',
      one: '$count segundo',
    );
    return '$_temp0';
  }

  @override
  String gamesFactsHints(String time) {
    return 'Pistas: $time';
  }

  @override
  String gamesFactsHint(String time) {
    return '$time por pista';
  }

  @override
  String get gamesFactsWords => 'Todos ven la lista de palabras';

  @override
  String get gamesLaunchThemeVote => 'Los jugadores votan el tema en la mesa.';

  @override
  String get gamesSetupHint => 'Tiempo por pista';

  @override
  String get gamesSetupWords => 'Mostrar todas las palabras';

  @override
  String get gamesSetupWordsDetail =>
      'Todos ven la lista del tema. Más fácil para el espía';

  @override
  String get gamesSpyDossier => 'Tu expediente';

  @override
  String gamesSpyTheme(String theme) {
    return 'Tema: $theme';
  }

  @override
  String get gamesSpyCardSpy => 'Eres el espía';

  @override
  String get gamesSpyCardSpyHint =>
      'En tu turno, di algo vago sobre el tema. Haz que condenen a un inocente o adivina la palabra.';

  @override
  String gamesSpyCardSaid(String word) {
    return 'Tu palabra: $word.';
  }

  @override
  String get gamesSpyTurnYours => 'Te toca: da una pista';

  @override
  String get gamesSpyTurnHow =>
      'Da una pista en voz alta sin decir la palabra. ¿No tienes palabra? Disimula.';

  @override
  String gamesSpyTurnOther(String name) {
    return '$name da una pista';
  }

  @override
  String gamesSpyTurnNext(String name) {
    return 'Después: $name';
  }

  @override
  String get gamesSpyTurnYouNext =>
      'Después te toca a ti. Piensa en una pista.';

  @override
  String get gamesSpyTurnSaid => 'Dicho';

  @override
  String get gamesSpyTurnPass => 'Pasar el turno';

  @override
  String get gamesSpyNotesTitle => 'Quién dijo qué';

  @override
  String get gamesSpyNotesPrivate => 'Solo tú ves tus notas.';

  @override
  String gamesSpyNotesOf(String name) {
    return 'Tu nota sobre $name';
  }

  @override
  String get gamesSpyNotesPlaceholder => '¿Qué pista?';

  @override
  String get gamesSpyWordsTitle => 'Palabras del tema';

  @override
  String get gamesSpyWordsHint =>
      'Toca una palabra para tacharla. Solo tú ves las marcas.';

  @override
  String get gamesSpyThemesTitle => 'Votad el tema';

  @override
  String get gamesSpyThemesHint =>
      'Toca el que quieras. Puedes cambiar de idea hasta el comienzo.';

  @override
  String get gamesSpyThemesSit => 'Votan quienes están sentados a la mesa.';

  @override
  String get gamesSpyThemesDefault => 'predeterminado';

  @override
  String get gamesSpyThemesNone => 'Se juega si nadie vota';

  @override
  String get gamesSpyThemesLeads => 'Va ganando';

  @override
  String gamesSpyThemesLeader(String theme) {
    return 'Va ganando $theme.';
  }

  @override
  String get gamesSpyThemesTie => 'Empate: decide el azar';

  @override
  String get gamesSpyAccuseOpen => 'Acusar…';

  @override
  String get gamesSpyAccuseEarly =>
      'Podrás acusar cuando todos hayan dado una pista.';

  @override
  String get gamesSpyAccuseOnce => 'Puedes acusar a alguien una vez por ronda.';

  @override
  String get gamesSpyAccuseUsed => 'Ya has hecho tu acusación en esta ronda.';

  @override
  String get gamesSpyAccuseTitle => '¿A quién acusas?';

  @override
  String get gamesSpyAccuseDetail =>
      'Toca a una persona. El reloj se para y los demás votan.';

  @override
  String gamesSpyAccusationTitle(String suspect) {
    return '¿Es $suspect un espía?';
  }

  @override
  String gamesSpyAccusationBy(String by) {
    return 'Acusa $by.';
  }

  @override
  String get gamesSpyAccusationAll => 'Todos tienen que estar de acuerdo.';

  @override
  String get gamesSpyAccusationButOne => 'Uno puede estar en contra.';

  @override
  String gamesSpyAccusationYou(String by) {
    return '$by te acusa';
  }

  @override
  String get gamesSpyAccusationDefend =>
      'Defiéndete en voz alta mientras los demás votan.';

  @override
  String gamesSpyAccusationYours(String suspect) {
    return 'Acusas a $suspect';
  }

  @override
  String get gamesSpyAccusationConvince =>
      'Tu voto ya cuenta. Convence a los demás.';

  @override
  String gamesSpyAccusationStopped(String time) {
    return 'El reloj está parado; quedan $time';
  }

  @override
  String get gamesSpyAccusationChoice => 'Tu voto';

  @override
  String get gamesSpyAccusationYes => 'Sí, es espía';

  @override
  String get gamesSpyAccusationNo => 'No';

  @override
  String gamesSpyAccusationFailed(String suspect) {
    return 'Faltaron votos contra $suspect. Siguen las pistas.';
  }

  @override
  String get gamesSpyGuessOpen => 'Decir la palabra…';

  @override
  String get gamesSpyVotesTitle => 'Quién ha votado';

  @override
  String get gamesSpyVotesIn => 'Ha votado';

  @override
  String get gamesSpyVotesWaiting => 'Aún no ha votado';

  @override
  String get gamesSpyLastTap =>
      'Toca una foto. Quien tenga más votos es condenado; si hay empate, el espía escapa.';

  @override
  String get gamesSpyLastVoted =>
      'Tu voto está registrado. Puedes cambiarlo hasta que voten todos.';

  @override
  String get gamesSpyLastWatch =>
      'Cada uno señala a un sospechoso. Quien tenga más votos es condenado; si hay empate, el espía escapa.';

  @override
  String get gamesSpyGuessTitle => 'Decir la palabra';

  @override
  String get gamesSpyGuessLabel => 'La palabra';

  @override
  String get gamesSpyGuessSpy =>
      'Con esto termina la ronda. Si aciertas, gana el espía; si fallas, ganan los demás.';

  @override
  String get gamesSpyGuessOthers =>
      'Solo el espía puede hacerlo; en tu caso no pasa nada. Todos tienen el botón, para que ninguna pantalla delate al espía.';

  @override
  String get gamesSpyGuessAction => 'Decir';

  @override
  String gamesSpyJudgeTitle(String name) {
    return '$name es el espía. ¿Vale?';
  }

  @override
  String get gamesSpyJudgeDetail =>
      'Compara la respuesta con la palabra de tu carta. Solo cuentan los votos de quienes la tienen.';

  @override
  String get gamesSpyJudgeWatch =>
      'Los jugadores comparan la respuesta con la palabra.';

  @override
  String get gamesSpyJudgeMine => 'Los demás deciden';

  @override
  String get gamesSpyJudgeMineDetail =>
      'Están votando si has dicho la palabra.';

  @override
  String get gamesSpyJudgeYes => 'Vale';

  @override
  String get gamesSpyJudgeNo => 'No vale';

  @override
  String get gamesSpyTagAccuse => 'Acusar';

  @override
  String get gamesSpyTagVote => 'Votar';

  @override
  String get gamesSpyTagSuspect => 'En la mira';

  @override
  String get gamesSpyTagSpy => 'Espía';

  @override
  String get gamesSpyEndCaught => 'El espía ha caído';

  @override
  String get gamesSpyEndCalledOff => 'La ronda se ha cancelado';

  @override
  String gamesSpyEndConvicted(String player) {
    return 'Los votos acertaron: $player.';
  }

  @override
  String gamesSpyEndInnocent(String player) {
    return 'Los votos señalaron a $player, que no era espía.';
  }

  @override
  String gamesSpyEndGuessed(String player, String guess) {
    return '$player acertó la palabra: $guess.';
  }

  @override
  String gamesSpyEndWrong(String player, String guess) {
    return '$player dijo la palabra equivocada: $guess.';
  }

  @override
  String get gamesSpyEndNoVerdict => 'La última votación no señaló a nadie.';

  @override
  String get gamesSpyEndTooFew =>
      'El espía se fue o quedaron muy pocos jugadores. Nadie gana.';

  @override
  String get gamesSpyEndWord => 'La palabra';

  @override
  String get gamesSpyStampSolved => 'Resuelto';

  @override
  String get gamesSpyStampUnsolved => 'Sin resolver';

  @override
  String get gamesSpyStampCalledOff => 'Cancelado';

  @override
  String get gamesSpySealed => 'Expediente sellado';

  @override
  String get gamesSkipVote => 'Pasar a la votación';

  @override
  String get gamesSkipNight => 'Que caiga la noche';

  @override
  String get gamesSkipWord => 'Terminar la última palabra';

  @override
  String get gamesSkipQuestions => 'Empezar las preguntas';

  @override
  String get gamesSkipQuestion => 'Terminar esta pregunta';

  @override
  String get gamesSkipTitle => '¿Seguir ya?';

  @override
  String get gamesSkipMessage =>
      'Esto termina al momento para todos, quede el tiempo que quede.';

  @override
  String get gamesSetupTheme => 'Tema si nadie vota';

  @override
  String get gamesSpyUntilVote => 'hasta la última votación';

  @override
  String gamesWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palabras',
      one: '$count palabra',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyAmong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hay $count espías en la mesa',
      one: 'Hay un espía en la mesa',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyLastTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se acabó el tiempo. ¿Quién es un espía?',
      one: 'Se acabó el tiempo. ¿Quién es el espía?',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyEndAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ganan los espías',
      one: 'Gana el espía',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyEndSpies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Los espías',
      one: 'El espía',
    );
    return '$_temp0';
  }

  @override
  String get gamesMafiaRoleCivilian => 'Civil';

  @override
  String get gamesMafiaRoleMafia => 'Mafia';

  @override
  String get gamesMafiaRoleCommissioner => 'Comisario';

  @override
  String get gamesMafiaRoleDoctor => 'Médico';

  @override
  String gamesMafiaRoleIs(String role) {
    return 'Papel: $role';
  }

  @override
  String get gamesMafiaRoleSecret => 'El papel es secreto hasta el final.';

  @override
  String get gamesMafiaAboutCivilian =>
      'De día, averigua quién es de la mafia y vota contra ella.';

  @override
  String get gamesMafiaAboutMafia =>
      'De noche, elige quién cae. De día, hazte pasar por civil.';

  @override
  String get gamesMafiaAboutCommissioner =>
      'Investiga a una persona cada noche. Las respuestas están en tu libreta.';

  @override
  String get gamesMafiaAboutDoctor =>
      'Protege a una persona cada noche, o a ti. Nunca a la misma dos veces seguidas.';

  @override
  String get gamesMafiaCardsTitle => 'Las cartas están repartidas';

  @override
  String get gamesMafiaCardsDetail =>
      'Mira la tuya sin que nadie la vea. Se hará de noche cuando todos estén listos.';

  @override
  String get gamesMafiaCardsWatch =>
      'Todos miran su carta. Se hará de noche cuando estén listos.';

  @override
  String get gamesMafiaCardsReady => 'Todo claro';

  @override
  String get gamesMafiaCardsDeck => 'En esta ronda';

  @override
  String get gamesMafiaReady => 'Listo';

  @override
  String get gamesMafiaWaiting => 'Esperando a los demás.';

  @override
  String gamesMafiaNightTitle(int day) {
    return 'Noche $day';
  }

  @override
  String get gamesMafiaNightAsleep =>
      'El pueblo duerme. Amanecerá cuando se consuma la vela.';

  @override
  String get gamesMafiaNightMafia => '¿A quién pierde el pueblo esta noche?';

  @override
  String get gamesMafiaNightMafiaTeam =>
      '¿A quién pierde el pueblo esta noche? Veis las marcas de los demás y decide la mayoría.';

  @override
  String get gamesMafiaNightCommissioner =>
      '¿A quién investigas esta noche? Por la mañana la respuesta estará en tu libreta.';

  @override
  String get gamesMafiaNightDoctor => '¿A quién proteges esta noche?';

  @override
  String get gamesMafiaNightCivilian =>
      '¿De quién sospechas? No cambia nada, pero encubre a quienes tienen trabajo.';

  @override
  String gamesMafiaNightMeetTeam(String names) {
    return 'Estáis juntos en esto: $names. La primera noche no cae nadie. Marcad a alguien para poneros de acuerdo.';
  }

  @override
  String get gamesMafiaNightMeetAlone =>
      'Eres el único mafioso. La primera noche no cae nadie. Marca a cualquiera.';

  @override
  String get gamesMafiaNightMeetDoctor =>
      'La primera noche nadie corre peligro. Toca a cualquiera para no delatarte.';

  @override
  String get gamesMafiaNightPrivate =>
      'Estás compartiendo la pantalla, así que tu tarea está escrita en la carta. Dale la vuelta cuando nadie mire.';

  @override
  String get gamesMafiaChange =>
      'Puedes cambiar tu elección hasta que se acabe el tiempo.';

  @override
  String get gamesMafiaTagTeam => 'Contigo';

  @override
  String get gamesMafiaTagLastNight => 'Anoche';

  @override
  String get gamesMafiaDayWaking => 'El pueblo despierta';

  @override
  String gamesMafiaDayTitle(int day) {
    return 'Día $day';
  }

  @override
  String get gamesMafiaDayTalk =>
      'Hablad entre vosotros. La votación empieza cuando haya bastante gente lista.';

  @override
  String get gamesMafiaDayCheck =>
      'Tus investigaciones están en la libreta. Dale la vuelta a la carta para leerlas.';

  @override
  String get gamesMafiaDayReady => 'Listo para votar';

  @override
  String gamesMafiaDayCount(int count, int needed) {
    return 'Listos: $count de $needed necesarios';
  }

  @override
  String get gamesMafiaPaperName => 'Diario de la mañana';

  @override
  String gamesMafiaPaperKilled(String name) {
    return '$name no ha despertado';
  }

  @override
  String get gamesMafiaPaperYou => 'No has despertado';

  @override
  String get gamesMafiaPaperQuiet => 'Todos han despertado';

  @override
  String get gamesMafiaPaperQuietWhy =>
      'No ha muerto nadie. El diario no dice por qué.';

  @override
  String get gamesMafiaPaperFirst =>
      'La mafia se ha reunido. Desde la próxima noche, nadie está a salvo.';

  @override
  String get gamesMafiaVoteTitle => '¿Quién se va del pueblo?';

  @override
  String get gamesMafiaVoteDetail =>
      'Los votos quedan boca abajo hasta el recuento.';

  @override
  String get gamesMafiaVoteAgain => 'Empate. Se vota otra vez';

  @override
  String gamesMafiaVoteAmong(String names) {
    return 'Solo entre $names. Si vuelve a haber empate, no se va nadie.';
  }

  @override
  String get gamesMafiaVoteNobody => 'Nadie';

  @override
  String get gamesMafiaVoteVoted => 'Ya votó';

  @override
  String gamesMafiaVoteCount(int count, int all) {
    return 'Han votado: $count de $all';
  }

  @override
  String get gamesMafiaVerdictCounting => 'Contando los votos';

  @override
  String get gamesMafiaVerdictOpen => 'Papeleta a papeleta.';

  @override
  String gamesMafiaVerdictOut(String name) {
    return '$name se va del pueblo';
  }

  @override
  String get gamesMafiaVerdictYou => 'Te vas del pueblo';

  @override
  String get gamesMafiaVerdictWord =>
      'Le toca la última palabra. Dejad que hable.';

  @override
  String get gamesMafiaVerdictYourWord =>
      'La última palabra es tuya. Dila antes de que se consuma la vela.';

  @override
  String get gamesMafiaVerdictNobody => 'Nadie se va del pueblo';

  @override
  String get gamesMafiaVerdictTie => 'Hay empate.';

  @override
  String get gamesMafiaVerdictMost => 'La mayoría votó que no se fuera nadie.';

  @override
  String get gamesMafiaVerdictNone => 'No ha votado nadie.';

  @override
  String get gamesMafiaFallKilled => 'Murió de noche';

  @override
  String get gamesMafiaFallVotedOut => 'Fuera por votación';

  @override
  String get gamesMafiaFallLeft => 'Dejó el juego';

  @override
  String get gamesMafiaFallenYou =>
      'Estás fuera de la ronda. Mira y escucha: los papeles de los vivos son secretos hasta el final.';

  @override
  String get gamesMafiaHushNight =>
      'Tu micrófono está apagado hasta la mañana.';

  @override
  String get gamesMafiaHushFallen =>
      'Tu micrófono sigue apagado hasta que acabe la ronda.';

  @override
  String gamesMafiaNotesWith(String names) {
    return 'Contigo: $names';
  }

  @override
  String get gamesMafiaNotesAlone => 'Actúas en solitario.';

  @override
  String get gamesMafiaNotesEmpty => 'Aún no hay investigaciones.';

  @override
  String get gamesMafiaNotesNotMafia => 'No es mafia';

  @override
  String gamesMafiaNotesLastNight(String name) {
    return 'Anoche: $name. Esta noche tiene que ser otra persona.';
  }

  @override
  String get gamesMafiaEndTown => 'Gana el pueblo';

  @override
  String get gamesMafiaEndTownWhy => 'No queda ningún mafioso.';

  @override
  String get gamesMafiaEndHidden => 'Gana la mafia';

  @override
  String get gamesMafiaEndHiddenWhy =>
      'Son tantos como todos los demás, y el pueblo es suyo.';

  @override
  String get gamesMafiaEndNobody => 'No gana nadie';

  @override
  String get gamesMafiaEndNobodyWhy =>
      'Tres noches y tres días seguidos sin ninguna baja.';

  @override
  String get gamesMafiaEndRoles => 'Quién era quién';

  @override
  String get gamesMafiaEndStory => 'Así fue';

  @override
  String get gamesMafiaEndChecks => 'Tu libreta';

  @override
  String get gamesMafiaStoryMet => 'La mafia se reunió. Todos despertaron.';

  @override
  String get gamesMafiaStoryQuietNight => 'Todos despertaron.';

  @override
  String get gamesMafiaStoryQuietDay => 'El pueblo no echó a nadie.';

  @override
  String gamesMafiaStoryKilled(String name) {
    return '$name no despertó.';
  }

  @override
  String gamesMafiaStoryVotedOut(String name) {
    return 'El pueblo votó: se fue $name.';
  }

  @override
  String gamesMafiaStoryLeft(String name) {
    return '$name dejó el juego.';
  }

  @override
  String gamesMafiaRevealCard(String name) {
    return 'Carta de $name';
  }

  @override
  String get gamesMafiaRevealAsk => '¿Enseñas tu carta?';

  @override
  String get gamesMafiaRevealShow => 'Enseñar la carta';

  @override
  String get gamesMafiaRevealHide => 'Dejarla oculta';

  @override
  String get gamesMafiaRevealSilence => 'Si no eliges, se queda oculta.';

  @override
  String gamesMafiaRevealChoosing(String name) {
    return '$name decide si enseña la carta.';
  }

  @override
  String get gamesMafiaHushLeft =>
      'Has dejado la ronda. Tu micrófono sigue apagado hasta que acabe.';

  @override
  String get gamesWhoAnswerYes => 'Sí';

  @override
  String get gamesWhoAnswerNo => 'No';

  @override
  String get gamesWhoAnswerUnsure => 'Difícil decir';

  @override
  String get gamesWhoAnswerYours => 'Tu respuesta';

  @override
  String get gamesWhoReady => 'Listo';

  @override
  String gamesWhoReadyCount(int count, int all) {
    return 'Listos: $count de $all';
  }

  @override
  String get gamesWhoOthers => 'Los demás';

  @override
  String get gamesWhoRoster => 'Quién es quién';

  @override
  String gamesWhoPlace(int place) {
    return 'Puesto $place';
  }

  @override
  String gamesWhoStreak(int count) {
    return '$count seguidas';
  }

  @override
  String get gamesWhoGaveUp => 'Se ha rendido';

  @override
  String get gamesWhoGiveUp => 'Rendirse';

  @override
  String get gamesWhoGiveUpTitle => '¿Rendirse?';

  @override
  String get gamesWhoGiveUpMessage =>
      'Verás tu nota y seguirás respondiendo a los demás, pero te quedas sin puesto en esta ronda.';

  @override
  String get gamesWhoPass => 'Pasar';

  @override
  String get gamesWhoSharing =>
      'Estás compartiendo la pantalla, así que las notas están dobladas. Si abres una, la verán todos.';

  @override
  String gamesWhoNoteOf(String name) {
    return 'Nota de $name';
  }

  @override
  String get gamesWhoNoteMine => 'oculta para ti';

  @override
  String get gamesWhoNoteFolded => 'doblada';

  @override
  String get gamesWhoNoteMineWhy =>
      'Todos pueden leer esta nota menos tú. Pregúntales.';

  @override
  String get gamesWhoNoteCovered =>
      'Estás mirando, así que las notas siguen dobladas hasta el final de la ronda. Así nadie da una pista sin querer.';

  @override
  String gamesWhoPickTitle(String name) {
    return '¿Quién es $name?';
  }

  @override
  String gamesWhoPickDetail(String name) {
    return 'Elige un personaje y pega la nota. La leerán todos menos $name.';
  }

  @override
  String get gamesWhoPickSearch => 'Buscar un personaje';

  @override
  String get gamesWhoPickSurprise => 'Sorpréndeme';

  @override
  String get gamesWhoPickIdeas => 'Tres ideas';

  @override
  String get gamesWhoPickNone => 'Aquí no hay ningún personaje con ese nombre.';

  @override
  String gamesWhoPickWords(String text) {
    return 'Escribir «$text»';
  }

  @override
  String get gamesWhoPickWordsDetail => 'Fuera de la lista, con tus palabras';

  @override
  String get gamesWhoPickStick => 'Pegar';

  @override
  String get gamesWhoPickLoadFailed => 'No se pueden cargar los personajes.';

  @override
  String gamesWhoPickedTitle(String name) {
    return '$name lleva tu nota';
  }

  @override
  String get gamesWhoPickedDetail =>
      'Puedes cambiarla hasta que todos estén listos. Alguien aquí también está eligiendo para ti.';

  @override
  String get gamesWhoPickedChange => 'Elegir otro';

  @override
  String get gamesWhoWaitTitle => 'Se están escribiendo las notas';

  @override
  String get gamesWhoWaitDetail =>
      'Cada jugador elige un personaje para otra persona. Las preguntas empiezan cuando todas las notas estén pegadas.';

  @override
  String get gamesWhoTurnMine => 'Tu turno: pregunta en voz alta';

  @override
  String get gamesWhoTurnMineDetail =>
      'Pregunta algo que se responda con sí o no.';

  @override
  String get gamesWhoTurnYes => 'Han dicho que sí. Sigue preguntando.';

  @override
  String get gamesWhoTurnUnsure =>
      'No lo saben con certeza. Pregunta otra cosa.';

  @override
  String gamesWhoTurnOther(String name) {
    return 'Pregunta $name';
  }

  @override
  String get gamesWhoTurnListen => 'Escucha la pregunta y responde.';

  @override
  String get gamesWhoTurnAnswered =>
      'Puedes cambiar la respuesta hasta que contesten todos.';

  @override
  String get gamesWhoTurnWatch => 'Responden los jugadores.';

  @override
  String get gamesWhoGuessOpen => 'Ya sé quién soy';

  @override
  String get gamesWhoGuessTitle => '¿Quién eres?';

  @override
  String get gamesWhoGuessDetail => 'Si fallas, pasa el turno.';

  @override
  String get gamesWhoGuessSearch => 'Tu respuesta';

  @override
  String gamesWhoGuessWords(String text) {
    return 'Decir «$text»';
  }

  @override
  String get gamesWhoGuessWordsDetail =>
      'Fuera de la lista: los demás decidirán si vale.';

  @override
  String get gamesWhoGuessKnown => 'Sabrás al momento si es correcto.';

  @override
  String get gamesWhoGuessSay => 'Soy yo';

  @override
  String get gamesWhoJudgeTitle => '¿Vale?';

  @override
  String gamesWhoJudgeDetail(String name) {
    return '$name lo ha dicho con otras palabras. Compáralo con la nota.';
  }

  @override
  String get gamesWhoJudgeWatch => 'Los jugadores lo comparan con la nota.';

  @override
  String get gamesWhoJudgeMine => 'Los demás deciden';

  @override
  String get gamesWhoJudgeMineDetail =>
      'Están votando si tus palabras encajan con la nota.';

  @override
  String get gamesWhoJudgeYes => 'Vale';

  @override
  String get gamesWhoJudgeNo => 'No vale';

  @override
  String get gamesWhoJudgeVoted => 'Ha votado';

  @override
  String gamesWhoRevealSays(String guess) {
    return 'Soy $guess';
  }

  @override
  String gamesWhoRevealRight(String name, int place) {
    return '$name se lleva el puesto $place';
  }

  @override
  String gamesWhoRevealRightMine(int place) {
    return 'Eres tú. Tu puesto: $place';
  }

  @override
  String gamesWhoRevealWrong(String name) {
    return 'Falló: $name sigue buscando';
  }

  @override
  String get gamesWhoRevealWrongMine => 'Ese no eres tú. Pasa el turno.';

  @override
  String gamesWhoRevealNo(String name) {
    return 'La respuesta a $name es no';
  }

  @override
  String get gamesWhoRevealNoMine => 'Han dicho que no. Pasa el turno.';

  @override
  String gamesWhoRevealGaveUp(String name) {
    return '$name se rinde';
  }

  @override
  String get gamesWhoRevealGaveUpMine => 'Así que eras tú';

  @override
  String get gamesWhoNotebookTitle => 'Mi libreta';

  @override
  String get gamesWhoNotebookOnly => 'Solo la ves tú';

  @override
  String get gamesWhoNotebookNow => '¿Qué preguntas?';

  @override
  String get gamesWhoNotebookUnnamed => '¿Qué preguntaste?';

  @override
  String gamesWhoNotebookNot(String guess) {
    return 'No es $guess';
  }

  @override
  String get gamesWhoNotebookEmpty =>
      'Aquí quedarán las respuestas a tus preguntas.';

  @override
  String gamesWhoEndFirst(String name) {
    return '$name lo adivinó primero';
  }

  @override
  String get gamesWhoEndFirstMine => 'Lo adivinaste antes que nadie';

  @override
  String get gamesWhoEndNobody => 'Nadie lo adivinó';

  @override
  String gamesWhoEndYou(String name) {
    return 'En tu nota ponía: $name.';
  }

  @override
  String get gamesWhoEndNotGuessed => 'No lo adivinó';

  @override
  String gamesWhoSharingPick(String name) {
    return 'Estás compartiendo la pantalla, así que $name puede ver lo que eliges.';
  }

  @override
  String gamesWhoQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preguntas',
      one: '$count pregunta',
    );
    return '$_temp0';
  }

  @override
  String gamesWhoLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count preguntas.',
      one: 'Queda $count pregunta.',
    );
    return '$_temp0';
  }

  @override
  String gamesWhoEndAfter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tras $count preguntas',
      one: 'Tras $count pregunta',
    );
    return '$_temp0';
  }

  @override
  String gamesWhoPickFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resultados',
      one: '$count resultado',
    );
    return '$_temp0';
  }

  @override
  String get gamesLeaveTitle => '¿Dejar el juego?';

  @override
  String get gamesLeaveMessage => 'No podrás volver a esta ronda.';

  @override
  String gamesRemoveTitle(String name) {
    return '¿Quitar a $name?';
  }

  @override
  String get gamesRemoveMessage => 'No podrá volver a esta ronda.';

  @override
  String get gamesRemoveAction => 'Quitar';

  @override
  String gamesLobbyStanding(String names) {
    return 'Aún fuera de la mesa: $names';
  }
}
