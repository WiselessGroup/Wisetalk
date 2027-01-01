// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get brandingTagline => 'Chat vocal et vidéo pour votre communauté';

  @override
  String get brandingSignIn => 'Se connecter';

  @override
  String brandingSignInWith(String provider) {
    return 'Se connecter avec $provider';
  }

  @override
  String brandingHostedBy(String community) {
    return 'Hébergé par $community.';
  }

  @override
  String get signInServers => 'Serveurs';

  @override
  String get signInUnreachable => 'Impossible de joindre le serveur.';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get cancel => 'Annuler';

  @override
  String get signInInBrowser => 'Continuez dans votre navigateur…';

  @override
  String get signInAccountHelp =>
      'Votre nom, votre avatar et les appels vous suivent partout.';

  @override
  String get signInOr => 'ou';

  @override
  String get signInGuest => 'Rejoindre en tant qu’invité';

  @override
  String get signInGuestName => 'Votre nom';

  @override
  String get signInGuestHelp =>
      'Les invités peuvent parler et écouter. Ils ne partagent de vidéo que si leur invitation le permet, et on ne peut pas les appeler.';

  @override
  String get signInJoining => 'Connexion…';

  @override
  String get signInAsGuest => 'Continuer en tant qu’invité';

  @override
  String get signInNobody =>
      'Ce serveur ne laisse entrer personne pour le moment.';

  @override
  String get signInGuestsClosed =>
      'La connexion des invités est fermée pour le moment.';

  @override
  String get signInEncrypted => 'Les appels sont chiffrés de bout en bout.';

  @override
  String get signInNameLength => 'Un nom fait de 1 à 32 caractères.';

  @override
  String get callMute => 'Couper le micro';

  @override
  String get callUnmute => 'Activer le micro';

  @override
  String talkHold(String key) {
    return 'Maintenez $key pour parler, cliquez pour couper le micro';
  }

  @override
  String get talkHoldHere =>
      'Maintenez pour parler, touchez pour couper le micro';

  @override
  String get talkTalking => 'On vous entend';

  @override
  String get callCameraOn => 'Activer la caméra';

  @override
  String get callCameraOff => 'Désactiver la caméra';

  @override
  String get callShareScreen => 'Partager l’écran';

  @override
  String get callStopSharing => 'Arrêter le partage';

  @override
  String get callLeave => 'Quitter';

  @override
  String get callServiceChannel => 'Appels';

  @override
  String get callServiceInCall => 'En appel vocal';

  @override
  String get callServiceSharing => 'Partage de votre écran';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsNicknames => 'Pseudos au lieu des noms';

  @override
  String get settingsNicknamesDetail => 'Visible uniquement pour vous';

  @override
  String get settingsSystemDefault => 'Par défaut du système';

  @override
  String get settingsDone => 'OK';

  @override
  String chatTitle(String channel) {
    return 'Chat de $channel';
  }

  @override
  String get chatVanishes => 'Les messages disparaissent 4 h après le dernier';

  @override
  String chatClearsInHours(int hours, int minutes) {
    return 'Effacé dans $hours h $minutes min si personne n’écrit';
  }

  @override
  String chatClearsInMinutes(int minutes) {
    return 'Effacé dans $minutes min si personne n’écrit';
  }

  @override
  String get chatClose => 'Fermer le chat';

  @override
  String get chatEmpty => 'Aucun message pour l’instant. Dites bonjour !';

  @override
  String get chatLoading => 'Chargement…';

  @override
  String get chatGettingKey => 'Récupération de la clé du chat…';

  @override
  String get chatSendingPicture => 'Envoi de l’image…';

  @override
  String get chatPreparingPicture => 'Préparation de l’image…';

  @override
  String get chatAddPicture => 'Ajouter une image';

  @override
  String chatMessageTo(String channel) {
    return 'Écrire dans $channel';
  }

  @override
  String get chatSend => 'Envoyer';

  @override
  String get chatLocked =>
      'Chiffré avec une clé que cet appareil n’a pas : envoyé avant qu’il ne rejoigne le chat.';

  @override
  String get chatGuest => 'invité';

  @override
  String get chatDeleteMessage => 'Supprimer le message';

  @override
  String chatMessageOptions(String name) {
    return 'Options du message de $name';
  }

  @override
  String get chatReply => 'Répondre';

  @override
  String get chatCopyText => 'Copier le texte';

  @override
  String get chatOpenLink => 'Ouvrir le lien';

  @override
  String get chatCopyLink => 'Copier le lien';

  @override
  String get chatCopied => 'Copié.';

  @override
  String get chatPictureQuoted => 'une image';

  @override
  String get chatSavePicture => 'Enregistrer l’image';

  @override
  String get chatPictureSaved => 'Image enregistrée.';

  @override
  String get chatPictureNotSaved => 'L’image n’a pas pu être enregistrée.';

  @override
  String get chatPictures => 'Images';

  @override
  String get chatInvalidMessage =>
      'Un message compte de 1 à 2000 caractères, sans caractères de contrôle.';

  @override
  String chatPictureNotSent(String reason) {
    return 'L’image n’est pas partie : $reason';
  }

  @override
  String get pictureFailed => 'L’image n’a pas chargé';

  @override
  String get pictureTooLarge => 'Cette image est trop lourde.';

  @override
  String get pictureUnreadable => 'Impossible de lire cette image.';

  @override
  String trustNewDevice(String name) {
    return '$name utilise un nouvel appareil.';
  }

  @override
  String trustMineAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveaux appareils se sont connectés à votre compte.',
      many: '$count nouveaux appareils se sont connectés à votre compte.',
      one: 'Un nouvel appareil s’est connecté à votre compte.',
    );
    return '$_temp0';
  }

  @override
  String get trustMineChanged =>
      'Attention : un appareil de votre compte est arrivé avec une autre clé.';

  @override
  String get personKeyChanged =>
      'Attention : la clé de l’appareil de cette personne a changé.';

  @override
  String get notificationOpen => 'Ouvrir';

  @override
  String get notificationChannel => 'Messages et appels';

  @override
  String notificationSummonTitle(String caller) {
    return '$caller vous appelle';
  }

  @override
  String notificationSummonBody(String channel) {
    return 'Rejoignez $channel';
  }

  @override
  String get signInErrorRefused => 'Connexion annulée.';

  @override
  String get signInErrorExpired =>
      'La connexion a pris trop de temps. Réessayez.';

  @override
  String get signInErrorBanned => 'Ce compte est banni de ce serveur.';

  @override
  String get signInErrorUnavailable =>
      'La connexion par compte n’est pas disponible pour le moment.';

  @override
  String get signInErrorFailed => 'Échec de la connexion. Réessayez.';

  @override
  String get signInErrorProviderGone =>
      'Ce mode de connexion a été désactivé sur ce serveur. Choisissez-en un autre.';

  @override
  String get signInErrorLinkedElsewhere =>
      'Cette connexion appartient déjà à un autre compte. Connectez-vous avec ce compte.';

  @override
  String get signInErrorLinkNeedsAccount =>
      'Connectez-vous d’abord, puis ajoutez un autre mode de connexion dans le client web.';

  @override
  String get signInErrorDisabled =>
      'Votre compte est désactivé chez son fournisseur de connexion. Demandez à ses responsables de le réactiver.';

  @override
  String get signInNoBrowser =>
      'Impossible d’ouvrir le navigateur pour se connecter.';

  @override
  String get signInBrowserDone =>
      'Vous êtes connecté. Vous pouvez fermer cet onglet et revenir à Wisetalk.';

  @override
  String get signInBrowserFailed =>
      'La connexion n’a pas abouti. Revenez à Wisetalk pour réessayer.';

  @override
  String get updatesNotSelfUpdating =>
      'Cette version de Wisetalk ne se met pas à jour toute seule.';

  @override
  String get updatesCannotCheck =>
      'Impossible de vérifier les mises à jour. Réessayez plus tard.';

  @override
  String updatesReady(String version) {
    return 'Wisetalk $version est prêt : redémarrez pour mettre à jour.';
  }

  @override
  String updatesAvailable(String version) {
    return 'Wisetalk $version est sorti : mettez à jour vers $version.';
  }

  @override
  String updatesLatest(String version) {
    return 'Wisetalk $version est la dernière version.';
  }

  @override
  String get voiceMutedByModerator =>
      'Un modérateur a coupé votre micro, et lui seul peut le réactiver.';

  @override
  String get voiceCameraUnavailable => 'Caméra indisponible.';

  @override
  String get voiceCannotSwitchCamera => 'Impossible de passer à cette caméra.';

  @override
  String get voiceScreenUnavailable => 'Partage d’écran indisponible.';

  @override
  String get voiceServerMuted => 'Un modérateur a coupé votre micro.';

  @override
  String voiceServerMutedBy(String by) {
    return '$by a coupé votre micro.';
  }

  @override
  String get voiceServerUnmuted =>
      'Un modérateur vous a rendu le micro. Activez-le quand vous voulez.';

  @override
  String voiceServerUnmutedBy(String by) {
    return '$by vous a rendu le micro. Activez-le quand vous voulez.';
  }

  @override
  String voiceKicked(String reason) {
    return 'Vous avez quitté le salon : $reason.';
  }

  @override
  String get voiceCannotConnect => 'Impossible de rejoindre le salon vocal.';

  @override
  String get voiceMicrophoneUnavailable =>
      'Micro indisponible : vous pouvez écouter, mais pas parler.';

  @override
  String get voiceCleaningFailed =>
      'Le nettoyage de la voix ne fonctionne pas sur cet ordinateur. Une réduction du bruit plus simple le remplace.';

  @override
  String get voiceListenOnly => 'Dans ce salon, vous pouvez seulement écouter.';

  @override
  String get videoYou => 'Vous';

  @override
  String connectionMilliseconds(int value) {
    return '$value ms';
  }

  @override
  String get connectionSignedOut => 'Votre session a été fermée.';

  @override
  String get apiUnreachable => 'Impossible de joindre le serveur.';

  @override
  String get apiUnreachableCheck =>
      'Impossible de joindre le serveur. Vérifiez l’adresse et votre connexion.';

  @override
  String get apiNotWisetalk => 'Cela ne ressemble pas à un serveur Wisetalk.';

  @override
  String apiRefused(int status) {
    return 'Le serveur a refusé ($status).';
  }

  @override
  String get desktopComment => 'Chat vocal et vidéo pour une communauté';

  @override
  String personYou(String name) {
    return '$name (vous)';
  }

  @override
  String get personAudioVideoSettings => 'Réglages audio et vidéo…';

  @override
  String personVolume(int percent) {
    return 'Volume $percent %';
  }

  @override
  String get personMuteForMe => 'Couper pour moi';

  @override
  String get personGuest => 'Invité';

  @override
  String get personUnmuteForMe => 'Réactiver pour moi';

  @override
  String get moderationServerMute => 'Couper le micro';

  @override
  String get moderationLiftServerMute => 'Rétablir le micro';

  @override
  String get moderationMove => 'Déplacer vers…';

  @override
  String moderationMoveTitle(String name) {
    return 'Déplacer $name vers';
  }

  @override
  String moderationMovedYou(String by, String channel) {
    return '$by vous a déplacé vers $channel.';
  }

  @override
  String get moderationKick => 'Expulser du salon';

  @override
  String moderationKickGuestTitle(String name) {
    return 'Expulser $name ?';
  }

  @override
  String get moderationKickGuestMessage =>
      'Un invité n’a pas de compte : pendant un jour, personne ne pourra entrer comme invité depuis son adresse. Si d’autres partagent cette adresse, dans un bureau par exemple, ils seront bloqués aussi. Seul un administrateur peut lever ce blocage avant.';

  @override
  String get personMakeServerAdmin => 'Nommer admin du serveur';

  @override
  String get personRemoveServerAdmin => 'Retirer les droits d’admin du serveur';

  @override
  String personNowAdmin(String name) {
    return '$name est maintenant admin du serveur.';
  }

  @override
  String personNowMember(String name) {
    return '$name est maintenant membre.';
  }

  @override
  String get moderationBan => 'Bannir du serveur…';

  @override
  String moderationBanTitle(String name) {
    return 'Bannir $name ?';
  }

  @override
  String moderationBanConfirm(String name) {
    return 'Bannir $name de ce serveur ? Ses sessions se terminent immédiatement.';
  }

  @override
  String get moderationBanAction => 'Bannir';

  @override
  String moderationBanned(String name) {
    return '$name a été banni.';
  }

  @override
  String get moderationBanGuest => 'Bannir l’invité pour un jour…';

  @override
  String moderationBanGuestConfirm(String name) {
    return 'Retirer $name et bloquer les invités depuis son adresse pendant un jour ?';
  }

  @override
  String moderationGuestBanned(String name) {
    return '$name est exclu ; son adresse est bloquée pendant un jour.';
  }

  @override
  String channelMakeOwner(String channel) {
    return 'Nommer propriétaire de $channel';
  }

  @override
  String channelRemoveOwner(String channel) {
    return 'Retirer comme propriétaire de $channel';
  }

  @override
  String channelNewOwner(String name, String channel) {
    return '$name est maintenant propriétaire de $channel.';
  }

  @override
  String channelNoOwner(String channel) {
    return '$channel n’a plus de propriétaire.';
  }

  @override
  String spaceMakeOwner(String space) {
    return 'Nommer propriétaire de $space';
  }

  @override
  String spaceRemoveOwner(String space) {
    return 'Retirer comme propriétaire de $space';
  }

  @override
  String spaceNewOwner(String name, String space) {
    return '$name est maintenant propriétaire de $space.';
  }

  @override
  String spaceNoOwner(String space) {
    return '$space n’a plus de propriétaire.';
  }

  @override
  String channelAudioStereo(int kbps) {
    return 'Audio jusqu’à $kbps kbit/s, stéréo';
  }

  @override
  String channelAudioMono(int kbps) {
    return 'Audio jusqu’à $kbps kbit/s, mono';
  }

  @override
  String get channelJoin => 'Rejoindre';

  @override
  String get channelOpenChat => 'Ouvrir le chat';

  @override
  String get channelOpenSettings => 'Paramètres du salon…';

  @override
  String get channelCopyLink => 'Copier le lien du salon';

  @override
  String channelLinkCopied(String channel) {
    return 'Lien vers $channel copié.';
  }

  @override
  String get channelNotOpen => 'Ce salon ne vous est pas ouvert.';

  @override
  String get linkLeaveTitle => 'Quitter cet appel ?';

  @override
  String linkLeaveMessage(String channel) {
    return 'Un lien mène ailleurs. Le suivre vous fera quitter l’appel dans $channel.';
  }

  @override
  String get inviteCopyLink => 'Copier le lien d’invitation';

  @override
  String inviteCopied(String channel) {
    return 'Lien d’invitation vers $channel copié.';
  }

  @override
  String inviteCopiedWithKey(String channel) {
    return 'Invitation vers $channel copiée. Dès que quelqu’un l’utilise, elle laisse entrer n’importe qui pendant 10 minutes ; inutilisée, elle dure un jour.';
  }

  @override
  String inviteCopiedRestricted(String channel) {
    return 'Lien d’invitation vers $channel copié. Il ne marche que pour les personnes que le salon accepte déjà.';
  }

  @override
  String get inviteCannotCreate => 'Impossible de créer une invitation.';

  @override
  String get inviteWithOptions => 'Invitation avec options…';

  @override
  String inviteOptionsTitle(String channel) {
    return 'Invitation vers $channel';
  }

  @override
  String get inviteWorks => 'Valable';

  @override
  String get inviteDay => 'Jusqu’à son utilisation';

  @override
  String get inviteDayHint =>
      'Le lien marche pendant un jour. Dès que quelqu’un l’utilise, il laisse entrer n’importe qui pendant 10 minutes, puis cesse de marcher.';

  @override
  String inviteDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '$count jour',
    );
    return '$_temp0';
  }

  @override
  String get inviteOpenHint =>
      'Jusque-là, toute personne qui a le lien peut entrer, quel que soit le nombre d’utilisations. Le client web montre les invitations d’un salon et permet de les révoquer.';

  @override
  String get inviteCustom => 'Jusqu’au moment choisi';

  @override
  String get inviteUntil => 'Jusqu’au';

  @override
  String get inviteVideo => 'Caméra et écran pour les invités';

  @override
  String get inviteOlderServer =>
      'Ce serveur ne crée que des liens d’un jour : dès que quelqu’un en utilise un, il laisse entrer n’importe qui pendant 10 minutes.';

  @override
  String inviteCopiedUntil(String channel, String when) {
    return 'Invitation vers $channel copiée. Elle laisse entrer n’importe qui jusqu’à cette date : $when.';
  }

  @override
  String inviteJoined(String channel) {
    return 'Vous avez rejoint $channel avec le micro coupé.';
  }

  @override
  String get spaceNewChannel => 'Nouveau salon dans l’espace…';

  @override
  String get spaceOpenSettings => 'Paramètres de l’espace…';

  @override
  String get spaceDelete => 'Supprimer l’espace…';

  @override
  String spaceDeleteConfirm(String space) {
    return 'Supprimer l’espace $space ? Ses salons passent au premier niveau.';
  }

  @override
  String get workspaceMoveUp => 'Monter';

  @override
  String get workspaceMoveDown => 'Descendre';

  @override
  String get workspaceCannotReorder => 'Impossible de réorganiser.';

  @override
  String channelSettingsKbps(int kbps) {
    return '$kbps kbit/s';
  }

  @override
  String channelSettingsKbpsSpeech(int kbps) {
    return '$kbps kbit/s (voix)';
  }

  @override
  String channelSettingsKbpsMusic(int kbps) {
    return '$kbps kbit/s (musique)';
  }

  @override
  String get createNewChannel => 'Nouveau salon';

  @override
  String get createNewSpace => 'Nouvel espace';

  @override
  String get createSubmit => 'Créer';

  @override
  String get createChannel => 'Salon';

  @override
  String get createSpace => 'Espace';

  @override
  String get createChannelHint =>
      'Un salon vocal que l’on rejoint, avec son propre chat.';

  @override
  String get createSpaceHint =>
      'Un dossier qui regroupe des salons dans la barre latérale.';

  @override
  String get createChannelPlaceholder => 'Équipe bleue';

  @override
  String get channelSettingsTitle => 'Réglages du salon';

  @override
  String get channelSettingsOwnerHint =>
      'Le propriétaire gère ce salon. Seuls les admins choisissent qui en est propriétaire.';

  @override
  String channelSettingsDeleteConfirm(String name) {
    return 'Supprimer $name ? Toutes les personnes présentes seront déconnectées.';
  }

  @override
  String get channelSettingsPeopleAndSound => 'Personnes et son';

  @override
  String get channelSettingsMaxPeople => 'Personnes max.';

  @override
  String get channelSettingsNoLimit => 'Sans limite';

  @override
  String get channelSettingsAudioQuality => 'Qualité audio';

  @override
  String get channelSettingsStereo => 'Stéréo';

  @override
  String get channelSettingsDelete => 'Supprimer le salon…';

  @override
  String get manageSpace => 'Espace';

  @override
  String get manageOwner => 'Propriétaire';

  @override
  String get manageAccess => 'Accès';

  @override
  String get spaceSettingsTitle => 'Réglages de l’espace';

  @override
  String get spaceSettingsOwnerHint =>
      'Le propriétaire gère l’espace et tous ses salons. Seuls les admins choisissent qui en est propriétaire.';

  @override
  String get accessAccountsOnly => 'Comptes uniquement';

  @override
  String get accessAccountsOnlyDetail =>
      'Toutes les personnes qui ont un compte, y compris les invités qui en ont un. Pour ne pas les laisser entrer, utilisez « Liste d’accès uniquement ».';

  @override
  String get accessWhitelistOnly => 'Liste d’accès uniquement';

  @override
  String get accessHidden => 'Masqué';

  @override
  String get accessHiddenDetail => 'Invisible pour qui ne peut pas entrer';

  @override
  String get accessFromSpace => 'Défini par l’espace';

  @override
  String summonsTitle(String channel) {
    return 'Appeler dans $channel';
  }

  @override
  String get summonsSummon => 'Appeler';

  @override
  String get summonsNickname => 'Pseudo';

  @override
  String get summonsNoMatch => 'Personne de correspondant ne peut venir ici.';

  @override
  String get summonsHint =>
      'La personne reçoit une notification indiquant que vous l’attendez. Une fois toutes les 5 minutes par personne.';

  @override
  String get summonsSearchFailed => 'Recherche impossible.';

  @override
  String get manageDeviceKey => 'Clé de l’appareil';

  @override
  String manageDeleteTitle(String name) {
    return 'Supprimer $name ?';
  }

  @override
  String get manageDelete => 'Supprimer';

  @override
  String get manageSave => 'Enregistrer';

  @override
  String get manageName => 'Nom';

  @override
  String get manageNone => 'Aucun';

  @override
  String get manageNobody => 'Personne';

  @override
  String get manageSomeoneElse => 'Quelqu’un d’autre';

  @override
  String get manageWhitelistInWeb =>
      'Pour l’instant, modifiez la liste d’accès dans le client web.';

  @override
  String get channelSettingsLimitHint =>
      'Quand le salon est plein, seules les personnes qui le gèrent peuvent encore entrer. De 1 à 99 personnes, ou sans limite.';

  @override
  String get spaceSettingsAccessHint =>
      'Ces limites s’appliquent à tous les salons de l’espace ; un salon peut seulement en ajouter. Pour l’instant, modifiez la liste d’accès dans le client web.';

  @override
  String get accessWhitelistOnlyListDetail =>
      'Seulement les personnes et rôles de sa liste';

  @override
  String get summonsWho => 'Qui ?';

  @override
  String get settingsPictures => 'Images';

  @override
  String get profileAddPicture => 'Ajouter une photo…';

  @override
  String get profileChangePicture => 'Changer de photo…';

  @override
  String get profileRemovePicture => 'Supprimer la photo';

  @override
  String get profileUploadFailed => 'Impossible d’envoyer la photo.';

  @override
  String get profileRemoveFailed => 'Impossible de supprimer la photo.';

  @override
  String get saveFailed => 'Impossible d’enregistrer.';

  @override
  String get settingsAudioVideo => 'Audio et vidéo';

  @override
  String get settingsMicrophone => 'Micro';

  @override
  String get settingsCamera => 'Caméra';

  @override
  String get settingsOutput => 'Sortie';

  @override
  String get settingsSpeakerphone => 'Haut-parleur';

  @override
  String get settingsSpeakerphoneDetail =>
      'Désactivé, les appels passent par l’écouteur du téléphone. Un casque connecté reste toujours prioritaire.';

  @override
  String get microphoneMode => 'Mode du micro';

  @override
  String get microphoneOpen => 'Ouvert';

  @override
  String get microphonePush => 'Appuyer pour parler';

  @override
  String get microphonePushHint =>
      'Maintenez la touche pendant que vous parlez. Elle se choisit dans Raccourcis.';

  @override
  String get microphonePushHintTouch =>
      'Maintenez le bouton du micro pendant que vous parlez. Un appui bref coupe le micro.';

  @override
  String get settingsVoiceProcessing => 'Traitement de la voix';

  @override
  String get settingsVoiceProcessingOff => 'Désactivé';

  @override
  String get settingsVoiceProcessingStandard => 'Standard';

  @override
  String get settingsVoiceProcessingIsolation => 'Isolement de la voix';

  @override
  String get settingsVoiceProcessingOffHint =>
      'Le meilleur son, mais portez un casque : sans annulation d’écho, les autres s’entendent dans vos haut-parleurs.';

  @override
  String get settingsVoiceProcessingStandardHint =>
      'Supprime le bruit de fond et l’écho.';

  @override
  String get settingsVoiceProcessingIsolationHint =>
      'Supprime le bruit et l’écho, et retient les voix proches tant que vous vous taisez. Pendant que vous parlez, on peut encore les entendre.';

  @override
  String get settingsCues => 'Sons de la chouette';

  @override
  String get settingsCuesDetail =>
      'Une chouette hulule quand quelqu’un arrive ou part, et quand il se passe quelque chose dans un jeu. Les raccourcis font un clic';

  @override
  String get settingsHowly => 'Voix de Howly';

  @override
  String get settingsHowlyDetail =>
      'La chouette qui mène les jeux. Sans la voix, ses paroles s’affichent seulement par écrit';

  @override
  String get settingsHowlyVolume => 'Volume';

  @override
  String get settingsHowlyLanguage => 'Langue';

  @override
  String get settingsHowlyFollows => 'Comme l’interface';

  @override
  String get aboutHowly =>
      'La voix de Howly est synthétique, créée avec Qwen3-TTS (Apache-2.0). Ce n’est la voix de personne.';

  @override
  String get gamesHowlyName => 'Howly';

  @override
  String get gamesHowlyOpen => 'Howly, la meneuse de jeu';

  @override
  String get gamesHowlyRepeat => 'Répéter';

  @override
  String get gamesHowlyVoice => 'Voix';

  @override
  String get settingsPingAndLoss => 'Afficher le ping et la perte';

  @override
  String get settingsPingAndLossDetail =>
      'À côté de l’icône de connexion pendant un appel';

  @override
  String get deviceTestMicrophone => 'Tester le micro';

  @override
  String get deviceTestMicrophoneDetail =>
      'Dites quelque chose, et la barre bouge';

  @override
  String get deviceTestLevel => 'Niveau du micro';

  @override
  String get deviceTestRecord => 'Enregistrer 5 secondes et écouter';

  @override
  String get deviceTestRecording => 'Enregistrement, dites quelque chose…';

  @override
  String get deviceTestPlaying => 'Lecture en cours…';

  @override
  String get deviceTestSound => 'Jouer un son de test';

  @override
  String get deviceTestCamera => 'Tester la caméra';

  @override
  String get deviceTestPreview => 'Votre caméra';

  @override
  String get deviceTestHint =>
      'Rien de ce que vous dites ou montrez ici ne quitte cet appareil, et le test s’arrête quand vous fermez les réglages.';

  @override
  String get deviceTestInCall =>
      'Quittez l’appel pour tester le micro, les haut-parleurs et la caméra.';

  @override
  String get deviceTestMicrophoneFailed =>
      'Impossible d’utiliser le micro. Vérifiez qu’il est branché et que le système l’autorise pour Wisetalk.';

  @override
  String get deviceTestListenFailed =>
      'L’enregistrement n’a pas fonctionné. Réessayez ou choisissez une autre sortie.';

  @override
  String get deviceTestSoundFailed =>
      'Le son n’a pas été joué. Choisissez une autre sortie.';

  @override
  String get deviceTestCameraFailed =>
      'Impossible d’utiliser la caméra. Vérifiez qu’elle est branchée, qu’aucune autre application ne l’utilise et que le système l’autorise pour Wisetalk.';

  @override
  String get settingsSignInMethods => 'Modes de connexion';

  @override
  String get settingsSignInMethodsHint =>
      'Ajoutez-les ou retirez-les dans le client web.';

  @override
  String get summonsHeader => 'Appels vers un salon';

  @override
  String get summonsAllow => 'Les autres peuvent m’appeler';

  @override
  String get settingsNotificationsHere => 'Notifications sur cet appareil';

  @override
  String get settingsNotificationsHint =>
      'Affichées quand Wisetalk est en arrière-plan.';

  @override
  String get settingsNotifyMessages => 'Nouveaux messages';

  @override
  String get settingsNotifyMessagesDetail =>
      'Dans le chat de votre appel et les chats que vous avez ouverts';

  @override
  String get settingsNotifySummons => 'Appels vers un salon';

  @override
  String get settingsNotifySummonsDetail =>
      'Quand quelqu’un vous appelle dans un salon';

  @override
  String get settingsStayConnected => 'Rester connecté';

  @override
  String get settingsStayConnectedDetail =>
      'Les appels arrivent même quand Wisetalk est fermé';

  @override
  String get settingsStayConnectedHint =>
      'Wisetalk garde une connexion discrète et sa propre notification. Certains téléphones l’endorment quand même : sur Samsung, retirez-le des « Applications en veille » ; sur Xiaomi, activez le démarrage automatique.';

  @override
  String get settingsStayConnectedSteps => 'Instructions pour ce téléphone';

  @override
  String get settingsKeepRunning => 'Rester actif après la fermeture';

  @override
  String get settingsKeepRunningHint =>
      'Fermer la fenêtre ne fait alors que la masquer : appels et notifications continuent. Rouvrez Wisetalk depuis la zone de notification ou la liste de vos apps.';

  @override
  String get trayOpen => 'Ouvrir Wisetalk';

  @override
  String get trayQuit => 'Quitter Wisetalk';

  @override
  String get stayConnectedTitle => 'Wisetalk est connecté';

  @override
  String stayConnectedBody(String server) {
    return 'En attente d’appels de $server';
  }

  @override
  String get stayConnectedChannel => 'Connexion maintenue';

  @override
  String get batteryTitle => 'Laisser Wisetalk connecté ?';

  @override
  String get batteryBody =>
      'Android endort les applications pour économiser la batterie, et un appel attendrait que vous ouvriez Wisetalk. Exemptez-le de l’optimisation de la batterie : il garde une seule connexion discrète, quelques kilo-octets par heure.';

  @override
  String get batteryLater => 'Plus tard';

  @override
  String get batteryContinue => 'Continuer';

  @override
  String get settingsPrivacy => 'Confidentialité';

  @override
  String get settingsCrashReports => 'Envoyer les rapports de plantage';

  @override
  String get settingsCrashReportsHint =>
      'Quand quelque chose plante dans Wisetalk, ses développeurs apprennent ce qui a planté et où dans le code. Jamais vos messages, noms, clés ni serveurs.';

  @override
  String get settingsAbout => 'À propos';

  @override
  String get settingsShortcuts => 'Raccourcis';

  @override
  String get settingsShortcutsRecording =>
      'Appuyez sur les nouvelles touches. Backspace supprime le raccourci, Esc le garde.';

  @override
  String get settingsShortcutsGlobal =>
      'Pendant un appel, ils marchent quelle que soit l’app au premier plan ; sinon, dans la fenêtre de Wisetalk. Cliquez sur l’un d’eux pour le changer.';

  @override
  String get settingsShortcutsWayland =>
      'Sous Wayland, ils ne marchent que si la fenêtre de Wisetalk est au premier plan. Cliquez sur l’un d’eux pour le changer.';

  @override
  String get settingsShortcutPressKeys => 'Appuyez sur des touches…';

  @override
  String get settingsShortcutNone => 'Aucun';

  @override
  String settingsShortcutTaken(String keys, String action) {
    return '$keys sert déjà à « $action ».';
  }

  @override
  String get settingsSystemShortcuts => 'Raccourcis dans toutes les apps';

  @override
  String get settingsSystemShortcutsHint =>
      'Pendant un appel, ils marchent quelle que soit l’app au premier plan. Votre système attribue les touches et les garde dans ses réglages.';

  @override
  String get settingsSystemShortcutsTalk =>
      'Sous GNOME, toute autre touche pressée pendant que vous maintenez la touche pour parler coupe le micro.';

  @override
  String get settingsSystemShortcutsSetUp => 'Configurer…';

  @override
  String get settingsSystemShortcutsChange =>
      'Modifier dans les réglages du système…';

  @override
  String get shortcutTalk => 'Touche pour parler';

  @override
  String get shortcutToggleMute => 'Activer ou couper le micro';

  @override
  String get shortcutToggleAway => 'Absent ou de retour';

  @override
  String get shortcutMute => 'Couper le micro';

  @override
  String get shortcutUnmute => 'Activer le micro';

  @override
  String get shortcutUnusableKey =>
      'Cette touche ne peut pas servir de raccourci.';

  @override
  String shortcutTyping(String first, String second) {
    return 'Ajoutez $first ou $second, ou utilisez F1 à F24.';
  }

  @override
  String shortcutReserved(String keys) {
    return '$keys appartient au système ou à toutes les apps.';
  }

  @override
  String get sheetDiscardTitle => 'Abandonner les modifications ?';

  @override
  String get sheetDiscardMessage =>
      'Ce que vous avez modifié ici n’est pas encore enregistré.';

  @override
  String get sheetDiscard => 'Abandonner';

  @override
  String get sheetKeepEditing => 'Continuer';

  @override
  String serversRemoveTitle(String server) {
    return 'Retirer $server ?';
  }

  @override
  String get serversRemoveMessage =>
      'Cet appareil s’en déconnecte et l’oublie. Vous pourrez l’ajouter à nouveau avec son adresse.';

  @override
  String get serversRemove => 'Retirer';

  @override
  String get serversAddressHelp =>
      'Demandez son adresse à qui gère votre communauté.';

  @override
  String get serversConnecting => 'Connexion…';

  @override
  String get serversConnect => 'Se connecter';

  @override
  String get serversWhich => 'Sur quel serveur est votre communauté ?';

  @override
  String get serversYours => 'Vos serveurs';

  @override
  String get serversAddMenu => 'Ajouter un serveur…';

  @override
  String get serversAddTitle => 'Ajouter un serveur';

  @override
  String get serversBadAddress =>
      'Saisissez l’adresse d’un serveur, comme talk.example.com.';

  @override
  String get serversTooNew =>
      'Ce serveur est plus récent que cette app. Mettez Wisetalk à jour pour le rejoindre.';

  @override
  String get serversTooOld =>
      'Ce serveur utilise une ancienne version de Wisetalk. Demandez à ses admins de le mettre à jour.';

  @override
  String serversTooOldVersion(String version) {
    return 'Ce serveur utilise une ancienne version de Wisetalk ($version). Demandez à ses admins de le mettre à jour.';
  }

  @override
  String get serversAddress => 'Adresse';

  @override
  String get serversMore => 'Plus';

  @override
  String get serversRemoveServer => 'Retirer le serveur';

  @override
  String get channelSomeChannel => 'un salon';

  @override
  String workspaceMessageTitle(String name, String channel) {
    return '$name dans $channel';
  }

  @override
  String get workspaceMessageEncrypted => 'A écrit un message chiffré.';

  @override
  String get workspaceMessagePicture => 'A envoyé une image.';

  @override
  String summonPushed(String name) {
    return '$name a reçu une notification.';
  }

  @override
  String get summonPushedSomeone => 'Notification envoyée.';

  @override
  String summonNotPushed(String name) {
    return 'Appel envoyé à $name. Ses notifications sont désactivées : seul un Wisetalk ouvert l’affichera.';
  }

  @override
  String get summonNotPushedSomeone =>
      'Appel envoyé. Les notifications de cette personne sont désactivées : seul un Wisetalk ouvert l’affichera.';

  @override
  String summonReceived(String from, String channel) {
    return '$from vous appelle dans $channel.';
  }

  @override
  String get workspaceRoleChangedOwner =>
      'Votre rôle sur le serveur est désormais : propriétaire.';

  @override
  String get workspaceRoleChangedAdmin =>
      'Votre rôle sur le serveur est désormais : admin.';

  @override
  String get workspaceRoleChangedModerator =>
      'Votre rôle sur le serveur est désormais : modérateur.';

  @override
  String get workspaceRoleChangedMember =>
      'Votre rôle sur le serveur est désormais : membre.';

  @override
  String get workspaceRoleChangedGuest =>
      'Votre rôle sur le serveur est désormais : invité.';

  @override
  String get takeOverTitle => 'Rejoindre depuis cet appareil ?';

  @override
  String takeOverSameChannel(String channel) {
    return 'Vous êtes déjà dans $channel sur un autre appareil ou onglet. Rejoindre $channel ici vous fera quitter l’appel là-bas.';
  }

  @override
  String takeOverOtherChannel(String there, String here) {
    return 'Vous êtes dans $there sur un autre appareil ou onglet. Rejoindre $here ici vous fera quitter l’appel là-bas.';
  }

  @override
  String get takeOverElsewhere =>
      'Vous êtes en appel sur un autre appareil ou onglet. Rejoindre ici vous fera quitter l’appel là-bas.';

  @override
  String get takeOverJoinHere => 'Rejoindre ici';

  @override
  String get workspaceShowChannels => 'Afficher les salons';

  @override
  String get workspaceHideChannels => 'Masquer les salons';

  @override
  String workspaceInVoice(int count) {
    return '$count en vocal';
  }

  @override
  String get workspaceCreateTitle => 'Nouveau salon ou espace';

  @override
  String get workspaceStatusConnecting => 'Connexion…';

  @override
  String get workspaceStatusOffline => 'Hors ligne…';

  @override
  String get workspaceEmptyAdmin =>
      'Aucun salon pour l’instant. Créez-en un avec le bouton +.';

  @override
  String get workspaceEmpty =>
      'Aucun salon pour l’instant. Un admin peut en ajouter.';

  @override
  String get workspaceMore => 'Plus';

  @override
  String get workspaceCheckForUpdates => 'Rechercher des mises à jour';

  @override
  String get workspaceChangeServer => 'Changer de serveur';

  @override
  String get workspaceSignOut => 'Se déconnecter';

  @override
  String get personMutedForYou => 'Coupé pour vous';

  @override
  String get awayTitle => 'Absent';

  @override
  String get awayDescription => 'Absent : micro et son coupés';

  @override
  String get handRaise => 'Lever la main';

  @override
  String get handLower => 'Baisser la main';

  @override
  String get handRaised => 'Main levée';

  @override
  String get callMutedByModerator => 'Micro coupé par un modérateur';

  @override
  String workspaceDrag(String name) {
    return 'Déplacer $name';
  }

  @override
  String get workspaceDropEndHint => 'Déposez ici pour placer en fin de liste';

  @override
  String workspaceUpdateDownloaded(String version) {
    return 'Wisetalk $version est téléchargé';
  }

  @override
  String workspaceUpdateOut(String version) {
    return 'Wisetalk $version est disponible';
  }

  @override
  String get workspaceRestartToUpdate => 'Redémarrer pour mettre à jour';

  @override
  String workspaceUpdateTo(String version) {
    return 'Mettre à jour vers $version';
  }

  @override
  String get workspaceWelcomeTitle => 'Choisissez un salon vocal';

  @override
  String get workspaceWelcomeHint => 'Cliquez sur un salon pour le rejoindre.';

  @override
  String get callJoining => 'Connexion au salon…';

  @override
  String get callWaitingForKey => 'En attente de la clé d’appel…';

  @override
  String get callEncrypted => 'Chiffré de bout en bout';

  @override
  String videoScreen(String name) {
    return '$name · écran';
  }

  @override
  String get videoSharing => 'Vous partagez votre écran';

  @override
  String videoPage(int page, int pages) {
    return 'Page $page sur $pages';
  }

  @override
  String get videoPagePrevious => 'Page précédente';

  @override
  String get videoPageNext => 'Page suivante';

  @override
  String get videoFullScreen => 'Plein écran';

  @override
  String get videoExitFullScreen => 'Quitter le plein écran';

  @override
  String get videoFloat => 'Afficher par-dessus les autres apps';

  @override
  String get videoDock => 'Revenir à Wisetalk';

  @override
  String get videoFloatByHand =>
      'Pour garder la fenêtre au-dessus des autres, faites un clic droit sur la barre de titre et activez « Toujours au premier plan ».';

  @override
  String get connectionExcellent => 'excellente';

  @override
  String get connectionGood => 'bonne';

  @override
  String get connectionPoor => 'faible';

  @override
  String get connectionLost => 'perdue';

  @override
  String get connectionChecking => 'vérification…';

  @override
  String connectionStatus(String quality) {
    return 'Connexion : $quality';
  }

  @override
  String get connectionLabel => 'Connexion';

  @override
  String connectionShort(String ping, String loss) {
    return '$ping · $loss de perte';
  }

  @override
  String connectionPingLoss(String ping, String loss) {
    return 'Ping $ping, perte $loss';
  }

  @override
  String get connectionPing => 'Ping';

  @override
  String get connectionOutgoingLoss => 'Perte sortante';

  @override
  String get connectionIncomingLoss => 'Perte entrante';

  @override
  String get connectionJitter => 'Gigue';

  @override
  String get connectionMicrophone => 'Micro';

  @override
  String get connectionNotSending => 'Aucun envoi';

  @override
  String connectionKilobits(int value) {
    return '$value kbit/s';
  }

  @override
  String get screenShareTitle => 'Partager votre écran';

  @override
  String get screenShareAction => 'Partager';

  @override
  String get screenShareBestFor => 'Idéal pour';

  @override
  String get screenShareAndroidHint =>
      'Android vous demande ensuite de partager l’écran entier ou une seule application.';

  @override
  String get screenShareWaylandHint =>
      'Votre système demande quel écran ou quelle fenêtre partager.';

  @override
  String get screenShareText => 'Texte et diapositives';

  @override
  String get screenShareTextDetail =>
      'Net et léger : quelques images par seconde.';

  @override
  String get screenShareMotion => 'Vidéos et jeux';

  @override
  String get screenShareMotionDetail =>
      'Fluide : 30 images par seconde, plus lourd des deux côtés.';

  @override
  String get screenShareSource => 'Écran ou fenêtre';

  @override
  String get screenShareSound => 'Partager le son';

  @override
  String get screenShareSoundWindow =>
      'Uniquement l’application de cette fenêtre.';

  @override
  String get screenShareSoundScreen =>
      'Tout ce que vous entendez, sans l’appel.';

  @override
  String get screenShareSoundAny =>
      'L’application d’une fenêtre ou, pour un écran, tout ce que vous entendez, sans l’appel.';

  @override
  String get screenShareSoundPhone =>
      'Tout ce que joue le téléphone, sans l’appel. Certaines applications ne le permettent pas.';

  @override
  String get screenShareListFailed =>
      'Impossible de lister les écrans et les fenêtres.';

  @override
  String get screenShareChooseTitle => 'Choisissez un écran';

  @override
  String get screenShareChooseHint =>
      'Choisissez l’écran à partager dans la fenêtre de votre système. Wisetalk le réutilise jusqu’à son redémarrage. Pour choisir à chaque fois et partager une seule fenêtre, installez le plugin PipeWire pour GStreamer.';

  @override
  String get soundStream => 'Diffuser du son…';

  @override
  String get soundStop => 'Arrêter la diffusion du son';

  @override
  String get soundEnd => 'Arrêter';

  @override
  String soundTaken(String name) {
    return '$name diffuse déjà du son.';
  }

  @override
  String get soundTitle => 'Diffuser du son';

  @override
  String get soundStart => 'Diffuser';

  @override
  String get soundPrograms => 'En cours de lecture';

  @override
  String get soundOpenPrograms => 'Programmes ouverts';

  @override
  String get soundEverything => 'Tout sauf Wisetalk';

  @override
  String get soundNothing =>
      'Aucun programme ne joue de son. Lancez-en un et il apparaîtra ici.';

  @override
  String get soundHint =>
      'Mettez un casque, sinon votre micro captera le son une seconde fois. Les autres entendent le programme au volume réglé dans celui-ci.';

  @override
  String get soundHintMac =>
      'Sur Mac, le son est diffusé en mono. Tant que votre micro est activé, il est mélangé à votre voix et les autres ne peuvent pas le baisser séparément. macOS doit autoriser Wisetalk à enregistrer l’écran.';

  @override
  String get soundName => 'Ce qui passe';

  @override
  String get soundOptional => 'Facultatif';

  @override
  String get soundScreenFirst =>
      'Votre écran est déjà partagé avec le son. Arrêtez d’abord le partage.';

  @override
  String get soundFailed => 'Impossible de diffuser le son.';

  @override
  String get soundQuit =>
      'Le programme s’est fermé, votre diffusion de son est donc terminée.';

  @override
  String get soundEnded => 'Votre diffusion de son est terminée.';

  @override
  String get soundStrip => 'Diffusion de son';

  @override
  String soundStreams(String name) {
    return '$name diffuse du son';
  }

  @override
  String get soundYours => 'Vous diffusez du son';

  @override
  String get soundMark => 'Diffuse du son';

  @override
  String get soundVolume => 'Volume de la diffusion';

  @override
  String get soundMute => 'Couper la diffusion pour moi';

  @override
  String get soundUnmute => 'Réactiver la diffusion pour moi';

  @override
  String get problemOnlyManagersStreamSound =>
      'Seules les personnes qui gèrent le salon peuvent y diffuser du son.';

  @override
  String get problemSoundTitleLength =>
      'Un titre compte 60 caractères au maximum.';

  @override
  String get problemNotSignedIn => 'Vous devez vous connecter.';

  @override
  String get problemAccountRequired => 'Connectez-vous d’abord avec un compte.';

  @override
  String get problemAccountBanned => 'Ce compte est banni.';

  @override
  String get problemSignedOutByProvider =>
      'Votre fournisseur de connexion vous a déconnecté. Reconnectez-vous.';

  @override
  String get problemServiceAccount =>
      'Ce jeton appartient à un service, pas à une personne. Connectez-vous avec votre propre compte.';

  @override
  String get problemSignInUnavailable =>
      'Le fournisseur de connexion ne répond pas. Réessayez dans une minute.';

  @override
  String get problemLastIdentity =>
      'C’est votre seul mode de connexion. Ajoutez-en un autre dans le client web avant de le retirer.';

  @override
  String get problemSignInCodeInvalid =>
      'Ce code de connexion n’est plus valide. Reconnectez-vous.';

  @override
  String get problemBrowserCheckMissing =>
      'La vérification du navigateur manque. Rechargez la page et réessayez.';

  @override
  String get problemBrowserCheckFailed =>
      'La vérification du navigateur a échoué. Rechargez la page et réessayez.';

  @override
  String get problemBrowserCheckExpired =>
      'La vérification du navigateur a expiré. Réessayez.';

  @override
  String get problemGuestSignInClosed =>
      'La connexion invité est fermée pour le moment. Connectez-vous avec un compte.';

  @override
  String get problemGuestAddressBlocked =>
      'Les invités de cette adresse sont bloqués pour un moment.';

  @override
  String get problemTooManyGuests =>
      'Trop d’invités en ce moment. Réessayez plus tard ou connectez-vous avec un compte.';

  @override
  String get problemTooManyGuestSignIns =>
      'Trop de connexions invité depuis cette adresse. Réessayez plus tard.';

  @override
  String get problemNameBelongsToAccount => 'Ce nom appartient à un compte.';

  @override
  String get problemAccountsCantBeGuests =>
      'Un compte ne peut pas se connecter en tant qu’invité.';

  @override
  String get problemNoSuchAccount => 'Ce compte n’existe pas.';

  @override
  String get problemNoSuchChannel => 'Ce salon n’existe plus.';

  @override
  String get problemNoSuchSpace => 'Cet espace n’existe plus.';

  @override
  String get problemNoSuchEmoji => 'Cet emoji n’existe pas.';

  @override
  String get problemNoSuchGuest => 'Cet invité n’est plus en ligne.';

  @override
  String get problemNoSuchPicture => 'Cette image n’existe plus.';

  @override
  String get problemNoSuchMessage => 'Ce message n’existe plus.';

  @override
  String get problemNoAvatar => 'Il n’y a pas d’avatar.';

  @override
  String get problemNotBanned => 'Ce compte n’est pas banni.';

  @override
  String get problemDisplayNameLength => 'Un nom fait de 1 à 32 caractères.';

  @override
  String get problemChannelNameLength =>
      'Un nom de salon fait de 1 à 64 caractères.';

  @override
  String get problemSpaceNameLength =>
      'Un nom d’espace fait de 1 à 64 caractères.';

  @override
  String get problemEmojiNameInvalid =>
      'Un nom d’emoji fait de 2 à 32 caractères parmi a–z, 0–9 et _.';

  @override
  String get problemIconInvalid =>
      'Une icône est un seul emoji ou un :custom_emoji:.';

  @override
  String get problemBrandingInvalid =>
      'Les noms font jusqu’à 40 caractères, le slogan jusqu’à 120, sans caractères de contrôle.';

  @override
  String get problemChannelLimitInvalid =>
      'Un salon accueille de 1 à 99 personnes, ou n’a pas de limite.';

  @override
  String get problemBitrateInvalid =>
      'Le débit audio doit être compris entre 6 et 510 kbit/s.';

  @override
  String get problemPictureType =>
      'L’image doit être au format PNG, JPEG ou WebP.';

  @override
  String get problemAvatarTooLarge => 'L’image dépasse 256 Ko.';

  @override
  String get problemEmojiTooLarge => 'L’image dépasse 128 Ko.';

  @override
  String get problemChatPictureTooLarge =>
      'Une image peut faire jusqu’à 20 Mo.';

  @override
  String get problemPictureIdTaken => 'Cette image est déjà là.';

  @override
  String get problemChatFullOfPictures =>
      'Ce chat contient trop d’images. Attendez qu’il se vide.';

  @override
  String get problemTooManyPictures =>
      'Ça fait beaucoup d’images. Patientez un peu.';

  @override
  String get problemManageNotPerRole =>
      'La gestion ne peut pas être accordée par rôle.';

  @override
  String get problemOwnersHaveEveryPermission =>
      'Les propriétaires et les admins ont toujours toutes les autorisations.';

  @override
  String get problemOneOverridePerRole => 'Une seule règle par rôle.';

  @override
  String get problemWhitelistUnknownAccount =>
      'La liste d’accès contient un compte qui n’existe pas.';

  @override
  String get problemGuestsNeverWhitelisted =>
      'Les invités ne passent jamais une liste d’accès.';

  @override
  String get problemPushSubscriptionInvalid =>
      'Le navigateur a envoyé un abonnement aux notifications invalide.';

  @override
  String get problemPushEndpointNotPublic =>
      'L’adresse des notifications doit être une adresse HTTPS publique.';

  @override
  String get problemNotAllowedInChannel =>
      'Vous ne pouvez pas faire cela dans ce salon.';

  @override
  String get problemMayNotEnter => 'Vous ne pouvez pas entrer dans ce salon.';

  @override
  String get problemTheyMayNotEnter =>
      'Cette personne ne peut pas entrer dans ce salon.';

  @override
  String get problemMayNotModerate => 'Vous ne pouvez pas modérer ce salon.';

  @override
  String get problemCantModerateYourself =>
      'Vous ne pouvez pas vous modérer vous-même.';

  @override
  String get problemModerateRank =>
      'Vous ne pouvez pas modérer quelqu’un de votre rang ou au-dessus.';

  @override
  String get problemBanRank =>
      'Vous ne pouvez pas bannir quelqu’un de votre rang ou au-dessus.';

  @override
  String get problemRoleRank =>
      'Vous ne pouvez donner que des rôles inférieurs au vôtre, et seulement aux personnes en dessous de vous.';

  @override
  String get problemOnlyAdminsManageServer =>
      'Seuls les propriétaires et admins du serveur gèrent le serveur.';

  @override
  String get problemOnlyAdminsManageBans =>
      'Seuls les propriétaires et admins du serveur gèrent les bannissements.';

  @override
  String get problemOnlyAdminsManageEmoji =>
      'Seuls les propriétaires et admins du serveur gèrent les emoji personnalisés.';

  @override
  String get problemOnlyAdminsManageSpaces =>
      'Seuls les propriétaires et admins du serveur gèrent les espaces.';

  @override
  String get problemOnlyAdminsChooseChannelOwners =>
      'Seuls les propriétaires et admins du serveur choisissent les propriétaires des salons.';

  @override
  String get problemOnlyAdminsChooseSpaceOwners =>
      'Seuls les propriétaires et admins du serveur choisissent les propriétaires des espaces.';

  @override
  String get problemOnlySpaceManagersManageSpace =>
      'Seuls les admins et le propriétaire de l’espace peuvent le gérer.';

  @override
  String get problemOnlySpaceManagersCreateChannels =>
      'Seuls les admins, et les propriétaires d’espace dans leur espace, peuvent créer des salons.';

  @override
  String get problemMoveIntoOwnSpace =>
      'Vous ne pouvez déplacer des salons que dans un espace que vous gérez.';

  @override
  String get problemOnlyModeratorsInvite =>
      'Seules les personnes qui peuvent modérer le salon envoient des invitations.';

  @override
  String get problemGuestsCantCreateChannels =>
      'Les invités ne peuvent pas créer de salons.';

  @override
  String get problemGuestsCantInvite => 'Les invités ne peuvent pas inviter.';

  @override
  String get problemGuestsCantBan => 'Les invités ne peuvent pas bannir.';

  @override
  String get problemGuestsCantGetNotifications =>
      'Les invités ne peuvent pas recevoir de notifications.';

  @override
  String get problemGuestsHaveNoAvatar => 'Les invités n’ont pas d’avatar.';

  @override
  String get problemNotYourDevice => 'Ce n’est pas votre appareil.';

  @override
  String get problemDeviceOfAnotherAccount =>
      'Cet appareil appartient à un autre compte.';

  @override
  String get problemOwnMessagesOnly =>
      'Vous ne pouvez supprimer que vos propres messages.';

  @override
  String get problemChannelFull => 'Ce salon est plein.';

  @override
  String get problemInviteUsed =>
      'Cette invitation ne marche plus. Demandez-en une nouvelle.';

  @override
  String get problemTooManyInvites =>
      'Trop d’invitations en cours. Révoquez-en quelques-unes ou attendez qu’elles expirent.';

  @override
  String get problemInviteUntilInvalid =>
      'Une invitation peut durer 30 jours au plus à partir de maintenant.';

  @override
  String get problemNoSuchInvite => 'Cette invitation n’existe plus.';

  @override
  String get problemInviteRevoked =>
      'L’invitation avec laquelle vous êtes entré a été révoquée.';

  @override
  String get problemJoinChannelFirst => 'Rejoignez d’abord le salon.';

  @override
  String get problemNotInVoice => 'Vous n’êtes pas dans un salon vocal.';

  @override
  String get problemNotInThatChannel => 'Vous n’êtes pas dans ce salon.';

  @override
  String get problemPersonNotInYourChannel =>
      'Cette personne n’est pas dans votre salon.';

  @override
  String get problemPersonNotInCall =>
      'Cette personne n’est pas dans l’appel de ce salon.';

  @override
  String get problemMoveUnsupported =>
      'L’application de cette personne ne permet pas de la déplacer : il faut d’abord la mettre à jour.';

  @override
  String get problemDeviceNotInChannel =>
      'Cet appareil n’est pas dans le salon.';

  @override
  String get problemDeviceNotOnline =>
      'Cet appareil n’est pas en ligne ou ne peut pas entrer.';

  @override
  String get problemVoiceNotConfigured =>
      'La voix n’est pas configurée sur ce serveur.';

  @override
  String get problemSummonNeedsAccount =>
      'Connectez-vous avec un compte pour appeler quelqu’un.';

  @override
  String get problemCantSummonYourself =>
      'Vous ne pouvez pas vous appeler vous-même.';

  @override
  String get problemAlreadyHere => 'Cette personne est déjà là.';

  @override
  String get problemSummonsOff => 'Cette personne a désactivé les appels.';

  @override
  String get problemSummonedRecently =>
      'Vous avez appelé cette personne il y a moins de 5 minutes.';

  @override
  String get problemMessageLength => 'Un message fait de 1 à 2000 caractères.';

  @override
  String get problemUploadPictureFirst => 'L’image n’a pas été envoyée.';

  @override
  String get problemPictureNotAccepted => 'Ce chat n’accepte pas cette image.';

  @override
  String get problemChatHasNoKey => 'Ce chat n’a pas encore de clé.';

  @override
  String get problemNobodyHasChatKey =>
      'Personne en ligne n’a la clé de ce chat.';

  @override
  String get problemNotCurrentChatKey =>
      'Ce n’est pas la clé actuelle du chat.';

  @override
  String get problemChatKeyChanged => 'La clé du chat a changé. Réessayez.';

  @override
  String get problemEnvelopesForAnotherKey =>
      'Les clés ont été scellées pour une autre clé de chat.';

  @override
  String get problemSealForYourself => 'Scellez aussi la clé pour vous-même.';

  @override
  String get problemSealDeviceCount =>
      'Une clé est scellée pour 1 à 1000 appareils.';

  @override
  String get problemNoLongerAllowed => 'Vous n’avez plus accès à ce salon.';

  @override
  String get problemJoinedElsewhere =>
      'Vous avez rejoint depuis un autre appareil.';

  @override
  String problemKickedBy(String by) {
    return '$by vous a fait sortir du salon.';
  }

  @override
  String problemGuestRemovedBy(String by) {
    return '$by vous a fait sortir. Les invités de votre adresse sont bloqués pendant un jour.';
  }

  @override
  String get problemBannedFromServer => 'Votre compte est banni de ce serveur.';

  @override
  String get problemGuestSignInClosedByAdmin =>
      'Un admin a fermé la connexion invité.';

  @override
  String get problemHelloFirst =>
      'La connexion n’était pas prête. Rechargez la page.';

  @override
  String get problemUnreadableCommand =>
      'Le serveur n’a pas compris la demande. Rechargez la page.';

  @override
  String get problemUnsupportedProtocol =>
      'Cette version de Wisetalk est trop ancienne pour le serveur. Rechargez la page.';

  @override
  String get problemSlowDown => 'Ralentissez un peu.';

  @override
  String get problemTooManyCommands =>
      'Trop d’actions à la fois. Ralentissez un peu.';

  @override
  String get problemGone => 'Ça n’existe plus.';

  @override
  String get problemInternal => 'Un problème est survenu sur le serveur.';

  @override
  String get problemTooLarge => 'C’est trop volumineux pour être envoyé.';

  @override
  String get problemUnavailable =>
      'Le serveur ne répond pas. Réessayez dans une minute.';

  @override
  String get secretsUnavailable =>
      'Wisetalk ne peut pas ouvrir le stockage des mots de passe de votre système, où sont conservés vos serveurs et vos clés. Déverrouillez-le ou redémarrez votre appareil, puis réessayez.';

  @override
  String get signOutFailed =>
      'Vous êtes toujours connecté ici. Wisetalk ne peut ni joindre le serveur ni ouvrir le stockage des mots de passe de votre système. Vérifiez votre connexion ou déverrouillez le stockage, puis réessayez.';

  @override
  String get gamesSpy => 'L’Espion';

  @override
  String get gamesSpyAbout =>
      'Tout le monde a le même mot, sauf l’espion, qui bluffe et cherche à faire condamner un innocent.';

  @override
  String get gamesMafia => 'Mafia';

  @override
  String get gamesMafiaAbout =>
      'La nuit, la mafia choisit une victime. Le jour, tout le monde discute et vote pour trouver la mafia.';

  @override
  String get gamesWhoAmI => 'Qui suis-je ?';

  @override
  String get gamesWhoAmIAbout =>
      'Vous voyez le personnage de chacun sauf le vôtre, et le trouvez en posant des questions fermées.';

  @override
  String get gamesStart => 'Lancer un jeu…';

  @override
  String get gamesEnd => 'Arrêter le jeu';

  @override
  String get gamesEndTitle => 'Arrêter le jeu ?';

  @override
  String get gamesEndMessage =>
      'La manche s’arrête là pour tout le monde, sans gagnant.';

  @override
  String gamesPlayedHere(String game) {
    return 'Jeu en cours : $game';
  }

  @override
  String get gamesHushed => 'Le jeu garde votre micro coupé pour l’instant';

  @override
  String gamesTable(String game) {
    return 'Table : $game';
  }

  @override
  String gamesRound(int count) {
    return 'Manche $count';
  }

  @override
  String get gamesWatching =>
      'Vous regardez. Les cartes restent secrètes jusqu’à la fin de la manche ; vous pourrez ensuite vous asseoir.';

  @override
  String gamesTimeLeft(String time) {
    return 'Temps restant : $time';
  }

  @override
  String get gamesTenSeconds => 'Plus que dix secondes';

  @override
  String gamesVotedBy(String names) {
    return 'Votes de $names';
  }

  @override
  String get gamesCardYours => 'Votre carte';

  @override
  String get gamesCardPeek =>
      'Maintenez pour jeter un œil, touchez pour retourner';

  @override
  String get gamesCardCover => 'Touchez pour la recouvrir';

  @override
  String get gamesCardSharing =>
      'Vous partagez votre écran : votre carte peut être visible';

  @override
  String get gamesSeatYou => 'Vous';

  @override
  String get gamesSeatSeated => 'À table';

  @override
  String get gamesSeatWatching => 'Regarde';

  @override
  String get gamesSeatDropped =>
      'Connexion perdue, la place est gardée une minute';

  @override
  String get gamesSeatGone => 'A quitté le jeu';

  @override
  String get gamesLobbyReady =>
      'Assez de joueurs. Commencez quand vous voulez.';

  @override
  String get gamesLobbyWait => 'En attente du début.';

  @override
  String get gamesLobbyStart => 'Commencer';

  @override
  String get gamesLobbySitDown => 'S’asseoir';

  @override
  String get gamesLobbyGetUp => 'Se lever';

  @override
  String get gamesLobbySitHere => 'S’asseoir ici';

  @override
  String get gamesLobbyFree => 'Libre';

  @override
  String get gamesLobbyFull => 'La table est complète.';

  @override
  String get gamesLobbyChange => 'Modifier…';

  @override
  String get gamesFactsCommissioner => 'Avec un commissaire';

  @override
  String get gamesFactsDoctor => 'Avec un médecin';

  @override
  String gamesFactsNight(String time) {
    return 'La nuit dure $time';
  }

  @override
  String get gamesFactsHush => 'Micros coupés la nuit';

  @override
  String get gamesFactsDealPlayers =>
      'Chacun choisit un personnage pour un autre';

  @override
  String get gamesFactsDealRandom => 'Personnages tirés au sort';

  @override
  String gamesFactsTurn(String time) {
    return '$time par question';
  }

  @override
  String get gamesFactsNoLimit => 'Questions sans limite de temps';

  @override
  String get gamesPresetEverywhere => 'Toutes les langues';

  @override
  String get gamesLaunchTitle => 'Lancer un jeu';

  @override
  String get gamesLaunchChangeTitle => 'Modifier le jeu';

  @override
  String get gamesLaunchWhich => 'Jeu';

  @override
  String gamesLaunchPlayers(int min, int max) {
    return 'De $min à $max joueurs';
  }

  @override
  String gamesLaunchMinutes(int min, int max) {
    return 'De $min à $max minutes';
  }

  @override
  String get gamesLaunchPreset => 'Préréglage';

  @override
  String get gamesLaunchSearch => 'Rechercher';

  @override
  String get gamesLaunchNoMatch => 'Aucun résultat.';

  @override
  String get gamesLaunchNoPresets =>
      'Aucun préréglage actif pour ce jeu. Un admin peut en ajouter.';

  @override
  String get gamesLaunchLoadFailed => 'Impossible de charger les préréglages.';

  @override
  String get gamesLaunchSettings => 'Réglages';

  @override
  String get gamesLaunchOpen => 'Ouvrir la table';

  @override
  String get gamesLaunchChange => 'Modifier';

  @override
  String get gamesSetupByPlayers => 'Selon le nombre de joueurs';

  @override
  String get gamesSetupMinutes => 'Temps pour tous les indices';

  @override
  String get gamesSetupSpies => 'Espions';

  @override
  String get gamesSetupSpiesDetail => 'Deux seulement à partir de 7 joueurs';

  @override
  String get gamesSetupMafia => 'Mafieux';

  @override
  String get gamesSetupCommissioner => 'Commissaire';

  @override
  String get gamesSetupCommissionerDetail =>
      'Enquête sur une personne chaque nuit';

  @override
  String get gamesSetupDoctor => 'Médecin';

  @override
  String get gamesSetupDoctorDetail => 'Protège une personne chaque nuit';

  @override
  String get gamesSetupWith => 'Oui';

  @override
  String get gamesSetupWithout => 'Non';

  @override
  String get gamesSetupNight => 'Nuit';

  @override
  String get gamesSetupDay => 'Jour';

  @override
  String get gamesSetupVote => 'Vote';

  @override
  String get gamesSetupHush => 'Couper les micros';

  @override
  String get gamesSetupHushDetail =>
      'La nuit pour tous, et jusqu’à la fin pour les éliminés';

  @override
  String get gamesSetupDeal => 'Qui choisit les personnages';

  @override
  String get gamesSetupDealPlayers => 'Les joueurs, les uns pour les autres';

  @override
  String get gamesSetupDealRandom => 'Le hasard';

  @override
  String get gamesSetupOwnWords => 'Personnages libres';

  @override
  String get gamesSetupOwnWordsDetail =>
      'On peut écrire n’importe qui, même hors du préréglage';

  @override
  String get gamesSetupTurn => 'Temps par question';

  @override
  String get gamesSetupNoLimit => 'Sans limite';

  @override
  String get gamesMenuTitle => 'Options du jeu';

  @override
  String get gamesMenuChange => 'Modifier le jeu…';

  @override
  String get gamesMenuLeave => 'Quitter le jeu';

  @override
  String get gamesMenuRemove => 'Retirer un joueur';

  @override
  String get gamesResultsWinners => 'Gagnants';

  @override
  String get gamesResultsAgain => 'Rejouer';

  @override
  String get gamesResultsWait =>
      'La personne qui mène le jeu peut lancer une autre manche.';

  @override
  String get gamesRulesOpen => 'Règles du jeu';

  @override
  String gamesRulesTitle(String game) {
    return 'Règles : $game';
  }

  @override
  String get gamesRulesSpy1 =>
      'Votez pour un thème. Tout le monde reçoit alors une carte avec le même mot de ce thème ; seule celle de l’espion n’en porte pas. À plusieurs, il y a deux espions, qui ne se connaissent pas.';

  @override
  String get gamesRulesSpy2 =>
      'À tour de rôle, donnez à voix haute un indice sur le mot sans le dire. Trop vague, on vous prend pour l’espion ; trop clair, l’espion devine le mot.';

  @override
  String get gamesRulesSpy3 =>
      'Quand tout le monde a donné un indice, vous pouvez accuser quelqu’un, une fois par manche. Le temps s’arrête et les autres votent. Tous doivent être d’accord ; avec deux espions, une voix contre est permise. Si vous condamnez un innocent, l’espion gagne.';

  @override
  String get gamesRulesSpy4 =>
      'L’espion peut aussi dire le mot à tout moment : juste, il gagne ; faux, il perd. À la fin du temps, un dernier vote a lieu. S’il manque l’espion, celui-ci gagne.';

  @override
  String get gamesRulesMafia1 =>
      'Chacun reçoit un rôle secret. Les mafieux se connaissent. Les civils ne connaissent que le leur.';

  @override
  String get gamesRulesMafia2 =>
      'La nuit, la mafia choisit une victime, le commissaire enquête sur quelqu’un et le médecin protège quelqu’un. Les civils touchent aussi un suspect, pour que personne ne se trahisse. La première nuit, personne ne meurt.';

  @override
  String get gamesRulesMafia3 =>
      'Le jour, tout le monde discute, puis vote pour désigner qui doit partir. En cas d’égalité, on revote une fois. Si l’égalité persiste, personne ne part. Qui part décide de montrer ou non sa carte.';

  @override
  String get gamesRulesMafia4 =>
      'La ville gagne quand il ne reste aucun mafieux. La mafia gagne dès qu’elle est aussi nombreuse que tous les autres.';

  @override
  String get gamesRulesWhoAmI1 =>
      'Chacun porte un papier avec un personnage. Vous voyez tous les papiers sauf le vôtre.';

  @override
  String get gamesRulesWhoAmI2 =>
      'À votre tour, posez à voix haute une question à laquelle on répond par oui ou non. Les autres touchent leur réponse. Tant que la majorité ne dit pas non, vous continuez.';

  @override
  String get gamesRulesWhoAmI3 =>
      'Quand vous pensez savoir, tentez votre chance. Si c’est juste, vous voyez votre papier et prenez votre place au classement. Sinon, le tour passe.';

  @override
  String get gamesRulesWhoAmI4 =>
      'Le premier à trouver gagne la manche. Le dernier a encore trois questions avant que tous les papiers soient dévoilés.';

  @override
  String gamesCharacters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnages',
      one: '$count personnage',
    );
    return '$_temp0';
  }

  @override
  String gamesLobbyMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il manque $count joueurs.',
      one: 'Il manque un joueur.',
    );
    return '$_temp0';
  }

  @override
  String gamesLobbySeated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count à table',
      one: '$count à table',
    );
    return '$_temp0';
  }

  @override
  String gamesFactsSpies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count espions',
      one: 'Un espion',
    );
    return '$_temp0';
  }

  @override
  String gamesFactsMafia(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mafieux',
      one: 'Un mafieux',
    );
    return '$_temp0';
  }

  @override
  String gamesSeatWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count manches gagnées',
      one: '$count manche gagnée',
    );
    return '$_temp0';
  }

  @override
  String get problemGameTextInvalid =>
      'Écrivez une seule ligne de 60 caractères au plus.';

  @override
  String get gamesNewer =>
      'Ce jeu est plus récent que votre application. Mettez-la à jour pour y jouer.';

  @override
  String get problemNoSuchPreset => 'Ce préréglage n’est plus sur le serveur.';

  @override
  String get problemPresetBuiltIn =>
      'Ce préréglage est intégré au serveur : on peut seulement le désactiver.';

  @override
  String problemPresetInvalid(String path, String detail) {
    return 'Le préréglage ne convient pas : $path $detail';
  }

  @override
  String get problemTooManyPresets =>
      'Ce serveur a atteint son nombre maximal de préréglages. Supprimez-en un d’abord.';

  @override
  String get problemOnlyManagersRunGames =>
      'Seules les personnes qui gèrent le salon peuvent y mener des jeux.';

  @override
  String get problemGameOff => 'Ce jeu est désactivé sur ce serveur.';

  @override
  String get problemNoGame => 'Aucun jeu n’est en cours dans ce salon.';

  @override
  String get problemGameAlreadyOpen =>
      'Un jeu est déjà en cours dans ce salon.';

  @override
  String get problemGameSetupInvalid =>
      'Ces réglages ne conviennent pas au jeu.';

  @override
  String problemGameNeedsPlayers(int min) {
    return 'Il manque encore des joueurs. Il en faut au moins $min.';
  }

  @override
  String problemGameFull(int max) {
    return 'La table est complète. Ce jeu se joue à $max au plus.';
  }

  @override
  String get problemNotAPlayer =>
      'Vous regardez cette partie, vous n’y jouez pas.';

  @override
  String get problemNotNow => 'Ce n’est pas possible à ce moment du jeu.';

  @override
  String gamesMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      many: '$count minutes',
      one: '$count minute',
    );
    return '$_temp0';
  }

  @override
  String gamesSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count secondes',
      many: '$count secondes',
      one: '$count seconde',
    );
    return '$_temp0';
  }

  @override
  String gamesFactsHints(String time) {
    return 'Indices : $time';
  }

  @override
  String gamesFactsHint(String time) {
    return '$time par indice';
  }

  @override
  String get gamesFactsWords => 'Tout le monde voit la liste des mots';

  @override
  String get gamesLaunchThemeVote =>
      'Les joueurs votent pour le thème à la table.';

  @override
  String get gamesSetupHint => 'Temps par indice';

  @override
  String get gamesSetupWords => 'Montrer tous les mots';

  @override
  String get gamesSetupWordsDetail =>
      'Tout le monde voit la liste du thème. Plus facile pour l’espion';

  @override
  String get gamesSpyDossier => 'Votre dossier';

  @override
  String gamesSpyTheme(String theme) {
    return 'Thème : $theme';
  }

  @override
  String get gamesSpyCardSpy => 'Vous êtes l’espion';

  @override
  String get gamesSpyCardSpyHint =>
      'À votre tour, dites quelque chose de vague sur le thème. Faites condamner un innocent ou devinez le mot.';

  @override
  String gamesSpyCardSaid(String word) {
    return 'Votre mot : $word.';
  }

  @override
  String get gamesSpyTurnYours => 'À vous : donnez un indice';

  @override
  String get gamesSpyTurnHow =>
      'Donnez un indice à voix haute sans dire le mot. Pas de mot ? Bluffez.';

  @override
  String gamesSpyTurnOther(String name) {
    return '$name donne un indice';
  }

  @override
  String gamesSpyTurnNext(String name) {
    return 'Ensuite : $name';
  }

  @override
  String get gamesSpyTurnYouNext =>
      'Ensuite, c’est à vous. Préparez un indice.';

  @override
  String get gamesSpyTurnSaid => 'C’est dit';

  @override
  String get gamesSpyTurnPass => 'Passer au suivant';

  @override
  String get gamesSpyNotesTitle => 'Qui a dit quoi';

  @override
  String get gamesSpyNotesPrivate => 'Vous seul voyez vos notes.';

  @override
  String gamesSpyNotesOf(String name) {
    return 'Votre note sur $name';
  }

  @override
  String get gamesSpyNotesPlaceholder => 'Quel indice ?';

  @override
  String get gamesSpyWordsTitle => 'Les mots du thème';

  @override
  String get gamesSpyWordsHint =>
      'Touchez un mot pour le barrer. Vous seul voyez ces marques.';

  @override
  String get gamesSpyThemesTitle => 'Votez pour un thème';

  @override
  String get gamesSpyThemesHint =>
      'Touchez celui que vous voulez. Vous pouvez changer d’avis jusqu’au début.';

  @override
  String get gamesSpyThemesSit => 'Ceux qui sont assis à la table votent.';

  @override
  String get gamesSpyThemesDefault => 'par défaut';

  @override
  String get gamesSpyThemesNone => 'Joué si personne ne vote';

  @override
  String get gamesSpyThemesLeads => 'En tête du vote';

  @override
  String gamesSpyThemesLeader(String theme) {
    return '$theme est en tête.';
  }

  @override
  String get gamesSpyThemesTie => 'Égalité : le hasard décidera';

  @override
  String get gamesSpyAccuseOpen => 'Accuser…';

  @override
  String get gamesSpyAccuseEarly =>
      'Vous pourrez accuser quand tout le monde aura donné un indice.';

  @override
  String get gamesSpyAccuseOnce =>
      'Vous pouvez accuser quelqu’un une fois par manche.';

  @override
  String get gamesSpyAccuseUsed =>
      'Vous avez déjà porté votre accusation dans cette manche.';

  @override
  String get gamesSpyAccuseTitle => 'Qui accusez-vous ?';

  @override
  String get gamesSpyAccuseDetail =>
      'Touchez une personne. Le chrono s’arrête et les autres votent.';

  @override
  String gamesSpyAccusationTitle(String suspect) {
    return '$suspect : espion ou pas ?';
  }

  @override
  String gamesSpyAccusationBy(String by) {
    return 'C’est $by qui accuse.';
  }

  @override
  String get gamesSpyAccusationAll => 'Tout le monde doit être d’accord.';

  @override
  String get gamesSpyAccusationButOne => 'Une personne peut être contre.';

  @override
  String gamesSpyAccusationYou(String by) {
    return '$by vous accuse';
  }

  @override
  String get gamesSpyAccusationDefend =>
      'Défendez-vous à voix haute pendant que les autres votent.';

  @override
  String gamesSpyAccusationYours(String suspect) {
    return 'Vous accusez $suspect';
  }

  @override
  String get gamesSpyAccusationConvince =>
      'Votre voix est comptée. Convainquez les autres.';

  @override
  String gamesSpyAccusationStopped(String time) {
    return 'Le temps est arrêté, il reste $time';
  }

  @override
  String get gamesSpyAccusationChoice => 'Votre vote';

  @override
  String get gamesSpyAccusationYes => 'Oui, espion';

  @override
  String get gamesSpyAccusationNo => 'Non';

  @override
  String gamesSpyAccusationFailed(String suspect) {
    return 'Pas assez de voix contre $suspect. Les indices reprennent.';
  }

  @override
  String get gamesSpyGuessOpen => 'Dire le mot…';

  @override
  String get gamesSpyVotesTitle => 'Qui a voté';

  @override
  String get gamesSpyVotesIn => 'A voté';

  @override
  String get gamesSpyVotesWaiting => 'N’a pas encore voté';

  @override
  String get gamesSpyLastTap =>
      'Touchez une photo. Le plus de voix désigne le coupable ; à égalité, l’espion s’échappe.';

  @override
  String get gamesSpyLastVoted =>
      'Votre vote est enregistré. Vous pouvez le changer tant que tout le monde n’a pas voté.';

  @override
  String get gamesSpyLastWatch =>
      'Chacun désigne un suspect. Le plus de voix l’emporte ; à égalité, l’espion s’échappe.';

  @override
  String get gamesSpyGuessTitle => 'Dire le mot';

  @override
  String get gamesSpyGuessLabel => 'Le mot';

  @override
  String get gamesSpyGuessSpy =>
      'La manche s’arrête là. Si c’est juste, l’espion gagne ; sinon, tous les autres gagnent.';

  @override
  String get gamesSpyGuessOthers =>
      'Seul l’espion peut le faire ; pour vous, rien ne se passe. Tout le monde a ce bouton, pour qu’aucun écran ne trahisse l’espion.';

  @override
  String get gamesSpyGuessAction => 'Dire';

  @override
  String gamesSpyJudgeTitle(String name) {
    return '$name est l’espion. Est-ce que ça compte ?';
  }

  @override
  String get gamesSpyJudgeDetail =>
      'Comparez la réponse avec le mot de votre carte. Seules comptent les voix de ceux qui ont le mot.';

  @override
  String get gamesSpyJudgeWatch =>
      'Les joueurs comparent la réponse avec le mot.';

  @override
  String get gamesSpyJudgeMine => 'Les autres décident';

  @override
  String get gamesSpyJudgeMineDetail =>
      'Ils votent pour dire si vous avez trouvé le mot.';

  @override
  String get gamesSpyJudgeYes => 'Ça compte';

  @override
  String get gamesSpyJudgeNo => 'Ça ne compte pas';

  @override
  String get gamesSpyTagAccuse => 'Accuser';

  @override
  String get gamesSpyTagVote => 'Voter';

  @override
  String get gamesSpyTagSuspect => 'En cause';

  @override
  String get gamesSpyTagSpy => 'Espion';

  @override
  String get gamesSpyEndCaught => 'L’espion est démasqué';

  @override
  String get gamesSpyEndCalledOff => 'La manche est annulée';

  @override
  String gamesSpyEndConvicted(String player) {
    return 'Les votes ont vu juste : $player.';
  }

  @override
  String gamesSpyEndInnocent(String player) {
    return 'Les votes ont désigné $player, qui n’était pas un espion.';
  }

  @override
  String gamesSpyEndGuessed(String player, String guess) {
    return '$player a trouvé le mot : $guess.';
  }

  @override
  String gamesSpyEndWrong(String player, String guess) {
    return '$player a dit le mauvais mot : $guess.';
  }

  @override
  String get gamesSpyEndNoVerdict => 'Le dernier vote n’a désigné personne.';

  @override
  String get gamesSpyEndTooFew =>
      'L’espion est parti ou il reste trop peu de joueurs. Personne ne gagne.';

  @override
  String get gamesSpyEndWord => 'Le mot';

  @override
  String get gamesSpyStampSolved => 'Résolu';

  @override
  String get gamesSpyStampUnsolved => 'Non résolu';

  @override
  String get gamesSpyStampCalledOff => 'Annulé';

  @override
  String get gamesSpySealed => 'Dossier scellé';

  @override
  String get gamesSkipVote => 'Passer au vote';

  @override
  String get gamesSkipNight => 'Faire tomber la nuit';

  @override
  String get gamesSkipWord => 'Clore le dernier mot';

  @override
  String get gamesSkipQuestions => 'Passer aux questions';

  @override
  String get gamesSkipQuestion => 'Clore cette question';

  @override
  String get gamesSkipTitle => 'Continuer maintenant ?';

  @override
  String get gamesSkipMessage =>
      'Cela s’arrête tout de suite pour tout le monde, quel que soit le temps restant.';

  @override
  String get gamesSetupTheme => 'Thème si personne ne vote';

  @override
  String get gamesSpyUntilVote => 'avant le dernier vote';

  @override
  String gamesWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mots',
      one: '$count mot',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyAmong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count espions parmi vous',
      one: 'Un espion parmi vous',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyLastTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Temps écoulé. Qui est un espion ?',
      one: 'Temps écoulé. Qui est l’espion ?',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyEndAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les espions gagnent',
      one: 'L’espion gagne',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyEndSpies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les espions',
      one: 'L’espion',
    );
    return '$_temp0';
  }

  @override
  String get gamesMafiaRoleCivilian => 'Civil';

  @override
  String get gamesMafiaRoleMafia => 'Mafia';

  @override
  String get gamesMafiaRoleCommissioner => 'Commissaire';

  @override
  String get gamesMafiaRoleDoctor => 'Médecin';

  @override
  String gamesMafiaRoleIs(String role) {
    return 'Rôle : $role';
  }

  @override
  String get gamesMafiaRoleSecret => 'Le rôle reste secret jusqu’à la fin.';

  @override
  String get gamesMafiaAboutCivilian =>
      'Le jour, démasquez la mafia et votez contre elle.';

  @override
  String get gamesMafiaAboutMafia =>
      'La nuit, choisissez la victime. Le jour, faites-vous passer pour un civil.';

  @override
  String get gamesMafiaAboutCommissioner =>
      'Enquêtez sur une personne chaque nuit. Les réponses sont dans votre carnet.';

  @override
  String get gamesMafiaAboutDoctor =>
      'Protégez une personne chaque nuit, ou vous-même. Jamais la même deux fois de suite.';

  @override
  String get gamesMafiaCardsTitle => 'Les cartes sont distribuées';

  @override
  String get gamesMafiaCardsDetail =>
      'Regardez la vôtre sans que personne la voie. La nuit tombe quand tout le monde est prêt.';

  @override
  String get gamesMafiaCardsWatch =>
      'Tout le monde regarde sa carte. La nuit tombe quand ils sont prêts.';

  @override
  String get gamesMafiaCardsReady => 'C’est bon';

  @override
  String get gamesMafiaCardsDeck => 'Dans cette manche';

  @override
  String get gamesMafiaReady => 'Prêt';

  @override
  String get gamesMafiaWaiting => 'On attend les autres.';

  @override
  String gamesMafiaNightTitle(int day) {
    return 'Nuit $day';
  }

  @override
  String get gamesMafiaNightAsleep =>
      'La ville dort. Le matin se lèvera quand la bougie sera consumée.';

  @override
  String get gamesMafiaNightMafia => 'Qui la ville perd-elle cette nuit ?';

  @override
  String get gamesMafiaNightMafiaTeam =>
      'Qui la ville perd-elle cette nuit ? Vous voyez vos marques entre vous, et la majorité décide.';

  @override
  String get gamesMafiaNightCommissioner =>
      'Sur qui enquêtez-vous cette nuit ? Au matin, la réponse sera dans votre carnet.';

  @override
  String get gamesMafiaNightDoctor => 'Qui protégez-vous cette nuit ?';

  @override
  String get gamesMafiaNightCivilian =>
      'Qui soupçonnez-vous ? Cela ne change rien, mais couvre ceux qui sont à l’œuvre.';

  @override
  String gamesMafiaNightMeetTeam(String names) {
    return 'Vous êtes complices : $names. La première nuit, personne ne tombe. Marquez quelqu’un pour vous entendre.';
  }

  @override
  String get gamesMafiaNightMeetAlone =>
      'Vous êtes seul dans la mafia. La première nuit, personne ne tombe. Marquez n’importe qui.';

  @override
  String get gamesMafiaNightMeetDoctor =>
      'La première nuit, personne n’est en danger. Touchez n’importe qui pour ne pas vous trahir.';

  @override
  String get gamesMafiaNightPrivate =>
      'Vous partagez votre écran : votre tâche est écrite sur votre carte. Retournez-la quand personne ne regarde.';

  @override
  String get gamesMafiaChange =>
      'Vous pouvez changer votre choix jusqu’à la fin du temps.';

  @override
  String get gamesMafiaTagTeam => 'Avec vous';

  @override
  String get gamesMafiaTagLastNight => 'Nuit dernière';

  @override
  String get gamesMafiaDayWaking => 'La ville se réveille';

  @override
  String gamesMafiaDayTitle(int day) {
    return 'Jour $day';
  }

  @override
  String get gamesMafiaDayTalk =>
      'Discutez. Le vote commence dès qu’assez de monde est prêt.';

  @override
  String get gamesMafiaDayCheck =>
      'Vos enquêtes sont dans votre carnet. Retournez votre carte pour les lire.';

  @override
  String get gamesMafiaDayReady => 'Prêt à voter';

  @override
  String gamesMafiaDayCount(int count, int needed) {
    return 'Prêts : $count sur $needed nécessaires';
  }

  @override
  String get gamesMafiaPaperName => 'Le Journal du matin';

  @override
  String gamesMafiaPaperKilled(String name) {
    return '$name ne s’est pas réveillé';
  }

  @override
  String get gamesMafiaPaperYou => 'Vous ne vous êtes pas réveillé';

  @override
  String get gamesMafiaPaperQuiet => 'Tout le monde s’est réveillé';

  @override
  String get gamesMafiaPaperQuietWhy =>
      'Personne n’a été tué. Le journal ne dit pas pourquoi.';

  @override
  String get gamesMafiaPaperFirst =>
      'La mafia s’est réunie. Dès la nuit prochaine, personne n’est à l’abri.';

  @override
  String get gamesMafiaVoteTitle => 'Qui quitte la ville ?';

  @override
  String get gamesMafiaVoteDetail =>
      'Les votes restent cachés jusqu’au dépouillement.';

  @override
  String get gamesMafiaVoteAgain => 'Égalité. On revote';

  @override
  String gamesMafiaVoteAmong(String names) {
    return 'Seulement entre $names. Si l’égalité persiste, personne ne part.';
  }

  @override
  String get gamesMafiaVoteNobody => 'Personne';

  @override
  String get gamesMafiaVoteVoted => 'A voté';

  @override
  String gamesMafiaVoteCount(int count, int all) {
    return 'Votes : $count sur $all';
  }

  @override
  String get gamesMafiaVerdictCounting => 'Dépouillement en cours';

  @override
  String get gamesMafiaVerdictOpen => 'Un bulletin après l’autre.';

  @override
  String gamesMafiaVerdictOut(String name) {
    return '$name quitte la ville';
  }

  @override
  String get gamesMafiaVerdictYou => 'Vous quittez la ville';

  @override
  String get gamesMafiaVerdictWord =>
      'Le dernier mot lui revient. Laissez-lui la parole.';

  @override
  String get gamesMafiaVerdictYourWord =>
      'Le dernier mot est à vous. Dites-le avant que la bougie s’éteigne.';

  @override
  String get gamesMafiaVerdictNobody => 'Personne ne quitte la ville';

  @override
  String get gamesMafiaVerdictTie => 'Les votes sont à égalité.';

  @override
  String get gamesMafiaVerdictMost =>
      'La plupart ont voté pour que personne ne parte.';

  @override
  String get gamesMafiaVerdictNone => 'Personne n’a voté.';

  @override
  String get gamesMafiaFallKilled => 'Tué dans la nuit';

  @override
  String get gamesMafiaFallVotedOut => 'Éliminé par le vote';

  @override
  String get gamesMafiaFallLeft => 'A quitté le jeu';

  @override
  String get gamesMafiaFallenYou =>
      'Vous êtes hors jeu. Regardez et écoutez : les rôles des vivants restent secrets jusqu’à la fin.';

  @override
  String get gamesMafiaHushNight => 'Votre micro est coupé jusqu’au matin.';

  @override
  String get gamesMafiaHushFallen =>
      'Votre micro reste coupé jusqu’à la fin de la manche.';

  @override
  String gamesMafiaNotesWith(String names) {
    return 'Avec vous : $names';
  }

  @override
  String get gamesMafiaNotesAlone => 'Vous agissez seul.';

  @override
  String get gamesMafiaNotesEmpty => 'Aucune enquête pour l’instant.';

  @override
  String get gamesMafiaNotesNotMafia => 'Pas mafia';

  @override
  String gamesMafiaNotesLastNight(String name) {
    return 'La nuit dernière : $name. Cette nuit, ce doit être quelqu’un d’autre.';
  }

  @override
  String get gamesMafiaEndTown => 'La ville gagne';

  @override
  String get gamesMafiaEndTownWhy => 'Il ne reste aucun mafieux.';

  @override
  String get gamesMafiaEndHidden => 'La mafia gagne';

  @override
  String get gamesMafiaEndHiddenWhy =>
      'Ils sont aussi nombreux que tous les autres, et la ville est à eux.';

  @override
  String get gamesMafiaEndNobody => 'Personne ne gagne';

  @override
  String get gamesMafiaEndNobodyWhy =>
      'Trois nuits et trois jours de suite sans aucune perte.';

  @override
  String get gamesMafiaEndRoles => 'Qui était qui';

  @override
  String get gamesMafiaEndStory => 'Le fil des nuits';

  @override
  String get gamesMafiaEndChecks => 'Votre carnet';

  @override
  String get gamesMafiaStoryMet =>
      'La mafia s’est réunie. Tout le monde s’est réveillé.';

  @override
  String get gamesMafiaStoryQuietNight => 'Tout le monde s’est réveillé.';

  @override
  String get gamesMafiaStoryQuietDay => 'La ville n’a chassé personne.';

  @override
  String gamesMafiaStoryKilled(String name) {
    return '$name ne s’est pas réveillé.';
  }

  @override
  String gamesMafiaStoryVotedOut(String name) {
    return 'La ville a voté : $name est parti.';
  }

  @override
  String gamesMafiaStoryLeft(String name) {
    return '$name a quitté le jeu.';
  }

  @override
  String gamesMafiaRevealCard(String name) {
    return 'Carte de $name';
  }

  @override
  String get gamesMafiaRevealAsk => 'Montrer votre carte ?';

  @override
  String get gamesMafiaRevealShow => 'Montrer ma carte';

  @override
  String get gamesMafiaRevealHide => 'La garder secrète';

  @override
  String get gamesMafiaRevealSilence =>
      'Sans choix de votre part, elle reste cachée.';

  @override
  String gamesMafiaRevealChoosing(String name) {
    return '$name décide de montrer ou non sa carte.';
  }

  @override
  String get gamesMafiaHushLeft =>
      'Vous avez quitté la manche. Votre micro reste coupé jusqu’à la fin.';

  @override
  String get gamesWhoAnswerYes => 'Oui';

  @override
  String get gamesWhoAnswerNo => 'Non';

  @override
  String get gamesWhoAnswerUnsure => 'Difficile à dire';

  @override
  String get gamesWhoAnswerYours => 'Votre réponse';

  @override
  String get gamesWhoReady => 'Prêt';

  @override
  String gamesWhoReadyCount(int count, int all) {
    return 'Prêts : $count sur $all';
  }

  @override
  String get gamesWhoOthers => 'Les autres';

  @override
  String get gamesWhoRoster => 'Qui est qui';

  @override
  String gamesWhoPlace(int place) {
    return 'Rang $place';
  }

  @override
  String gamesWhoStreak(int count) {
    return '$count d’affilée';
  }

  @override
  String get gamesWhoGaveUp => 'A abandonné';

  @override
  String get gamesWhoGiveUp => 'Abandonner';

  @override
  String get gamesWhoGiveUpTitle => 'Abandonner ?';

  @override
  String get gamesWhoGiveUpMessage =>
      'Vous verrez votre papier et continuerez à répondre aux autres, mais sans place au classement pour cette manche.';

  @override
  String get gamesWhoPass => 'Passer';

  @override
  String get gamesWhoSharing =>
      'Vous partagez votre écran, les papiers sont donc pliés. Si vous en dépliez un, tout le monde le verra.';

  @override
  String gamesWhoNoteOf(String name) {
    return 'Papier de $name';
  }

  @override
  String get gamesWhoNoteMine => 'caché pour vous';

  @override
  String get gamesWhoNoteFolded => 'plié';

  @override
  String get gamesWhoNoteMineWhy =>
      'Tout le monde peut lire ce papier, sauf vous. Interrogez les autres.';

  @override
  String get gamesWhoNoteCovered =>
      'Vous regardez la partie : les papiers restent pliés jusqu’à la fin de la manche, pour que personne ne souffle par accident.';

  @override
  String gamesWhoPickTitle(String name) {
    return 'Qui est $name ?';
  }

  @override
  String gamesWhoPickDetail(String name) {
    return 'Choisissez un personnage et collez le papier. Tout le monde le lira, sauf $name.';
  }

  @override
  String get gamesWhoPickSearch => 'Chercher un personnage';

  @override
  String get gamesWhoPickSurprise => 'Au hasard';

  @override
  String get gamesWhoPickIdeas => 'Trois idées';

  @override
  String get gamesWhoPickNone => 'Aucun personnage de ce nom ici.';

  @override
  String gamesWhoPickWords(String text) {
    return 'Écrire « $text »';
  }

  @override
  String get gamesWhoPickWordsDetail => 'Hors de la liste, avec vos mots';

  @override
  String get gamesWhoPickStick => 'Coller';

  @override
  String get gamesWhoPickLoadFailed => 'Impossible de charger les personnages.';

  @override
  String gamesWhoPickedTitle(String name) {
    return '$name porte votre papier';
  }

  @override
  String get gamesWhoPickedDetail =>
      'Vous pouvez en changer tant que tout le monde n’est pas prêt. Quelqu’un ici choisit aussi pour vous.';

  @override
  String get gamesWhoPickedChange => 'En choisir un autre';

  @override
  String get gamesWhoWaitTitle => 'Les papiers s’écrivent';

  @override
  String get gamesWhoWaitDetail =>
      'Chacun choisit un personnage pour quelqu’un d’autre. Les questions commencent quand tous les papiers sont collés.';

  @override
  String get gamesWhoTurnMine => 'À vous : posez votre question à voix haute';

  @override
  String get gamesWhoTurnMineDetail =>
      'Demandez quelque chose à quoi l’on répond par oui ou non.';

  @override
  String get gamesWhoTurnYes => 'La réponse est oui. Continuez.';

  @override
  String get gamesWhoTurnUnsure => 'Difficile à dire. Demandez autre chose.';

  @override
  String gamesWhoTurnOther(String name) {
    return '$name pose une question';
  }

  @override
  String get gamesWhoTurnListen => 'Écoutez la question, puis répondez.';

  @override
  String get gamesWhoTurnAnswered =>
      'Vous pouvez changer de réponse tant que tout le monde n’a pas répondu.';

  @override
  String get gamesWhoTurnWatch => 'Les joueurs répondent.';

  @override
  String get gamesWhoGuessOpen => 'Je sais qui je suis';

  @override
  String get gamesWhoGuessTitle => 'Qui êtes-vous ?';

  @override
  String get gamesWhoGuessDetail => 'Si vous vous trompez, le tour passe.';

  @override
  String get gamesWhoGuessSearch => 'Votre réponse';

  @override
  String gamesWhoGuessWords(String text) {
    return 'Dire « $text »';
  }

  @override
  String get gamesWhoGuessWordsDetail =>
      'Hors de la liste : les autres décideront si ça compte.';

  @override
  String get gamesWhoGuessKnown => 'Vous saurez tout de suite si c’est juste.';

  @override
  String get gamesWhoGuessSay => 'C’est moi';

  @override
  String get gamesWhoJudgeTitle => 'Est-ce que ça compte ?';

  @override
  String gamesWhoJudgeDetail(String name) {
    return '$name l’a dit autrement. Comparez avec le papier.';
  }

  @override
  String get gamesWhoJudgeWatch => 'Les joueurs comparent avec le papier.';

  @override
  String get gamesWhoJudgeMine => 'Les autres décident';

  @override
  String get gamesWhoJudgeMineDetail =>
      'Ils votent pour dire si vos mots correspondent au papier.';

  @override
  String get gamesWhoJudgeYes => 'Ça compte';

  @override
  String get gamesWhoJudgeNo => 'Ça ne compte pas';

  @override
  String get gamesWhoJudgeVoted => 'A voté';

  @override
  String gamesWhoRevealSays(String guess) {
    return 'Je suis $guess';
  }

  @override
  String gamesWhoRevealRight(String name, int place) {
    return '$name obtient le rang $place';
  }

  @override
  String gamesWhoRevealRightMine(int place) {
    return 'C’est bien vous. Votre rang : $place';
  }

  @override
  String gamesWhoRevealWrong(String name) {
    return 'Raté : $name cherche encore';
  }

  @override
  String get gamesWhoRevealWrongMine => 'Ce n’est pas vous. Le tour passe.';

  @override
  String gamesWhoRevealNo(String name) {
    return 'La réponse à $name est non';
  }

  @override
  String get gamesWhoRevealNoMine => 'La réponse est non. Le tour passe.';

  @override
  String gamesWhoRevealGaveUp(String name) {
    return '$name abandonne';
  }

  @override
  String get gamesWhoRevealGaveUpMine => 'Voilà qui vous étiez';

  @override
  String get gamesWhoNotebookTitle => 'Mon carnet';

  @override
  String get gamesWhoNotebookOnly => 'Vous seul le voyez';

  @override
  String get gamesWhoNotebookNow => 'Que demandez-vous ?';

  @override
  String get gamesWhoNotebookUnnamed => 'Qu’avez-vous demandé ?';

  @override
  String gamesWhoNotebookNot(String guess) {
    return 'Pas $guess';
  }

  @override
  String get gamesWhoNotebookEmpty =>
      'Les réponses à vos questions resteront ici.';

  @override
  String gamesWhoEndFirst(String name) {
    return '$name a trouvé en premier';
  }

  @override
  String get gamesWhoEndFirstMine => 'Vous avez trouvé en premier';

  @override
  String get gamesWhoEndNobody => 'Personne n’a trouvé';

  @override
  String gamesWhoEndYou(String name) {
    return 'Sur votre papier : $name.';
  }

  @override
  String get gamesWhoEndNotGuessed => 'N’a pas trouvé';

  @override
  String gamesWhoSharingPick(String name) {
    return 'Vous partagez votre écran : $name peut voir votre choix.';
  }

  @override
  String gamesWhoQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      one: '$count question',
    );
    return '$_temp0';
  }

  @override
  String gamesWhoLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il reste $count questions.',
      one: 'Il reste $count question.',
    );
    return '$_temp0';
  }

  @override
  String gamesWhoEndAfter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Après $count questions',
      one: 'Après $count question',
    );
    return '$_temp0';
  }

  @override
  String gamesWhoPickFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résultats',
      one: '$count résultat',
    );
    return '$_temp0';
  }

  @override
  String get gamesLeaveTitle => 'Quitter le jeu ?';

  @override
  String get gamesLeaveMessage =>
      'Vous ne pourrez pas revenir dans cette manche.';

  @override
  String gamesRemoveTitle(String name) {
    return 'Retirer $name ?';
  }

  @override
  String get gamesRemoveMessage =>
      'Cette personne ne pourra pas revenir dans cette manche.';

  @override
  String get gamesRemoveAction => 'Retirer';

  @override
  String gamesLobbyStanding(String names) {
    return 'Pas encore à la table : $names';
  }
}
