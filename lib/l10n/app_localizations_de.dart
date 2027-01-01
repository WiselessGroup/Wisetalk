// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get brandingTagline => 'Sprach- und Videochat für deine Community';

  @override
  String get brandingSignIn => 'Anmelden';

  @override
  String brandingSignInWith(String provider) {
    return 'Mit $provider anmelden';
  }

  @override
  String brandingHostedBy(String community) {
    return 'Betrieben von $community.';
  }

  @override
  String get signInServers => 'Server';

  @override
  String get signInUnreachable => 'Der Server ist nicht erreichbar.';

  @override
  String get tryAgain => 'Erneut versuchen';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get signInInBrowser => 'Im Browser fortfahren…';

  @override
  String get signInAccountHelp =>
      'Name, Avatar und Rufe begleiten dich überallhin.';

  @override
  String get signInOr => 'oder';

  @override
  String get signInGuest => 'Als Gast beitreten';

  @override
  String get signInGuestName => 'Dein Name';

  @override
  String get signInGuestHelp =>
      'Gäste können sprechen und zuhören. Video teilen sie nur, wenn ihre Einladung es erlaubt, und gerufen werden können sie nicht.';

  @override
  String get signInJoining => 'Trete bei…';

  @override
  String get signInAsGuest => 'Als Gast fortfahren';

  @override
  String get signInNobody => 'Dieser Server lässt gerade niemanden herein.';

  @override
  String get signInGuestsClosed => 'Die Gastanmeldung ist vorerst geschlossen.';

  @override
  String get signInEncrypted => 'Anrufe sind Ende-zu-Ende-verschlüsselt.';

  @override
  String get signInNameLength => 'Ein Name hat 1 bis 32 Zeichen.';

  @override
  String get callMute => 'Stummschalten';

  @override
  String get callUnmute => 'Stummschaltung aufheben';

  @override
  String talkHold(String key) {
    return '$key halten zum Sprechen, klicken zum Stummschalten';
  }

  @override
  String get talkHoldHere => 'Halten zum Sprechen, tippen zum Stummschalten';

  @override
  String get talkTalking => 'Man hört dich';

  @override
  String get callCameraOn => 'Kamera einschalten';

  @override
  String get callCameraOff => 'Kamera ausschalten';

  @override
  String get callShareScreen => 'Bildschirm teilen';

  @override
  String get callStopSharing => 'Teilen beenden';

  @override
  String get callLeave => 'Verlassen';

  @override
  String get callServiceChannel => 'Anrufe';

  @override
  String get callServiceInCall => 'Im Sprachanruf';

  @override
  String get callServiceSharing => 'Dein Bildschirm wird geteilt';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get settingsNicknames => 'Nicknames statt Namen';

  @override
  String get settingsNicknamesDetail => 'Nur du siehst andere so';

  @override
  String get settingsSystemDefault => 'Systemstandard';

  @override
  String get settingsDone => 'Fertig';

  @override
  String chatTitle(String channel) {
    return 'Chat von $channel';
  }

  @override
  String get chatVanishes => 'Nachrichten verschwinden 4 Std. nach der letzten';

  @override
  String chatClearsInHours(int hours, int minutes) {
    return 'Leert sich in $hours Std. $minutes Min., falls niemand schreibt';
  }

  @override
  String chatClearsInMinutes(int minutes) {
    return 'Leert sich in $minutes Min., falls niemand schreibt';
  }

  @override
  String get chatClose => 'Chat schließen';

  @override
  String get chatEmpty => 'Noch keine Nachrichten. Sag Hallo!';

  @override
  String get chatLoading => 'Wird geladen…';

  @override
  String get chatGettingKey => 'Chat-Schlüssel wird abgerufen …';

  @override
  String get chatSendingPicture => 'Bild wird gesendet …';

  @override
  String get chatPreparingPicture => 'Bild wird vorbereitet …';

  @override
  String get chatAddPicture => 'Bild hinzufügen';

  @override
  String chatMessageTo(String channel) {
    return 'Nachricht an $channel';
  }

  @override
  String get chatSend => 'Senden';

  @override
  String get chatLocked =>
      'Mit einem Schlüssel verschlüsselt, den dieses Gerät nicht hat: gesendet, bevor es dem Chat beigetreten ist.';

  @override
  String get chatGuest => 'Gast';

  @override
  String get chatDeleteMessage => 'Nachricht löschen';

  @override
  String chatMessageOptions(String name) {
    return 'Optionen für die Nachricht von $name';
  }

  @override
  String get chatReply => 'Antworten';

  @override
  String get chatCopyText => 'Text kopieren';

  @override
  String get chatOpenLink => 'Link öffnen';

  @override
  String get chatCopyLink => 'Link kopieren';

  @override
  String get chatCopied => 'Kopiert.';

  @override
  String get chatPictureQuoted => 'ein Bild';

  @override
  String get chatSavePicture => 'Bild speichern';

  @override
  String get chatPictureSaved => 'Bild gespeichert.';

  @override
  String get chatPictureNotSaved => 'Das Bild konnte nicht gespeichert werden.';

  @override
  String get chatPictures => 'Bilder';

  @override
  String get chatInvalidMessage =>
      'Eine Nachricht hat 1 bis 2000 Zeichen, ohne Steuerzeichen.';

  @override
  String chatPictureNotSent(String reason) {
    return 'Das Bild wurde nicht gesendet: $reason';
  }

  @override
  String get pictureFailed => 'Bild nicht geladen';

  @override
  String get pictureTooLarge => 'Dieses Bild ist zu groß.';

  @override
  String get pictureUnreadable => 'Dieses Bild kann nicht gelesen werden.';

  @override
  String trustNewDevice(String name) {
    return '$name ist von einem neuen Gerät beigetreten.';
  }

  @override
  String trustMineAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Geräte haben sich bei deinem Konto angemeldet.',
      one: 'Ein neues Gerät hat sich bei deinem Konto angemeldet.',
    );
    return '$_temp0';
  }

  @override
  String get trustMineChanged =>
      'Achtung: Ein Gerät deines Kontos kam mit einem anderen Schlüssel.';

  @override
  String get personKeyChanged =>
      'Achtung: Der Geräteschlüssel dieser Person hat sich geändert.';

  @override
  String get notificationOpen => 'Öffnen';

  @override
  String get notificationChannel => 'Nachrichten und Rufe';

  @override
  String notificationSummonTitle(String caller) {
    return '$caller ruft dich';
  }

  @override
  String notificationSummonBody(String channel) {
    return 'Komm in $channel';
  }

  @override
  String get signInErrorRefused => 'Die Anmeldung wurde abgebrochen.';

  @override
  String get signInErrorExpired =>
      'Die Anmeldung hat zu lange gedauert. Versuch es noch einmal.';

  @override
  String get signInErrorBanned =>
      'Dieses Konto ist auf diesem Server gesperrt.';

  @override
  String get signInErrorUnavailable =>
      'Die Anmeldung mit Konto ist gerade nicht verfügbar.';

  @override
  String get signInErrorFailed =>
      'Anmeldung fehlgeschlagen. Versuch es noch einmal.';

  @override
  String get signInErrorProviderGone =>
      'Diese Anmeldeart wurde auf diesem Server abgeschaltet. Wähl eine andere.';

  @override
  String get signInErrorLinkedElsewhere =>
      'Diese Anmeldung gehört schon zu einem anderen Konto. Melde dich mit diesem Konto an.';

  @override
  String get signInErrorLinkNeedsAccount =>
      'Melde dich zuerst an und füge dann im Webclient eine weitere Anmeldeart hinzu.';

  @override
  String get signInErrorDisabled =>
      'Dein Konto ist beim Anmeldedienst abgeschaltet. Bitte die Leute, die ihn betreiben, es wieder einzuschalten.';

  @override
  String get signInNoBrowser =>
      'Der Browser zum Anmelden lässt sich nicht öffnen.';

  @override
  String get signInBrowserDone =>
      'Du bist angemeldet. Du kannst diesen Tab schließen und zu Wisetalk zurückkehren.';

  @override
  String get signInBrowserFailed =>
      'Die Anmeldung hat nicht geklappt. Geh zurück zu Wisetalk und versuch es noch einmal.';

  @override
  String get updatesNotSelfUpdating =>
      'Dieser Build von Wisetalk aktualisiert sich nicht selbst.';

  @override
  String get updatesCannotCheck =>
      'Updates können nicht geprüft werden. Versuch es später noch einmal.';

  @override
  String updatesReady(String version) {
    return 'Wisetalk $version ist bereit: Starte neu, um zu aktualisieren.';
  }

  @override
  String updatesAvailable(String version) {
    return 'Wisetalk $version ist da: Aktualisiere auf $version.';
  }

  @override
  String updatesLatest(String version) {
    return 'Wisetalk $version ist die neueste Version.';
  }

  @override
  String get voiceMutedByModerator =>
      'Ein Moderator hat dich stummgeschaltet – nur er kann das aufheben.';

  @override
  String get voiceCameraUnavailable => 'Kamera nicht verfügbar.';

  @override
  String get voiceCannotSwitchCamera =>
      'Zu dieser Kamera kann nicht gewechselt werden.';

  @override
  String get voiceScreenUnavailable => 'Bildschirm teilen ist nicht verfügbar.';

  @override
  String get voiceServerMuted => 'Ein Moderator hat dich stummgeschaltet.';

  @override
  String voiceServerMutedBy(String by) {
    return '$by hat dich stummgeschaltet.';
  }

  @override
  String get voiceServerUnmuted =>
      'Ein Moderator hat deine Stummschaltung aufgehoben. Schalte das Mikrofon ein, wenn du bereit bist.';

  @override
  String voiceServerUnmutedBy(String by) {
    return '$by hat deine Stummschaltung aufgehoben. Schalte das Mikrofon ein, wenn du bereit bist.';
  }

  @override
  String voiceKicked(String reason) {
    return 'Du hast den Kanal verlassen: $reason.';
  }

  @override
  String get voiceCannotConnect => 'Keine Verbindung zum Sprachkanal möglich.';

  @override
  String get voiceMicrophoneUnavailable =>
      'Mikrofon nicht verfügbar: Du kannst zuhören, aber nicht sprechen.';

  @override
  String get voiceCleaningFailed =>
      'Die Stimmbereinigung funktioniert auf diesem Computer nicht. Stattdessen läuft eine einfachere Rauschunterdrückung.';

  @override
  String get voiceListenOnly => 'In diesem Kanal kannst du nur zuhören.';

  @override
  String get videoYou => 'Du';

  @override
  String connectionMilliseconds(int value) {
    return '$value ms';
  }

  @override
  String get connectionSignedOut => 'Du wurdest abgemeldet.';

  @override
  String get apiUnreachable => 'Server nicht erreichbar.';

  @override
  String get apiUnreachableCheck =>
      'Server nicht erreichbar. Prüfe die Adresse und deine Verbindung.';

  @override
  String get apiNotWisetalk =>
      'Das sieht nicht nach einem Wisetalk-Server aus.';

  @override
  String apiRefused(int status) {
    return 'Der Server hat abgelehnt ($status).';
  }

  @override
  String get desktopComment => 'Sprach- und Videochat für eine Community';

  @override
  String personYou(String name) {
    return '$name (du)';
  }

  @override
  String get personAudioVideoSettings => 'Audio- und Videoeinstellungen…';

  @override
  String personVolume(int percent) {
    return 'Lautstärke $percent %';
  }

  @override
  String get personMuteForMe => 'Für mich stummschalten';

  @override
  String get personGuest => 'Gast';

  @override
  String get personUnmuteForMe => 'Für mich Stummschaltung aufheben';

  @override
  String get moderationServerMute => 'Serverweit stummschalten';

  @override
  String get moderationLiftServerMute => 'Serverweite Stummschaltung aufheben';

  @override
  String get moderationMove => 'Verschieben nach…';

  @override
  String moderationMoveTitle(String name) {
    return '$name verschieben nach';
  }

  @override
  String moderationMovedYou(String by, String channel) {
    return '$by hat dich nach $channel verschoben.';
  }

  @override
  String get moderationKick => 'Aus dem Kanal werfen';

  @override
  String moderationKickGuestTitle(String name) {
    return '$name hinauswerfen?';
  }

  @override
  String get moderationKickGuestMessage =>
      'Gäste haben kein Konto, deshalb kann einen Tag lang niemand von dieser Adresse als Gast beitreten. Teilen sich mehrere die Adresse, etwa in einem Büro, trifft es auch die anderen. Früher aufheben kann das nur ein Admin.';

  @override
  String get personMakeServerAdmin => 'Zum Server-Admin machen';

  @override
  String get personRemoveServerAdmin => 'Server-Admin entziehen';

  @override
  String personNowAdmin(String name) {
    return '$name ist jetzt Server-Admin.';
  }

  @override
  String personNowMember(String name) {
    return '$name ist jetzt Mitglied.';
  }

  @override
  String get moderationBan => 'Vom Server sperren…';

  @override
  String moderationBanTitle(String name) {
    return '$name sperren?';
  }

  @override
  String moderationBanConfirm(String name) {
    return '$name auf diesem Server sperren? Alle Sitzungen enden sofort.';
  }

  @override
  String get moderationBanAction => 'Sperren';

  @override
  String moderationBanned(String name) {
    return '$name ist gesperrt.';
  }

  @override
  String get moderationBanGuest => 'Gast für einen Tag sperren…';

  @override
  String moderationBanGuestConfirm(String name) {
    return '$name entfernen und Gäste von dieser Adresse für einen Tag sperren?';
  }

  @override
  String moderationGuestBanned(String name) {
    return '$name ist raus; die Adresse ist für einen Tag gesperrt.';
  }

  @override
  String channelMakeOwner(String channel) {
    return 'Zum Inhaber von $channel machen';
  }

  @override
  String channelRemoveOwner(String channel) {
    return 'Als Inhaber von $channel entfernen';
  }

  @override
  String channelNewOwner(String name, String channel) {
    return '$name ist jetzt Inhaber von $channel.';
  }

  @override
  String channelNoOwner(String channel) {
    return '$channel hat jetzt keinen Inhaber.';
  }

  @override
  String spaceMakeOwner(String space) {
    return 'Zum Inhaber von $space machen';
  }

  @override
  String spaceRemoveOwner(String space) {
    return 'Als Inhaber von $space entfernen';
  }

  @override
  String spaceNewOwner(String name, String space) {
    return '$name ist jetzt Inhaber von $space.';
  }

  @override
  String spaceNoOwner(String space) {
    return '$space hat jetzt keinen Inhaber.';
  }

  @override
  String channelAudioStereo(int kbps) {
    return 'Audio bis $kbps kbit/s, Stereo';
  }

  @override
  String channelAudioMono(int kbps) {
    return 'Audio bis $kbps kbit/s, Mono';
  }

  @override
  String get channelJoin => 'Beitreten';

  @override
  String get channelOpenChat => 'Chat öffnen';

  @override
  String get channelOpenSettings => 'Kanaleinstellungen…';

  @override
  String get channelCopyLink => 'Kanallink kopieren';

  @override
  String channelLinkCopied(String channel) {
    return 'Link zu $channel kopiert.';
  }

  @override
  String get channelNotOpen => 'Dieser Kanal ist für dich nicht offen.';

  @override
  String get linkLeaveTitle => 'Diesen Anruf verlassen?';

  @override
  String linkLeaveMessage(String channel) {
    return 'Ein Link führt woandershin. Wenn du ihm folgst, verlässt du den Anruf in $channel.';
  }

  @override
  String get inviteCopyLink => 'Einladungslink kopieren';

  @override
  String inviteCopied(String channel) {
    return 'Einladungslink zu $channel kopiert.';
  }

  @override
  String inviteCopiedWithKey(String channel) {
    return 'Einladung zu $channel kopiert. Sobald jemand sie nutzt, lässt sie 10 Minuten lang alle herein; unbenutzt gilt sie einen Tag.';
  }

  @override
  String inviteCopiedRestricted(String channel) {
    return 'Einladungslink zu $channel kopiert. Er funktioniert nur für Leute, die der Kanal ohnehin hereinlässt.';
  }

  @override
  String get inviteCannotCreate => 'Einladung konnte nicht erstellt werden.';

  @override
  String get inviteWithOptions => 'Einladung mit Optionen…';

  @override
  String inviteOptionsTitle(String channel) {
    return 'Einladung zu $channel';
  }

  @override
  String get inviteWorks => 'Gilt';

  @override
  String get inviteDay => 'Bis sie genutzt wird';

  @override
  String get inviteDayHint =>
      'Der Link gilt einen Tag. Sobald jemand ihn nutzt, lässt er 10 Minuten lang alle herein und funktioniert danach nicht mehr.';

  @override
  String inviteDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '$count Tag',
    );
    return '$_temp0';
  }

  @override
  String get inviteOpenHint =>
      'Bis dahin kommt jeder herein, der den Link hat, egal wie viele ihn nutzen. Der Webclient zeigt die Einladungen eines Kanals und widerruft sie.';

  @override
  String get inviteCustom => 'Bis zu einem gewählten Zeitpunkt';

  @override
  String get inviteUntil => 'Bis';

  @override
  String get inviteVideo => 'Kamera und Bildschirm für Gäste';

  @override
  String get inviteOlderServer =>
      'Dieser Server erstellt nur Links für einen Tag: Sobald jemand einen nutzt, lässt er 10 Minuten lang alle herein.';

  @override
  String inviteCopiedUntil(String channel, String when) {
    return 'Einladung zu $channel kopiert. Sie lässt alle herein bis $when.';
  }

  @override
  String inviteJoined(String channel) {
    return 'Du bist $channel mit ausgeschaltetem Mikrofon beigetreten.';
  }

  @override
  String get spaceNewChannel => 'Neuer Kanal im Bereich…';

  @override
  String get spaceOpenSettings => 'Bereichseinstellungen…';

  @override
  String get spaceDelete => 'Bereich löschen…';

  @override
  String spaceDeleteConfirm(String space) {
    return 'Bereich $space löschen? Seine Kanäle wandern auf die oberste Ebene.';
  }

  @override
  String get workspaceMoveUp => 'Nach oben';

  @override
  String get workspaceMoveDown => 'Nach unten';

  @override
  String get workspaceCannotReorder =>
      'Reihenfolge konnte nicht geändert werden.';

  @override
  String channelSettingsKbps(int kbps) {
    return '$kbps kbit/s';
  }

  @override
  String channelSettingsKbpsSpeech(int kbps) {
    return '$kbps kbit/s (Sprache)';
  }

  @override
  String channelSettingsKbpsMusic(int kbps) {
    return '$kbps kbit/s (Musik)';
  }

  @override
  String get createNewChannel => 'Neuer Kanal';

  @override
  String get createNewSpace => 'Neuer Bereich';

  @override
  String get createSubmit => 'Erstellen';

  @override
  String get createChannel => 'Kanal';

  @override
  String get createSpace => 'Bereich';

  @override
  String get createChannelHint =>
      'Ein Sprachraum zum Beitreten, mit eigenem Chat.';

  @override
  String get createSpaceHint =>
      'Ein Ordner, der Kanäle in der Seitenleiste gruppiert.';

  @override
  String get createChannelPlaceholder => 'Team Blau';

  @override
  String get channelSettingsTitle => 'Kanaleinstellungen';

  @override
  String get channelSettingsOwnerHint =>
      'Der Inhaber verwaltet diesen Kanal. Nur Admins legen fest, wem er gehört.';

  @override
  String channelSettingsDeleteConfirm(String name) {
    return '$name löschen? Alle darin werden getrennt.';
  }

  @override
  String get channelSettingsPeopleAndSound => 'Personen und Ton';

  @override
  String get channelSettingsMaxPeople => 'Max. Personen';

  @override
  String get channelSettingsNoLimit => 'Kein Limit';

  @override
  String get channelSettingsAudioQuality => 'Audioqualität';

  @override
  String get channelSettingsStereo => 'Stereo';

  @override
  String get channelSettingsDelete => 'Kanal löschen…';

  @override
  String get manageSpace => 'Bereich';

  @override
  String get manageOwner => 'Inhaber';

  @override
  String get manageAccess => 'Zugang';

  @override
  String get spaceSettingsTitle => 'Bereichseinstellungen';

  @override
  String get spaceSettingsOwnerHint =>
      'Der Inhaber verwaltet den Bereich und alle Kanäle darin. Nur Admins legen fest, wem er gehört.';

  @override
  String get accessAccountsOnly => 'Nur mit Konto';

  @override
  String get accessAccountsOnlyDetail =>
      'Alle mit Konto, auch Gäste, die eines haben. Um sie fernzuhalten, nimm „Nur Zulassungsliste“.';

  @override
  String get accessWhitelistOnly => 'Nur Zulassungsliste';

  @override
  String get accessHidden => 'Versteckt';

  @override
  String get accessHiddenDetail => 'Unsichtbar für alle, die nicht rein dürfen';

  @override
  String get accessFromSpace => 'Vom Bereich festgelegt';

  @override
  String summonsTitle(String channel) {
    return 'In $channel rufen';
  }

  @override
  String get summonsSummon => 'Rufen';

  @override
  String get summonsNickname => 'Nickname';

  @override
  String get summonsNoMatch => 'Niemand Passendes darf hierherkommen.';

  @override
  String get summonsHint =>
      'Die Person bekommt eine Benachrichtigung, dass du wartest. Einmal alle 5 Minuten pro Person.';

  @override
  String get summonsSearchFailed => 'Suche nicht möglich.';

  @override
  String get manageDeviceKey => 'Geräteschlüssel';

  @override
  String manageDeleteTitle(String name) {
    return '$name löschen?';
  }

  @override
  String get manageDelete => 'Löschen';

  @override
  String get manageSave => 'Speichern';

  @override
  String get manageName => 'Name';

  @override
  String get manageNone => 'Keiner';

  @override
  String get manageNobody => 'Niemand';

  @override
  String get manageSomeoneElse => 'Jemand anderes';

  @override
  String get manageWhitelistInWeb =>
      'Die Zulassungsliste bearbeitest du vorerst im Webclient.';

  @override
  String get channelSettingsLimitHint =>
      'Ist der Kanal voll, können nur noch Leute beitreten, die ihn verwalten. 1 bis 99 Personen oder kein Limit.';

  @override
  String get spaceSettingsAccessHint =>
      'Diese Einschränkungen gelten für jeden Kanal im Bereich; ein Kanal kann nur eigene hinzufügen. Die Zulassungsliste bearbeitest du vorerst im Webclient.';

  @override
  String get accessWhitelistOnlyListDetail =>
      'Nur die Personen und Rollen auf der Liste';

  @override
  String get summonsWho => 'Wen?';

  @override
  String get settingsPictures => 'Bilder';

  @override
  String get profileAddPicture => 'Bild hinzufügen…';

  @override
  String get profileChangePicture => 'Bild ändern…';

  @override
  String get profileRemovePicture => 'Bild entfernen';

  @override
  String get profileUploadFailed => 'Das Bild lässt sich nicht hochladen.';

  @override
  String get profileRemoveFailed => 'Das Bild lässt sich nicht entfernen.';

  @override
  String get saveFailed => 'Speichern fehlgeschlagen.';

  @override
  String get settingsAudioVideo => 'Audio und Video';

  @override
  String get settingsMicrophone => 'Mikrofon';

  @override
  String get settingsCamera => 'Kamera';

  @override
  String get settingsOutput => 'Ausgabe';

  @override
  String get settingsSpeakerphone => 'Lautsprecher';

  @override
  String get settingsSpeakerphoneDetail =>
      'Ausgeschaltet kommen Anrufe aus der Hörmuschel. Ein verbundenes Headset hat immer Vorrang.';

  @override
  String get microphoneMode => 'Mikrofonmodus';

  @override
  String get microphoneOpen => 'Offen';

  @override
  String get microphonePush => 'Push-to-Talk';

  @override
  String get microphonePushHint =>
      'Halte die Sprechtaste gedrückt, solange du sprichst. Du wählst sie unter „Tastenkürzel“.';

  @override
  String get microphonePushHintTouch =>
      'Halte die Mikrofontaste gedrückt, solange du sprichst. Kurzes Tippen schaltet dich stumm.';

  @override
  String get settingsVoiceProcessing => 'Sprachverarbeitung';

  @override
  String get settingsVoiceProcessingOff => 'Aus';

  @override
  String get settingsVoiceProcessingStandard => 'Standard';

  @override
  String get settingsVoiceProcessingIsolation => 'Stimmisolation';

  @override
  String get settingsVoiceProcessingOffHint =>
      'Der beste Klang, aber trag Kopfhörer: Ohne Echounterdrückung hören sich die anderen über deine Lautsprecher selbst.';

  @override
  String get settingsVoiceProcessingStandardHint =>
      'Entfernt Hintergrundgeräusche und Echo.';

  @override
  String get settingsVoiceProcessingIsolationHint =>
      'Entfernt Geräusche und Echo und hält Stimmen in deiner Nähe zurück, solange du schweigst. Während du sprichst, können sie noch zu hören sein.';

  @override
  String get settingsCues => 'Eulenrufe';

  @override
  String get settingsCuesDetail =>
      'Eine Eule ruft, wenn jemand kommt oder geht und wenn in einem Spiel etwas passiert. Tastenkürzel klicken';

  @override
  String get settingsHowly => 'Howlys Stimme';

  @override
  String get settingsHowlyDetail =>
      'Die Eule, die durch die Spiele führt. Ohne Stimme liest du nur, was sie sagt';

  @override
  String get settingsHowlyVolume => 'Lautstärke';

  @override
  String get settingsHowlyLanguage => 'Sprache';

  @override
  String get settingsHowlyFollows => 'Wie die Oberfläche';

  @override
  String get aboutHowly =>
      'Howlys Stimme ist synthetisch, erzeugt mit Qwen3-TTS (Apache-2.0). Sie gehört keinem echten Menschen.';

  @override
  String get gamesHowlyName => 'Howly';

  @override
  String get gamesHowlyOpen => 'Howly, die Spielleiterin';

  @override
  String get gamesHowlyRepeat => 'Noch einmal sagen';

  @override
  String get gamesHowlyVoice => 'Stimme';

  @override
  String get settingsPingAndLoss => 'Ping und Verlust anzeigen';

  @override
  String get settingsPingAndLossDetail =>
      'Neben dem Verbindungssymbol im Anruf';

  @override
  String get deviceTestMicrophone => 'Mikrofon testen';

  @override
  String get deviceTestMicrophoneDetail =>
      'Sag etwas, dann bewegt sich der Balken';

  @override
  String get deviceTestLevel => 'Mikrofonpegel';

  @override
  String get deviceTestRecord => '5 Sekunden aufnehmen und anhören';

  @override
  String get deviceTestRecording => 'Aufnahme läuft, sag etwas…';

  @override
  String get deviceTestPlaying => 'Wird abgespielt…';

  @override
  String get deviceTestSound => 'Testton abspielen';

  @override
  String get deviceTestCamera => 'Kamera testen';

  @override
  String get deviceTestPreview => 'Deine Kamera';

  @override
  String get deviceTestHint =>
      'Nichts, was du hier sagst oder zeigst, verlässt dieses Gerät, und der Test endet, wenn du die Einstellungen schließt.';

  @override
  String get deviceTestInCall =>
      'Verlasse den Anruf, um Mikrofon, Lautsprecher und Kamera zu testen.';

  @override
  String get deviceTestMicrophoneFailed =>
      'Das Mikrofon kann nicht verwendet werden. Prüfe, ob es angeschlossen ist und ob das System es Wisetalk erlaubt.';

  @override
  String get deviceTestListenFailed =>
      'Die Aufnahme hat nicht geklappt. Versuch es noch einmal oder wähle eine andere Ausgabe.';

  @override
  String get deviceTestSoundFailed =>
      'Der Ton wurde nicht abgespielt. Wähle eine andere Ausgabe.';

  @override
  String get deviceTestCameraFailed =>
      'Die Kamera kann nicht verwendet werden. Prüfe, ob sie angeschlossen ist, ob keine andere App sie benutzt und ob das System sie Wisetalk erlaubt.';

  @override
  String get settingsSignInMethods => 'Anmeldearten';

  @override
  String get settingsSignInMethodsHint =>
      'Hinzufügen oder entfernen kannst du sie im Webclient.';

  @override
  String get summonsHeader => 'Rufen';

  @override
  String get summonsAllow => 'Andere dürfen mich rufen';

  @override
  String get settingsNotificationsHere => 'Benachrichtigungen auf diesem Gerät';

  @override
  String get settingsNotificationsHint =>
      'Erscheinen, während Wisetalk im Hintergrund läuft.';

  @override
  String get settingsNotifyMessages => 'Neue Nachrichten';

  @override
  String get settingsNotifyMessagesDetail =>
      'Im Chat deines Anrufs und in Chats, die du geöffnet hast';

  @override
  String get settingsNotifySummons => 'Rufen';

  @override
  String get settingsNotifySummonsDetail =>
      'Wenn dich jemand in einen Kanal ruft';

  @override
  String get settingsStayConnected => 'Verbunden bleiben';

  @override
  String get settingsStayConnectedDetail =>
      'Rufe kommen auch an, wenn Wisetalk geschlossen ist';

  @override
  String get settingsStayConnectedHint =>
      'Wisetalk hält eine ruhige Verbindung und zeigt dafür eine eigene Mitteilung. Manche Handys legen es trotzdem schlafen: Nimm es bei Samsung aus den „Schlafenden Apps“, schalte bei Xiaomi den Autostart ein.';

  @override
  String get settingsStayConnectedSteps => 'Anleitung für dieses Handy';

  @override
  String get settingsKeepRunning => 'Nach dem Schließen weiterlaufen';

  @override
  String get settingsKeepRunningHint =>
      'Das Schließen blendet das Fenster dann nur aus: Anrufe und Benachrichtigungen laufen weiter. Öffne Wisetalk wieder über das Tray oder deine App-Liste.';

  @override
  String get trayOpen => 'Wisetalk öffnen';

  @override
  String get trayQuit => 'Wisetalk beenden';

  @override
  String get stayConnectedTitle => 'Wisetalk ist verbunden';

  @override
  String stayConnectedBody(String server) {
    return 'Wartet auf Rufe von $server';
  }

  @override
  String get stayConnectedChannel => 'Verbunden bleiben';

  @override
  String get batteryTitle => 'Wisetalk verbunden lassen?';

  @override
  String get batteryBody =>
      'Android legt Apps schlafen, um Akku zu sparen, und ein Ruf wartet dann, bis du Wisetalk öffnest. Nimm es von der Akkuoptimierung aus: Es hält nur eine ruhige Verbindung, ein paar Kilobyte pro Stunde.';

  @override
  String get batteryLater => 'Nicht jetzt';

  @override
  String get batteryContinue => 'Weiter';

  @override
  String get settingsPrivacy => 'Datenschutz';

  @override
  String get settingsCrashReports => 'Absturzberichte senden';

  @override
  String get settingsCrashReportsHint =>
      'Wenn in Wisetalk etwas kaputtgeht, erfahren die Entwickler, was kaputtging und wo im Code. Nie deine Nachrichten, Namen, Schlüssel oder Server.';

  @override
  String get settingsAbout => 'Über die App';

  @override
  String get settingsShortcuts => 'Tastenkürzel';

  @override
  String get settingsShortcutsRecording =>
      'Drück die neuen Tasten. Backspace entfernt das Kürzel, Esc behält es.';

  @override
  String get settingsShortcutsGlobal =>
      'Im Anruf funktionieren sie, egal welche App vorne ist, sonst im Wisetalk-Fenster. Klick eins an, um es zu ändern.';

  @override
  String get settingsShortcutsWayland =>
      'Unter Wayland funktionieren sie nur, solange das Wisetalk-Fenster vorne ist. Klick eins an, um es zu ändern.';

  @override
  String get settingsShortcutPressKeys => 'Tasten drücken…';

  @override
  String get settingsShortcutNone => 'Keins';

  @override
  String settingsShortcutTaken(String keys, String action) {
    return '$keys ist schon „$action“.';
  }

  @override
  String get settingsSystemShortcuts => 'Kürzel in jeder App';

  @override
  String get settingsSystemShortcutsHint =>
      'Im Anruf funktionieren sie, egal welche App vorne ist. Dein System vergibt die Tasten und verwaltet sie in seinen Einstellungen.';

  @override
  String get settingsSystemShortcutsTalk =>
      'Unter GNOME schließt jede andere Taste, die du beim Halten der Sprechtaste drückst, das Mikrofon.';

  @override
  String get settingsSystemShortcutsSetUp => 'Einrichten…';

  @override
  String get settingsSystemShortcutsChange =>
      'In den Systemeinstellungen ändern…';

  @override
  String get shortcutTalk => 'Sprechtaste';

  @override
  String get shortcutToggleMute => 'Mikrofon an oder aus';

  @override
  String get shortcutToggleAway => 'Abwesend oder zurück';

  @override
  String get shortcutMute => 'Mikrofon aus';

  @override
  String get shortcutUnmute => 'Mikrofon an';

  @override
  String get shortcutUnusableKey =>
      'Diese Taste geht nicht für ein Tastenkürzel.';

  @override
  String shortcutTyping(String first, String second) {
    return 'Nimm $first oder $second dazu oder nutze F1 bis F24.';
  }

  @override
  String shortcutReserved(String keys) {
    return '$keys gehört dem System oder jeder App.';
  }

  @override
  String get sheetDiscardTitle => 'Änderungen verwerfen?';

  @override
  String get sheetDiscardMessage =>
      'Was du hier geändert hast, ist noch nicht gespeichert.';

  @override
  String get sheetDiscard => 'Verwerfen';

  @override
  String get sheetKeepEditing => 'Weiter bearbeiten';

  @override
  String serversRemoveTitle(String server) {
    return '$server entfernen?';
  }

  @override
  String get serversRemoveMessage =>
      'Dieses Gerät meldet sich dort ab und vergisst den Server. Mit seiner Adresse kannst du ihn wieder hinzufügen.';

  @override
  String get serversRemove => 'Entfernen';

  @override
  String get serversAddressHelp =>
      'Frag die Leute, die deine Community betreiben, nach der Adresse.';

  @override
  String get serversConnecting => 'Verbindung wird hergestellt…';

  @override
  String get serversConnect => 'Verbinden';

  @override
  String get serversWhich => 'Auf welchem Server ist deine Community?';

  @override
  String get serversYours => 'Deine Server';

  @override
  String get serversAddMenu => 'Server hinzufügen…';

  @override
  String get serversAddTitle => 'Server hinzufügen';

  @override
  String get serversBadAddress =>
      'Gib die Adresse eines Servers ein, etwa talk.example.com.';

  @override
  String get serversTooNew =>
      'Dieser Server ist neuer als diese App. Aktualisiere Wisetalk, um beizutreten.';

  @override
  String get serversTooOld =>
      'Auf diesem Server läuft ein älteres Wisetalk. Bitte die Admins, ihn zu aktualisieren.';

  @override
  String serversTooOldVersion(String version) {
    return 'Auf diesem Server läuft ein älteres Wisetalk ($version). Bitte die Admins, ihn zu aktualisieren.';
  }

  @override
  String get serversAddress => 'Adresse';

  @override
  String get serversMore => 'Mehr';

  @override
  String get serversRemoveServer => 'Server entfernen';

  @override
  String get channelSomeChannel => 'einen Kanal';

  @override
  String workspaceMessageTitle(String name, String channel) {
    return '$name in $channel';
  }

  @override
  String get workspaceMessageEncrypted =>
      'Hat eine verschlüsselte Nachricht geschrieben.';

  @override
  String get workspaceMessagePicture => 'Hat ein Bild geschickt.';

  @override
  String summonPushed(String name) {
    return '$name hat eine Benachrichtigung bekommen.';
  }

  @override
  String get summonPushedSomeone => 'Benachrichtigung zugestellt.';

  @override
  String summonNotPushed(String name) {
    return '$name gerufen. Dort sind Benachrichtigungen aus, daher erscheint der Ruf nur in einem offenen Wisetalk.';
  }

  @override
  String get summonNotPushedSomeone =>
      'Gerufen. Dort sind Benachrichtigungen aus, daher erscheint der Ruf nur in einem offenen Wisetalk.';

  @override
  String summonReceived(String from, String channel) {
    return '$from ruft dich in $channel.';
  }

  @override
  String get workspaceRoleChangedOwner =>
      'Deine Serverrolle ist jetzt Inhaber.';

  @override
  String get workspaceRoleChangedAdmin => 'Deine Serverrolle ist jetzt Admin.';

  @override
  String get workspaceRoleChangedModerator =>
      'Deine Serverrolle ist jetzt Moderator.';

  @override
  String get workspaceRoleChangedMember =>
      'Deine Serverrolle ist jetzt Mitglied.';

  @override
  String get workspaceRoleChangedGuest => 'Deine Serverrolle ist jetzt Gast.';

  @override
  String get takeOverTitle => 'Von diesem Gerät beitreten?';

  @override
  String takeOverSameChannel(String channel) {
    return 'Du bist schon auf einem anderen Gerät oder Tab in $channel. Wenn du $channel hier beitrittst, verlässt du den Anruf dort.';
  }

  @override
  String takeOverOtherChannel(String there, String here) {
    return 'Du bist auf einem anderen Gerät oder Tab in $there. Wenn du hier $here beitrittst, verlässt du den Anruf dort.';
  }

  @override
  String get takeOverElsewhere =>
      'Du bist auf einem anderen Gerät oder Tab in einem Anruf. Wenn du hier beitrittst, verlässt du den Anruf dort.';

  @override
  String get takeOverJoinHere => 'Hier beitreten';

  @override
  String get workspaceShowChannels => 'Kanäle anzeigen';

  @override
  String get workspaceHideChannels => 'Kanäle ausblenden';

  @override
  String workspaceInVoice(int count) {
    return '$count im Sprachkanal';
  }

  @override
  String get workspaceCreateTitle => 'Neuer Kanal oder Bereich';

  @override
  String get workspaceStatusConnecting => 'Verbinde…';

  @override
  String get workspaceStatusOffline => 'Offline…';

  @override
  String get workspaceEmptyAdmin =>
      'Noch keine Kanäle. Erstelle einen mit der Schaltfläche +.';

  @override
  String get workspaceEmpty =>
      'Noch keine Kanäle. Ein Admin kann welche anlegen.';

  @override
  String get workspaceMore => 'Mehr';

  @override
  String get workspaceCheckForUpdates => 'Nach Updates suchen';

  @override
  String get workspaceChangeServer => 'Server wechseln';

  @override
  String get workspaceSignOut => 'Abmelden';

  @override
  String get personMutedForYou => 'Für dich stummgeschaltet';

  @override
  String get awayTitle => 'Abwesend';

  @override
  String get awayDescription => 'Abwesend: Mikrofon und Ton aus';

  @override
  String get handRaise => 'Hand heben';

  @override
  String get handLower => 'Hand senken';

  @override
  String get handRaised => 'Hand gehoben';

  @override
  String get callMutedByModerator => 'Von einem Moderator stummgeschaltet';

  @override
  String workspaceDrag(String name) {
    return '$name ziehen';
  }

  @override
  String get workspaceDropEndHint => 'Hier ablegen, um ans Ende zu verschieben';

  @override
  String workspaceUpdateDownloaded(String version) {
    return 'Wisetalk $version ist heruntergeladen';
  }

  @override
  String workspaceUpdateOut(String version) {
    return 'Wisetalk $version ist erschienen';
  }

  @override
  String get workspaceRestartToUpdate => 'Neu starten und aktualisieren';

  @override
  String workspaceUpdateTo(String version) {
    return 'Auf $version aktualisieren';
  }

  @override
  String get workspaceWelcomeTitle => 'Wähle einen Sprachkanal';

  @override
  String get workspaceWelcomeHint => 'Klicke auf einen Kanal, um beizutreten.';

  @override
  String get callJoining => 'Trete bei…';

  @override
  String get callWaitingForKey => 'Warte auf den Anrufschlüssel…';

  @override
  String get callEncrypted => 'Ende-zu-Ende-verschlüsselt';

  @override
  String videoScreen(String name) {
    return '$name · Bildschirm';
  }

  @override
  String get videoSharing => 'Du teilst deinen Bildschirm';

  @override
  String videoPage(int page, int pages) {
    return 'Seite $page von $pages';
  }

  @override
  String get videoPagePrevious => 'Vorherige Seite';

  @override
  String get videoPageNext => 'Nächste Seite';

  @override
  String get videoFullScreen => 'Vollbild';

  @override
  String get videoExitFullScreen => 'Vollbild beenden';

  @override
  String get videoFloat => 'Über anderen Apps anzeigen';

  @override
  String get videoDock => 'Zurück zu Wisetalk';

  @override
  String get videoFloatByHand =>
      'Damit das Fenster über anderen bleibt, klick mit rechts auf die Titelleiste und schalte „Immer im Vordergrund“ ein.';

  @override
  String get connectionExcellent => 'ausgezeichnet';

  @override
  String get connectionGood => 'gut';

  @override
  String get connectionPoor => 'schwach';

  @override
  String get connectionLost => 'verloren';

  @override
  String get connectionChecking => 'wird geprüft';

  @override
  String connectionStatus(String quality) {
    return 'Verbindung: $quality';
  }

  @override
  String get connectionLabel => 'Verbindung';

  @override
  String connectionShort(String ping, String loss) {
    return '$ping · $loss Verlust';
  }

  @override
  String connectionPingLoss(String ping, String loss) {
    return 'Ping $ping, Verlust $loss';
  }

  @override
  String get connectionPing => 'Ping';

  @override
  String get connectionOutgoingLoss => 'Ausgehender Verlust';

  @override
  String get connectionIncomingLoss => 'Eingehender Verlust';

  @override
  String get connectionJitter => 'Jitter';

  @override
  String get connectionMicrophone => 'Mikrofon';

  @override
  String get connectionNotSending => 'Sendet nicht';

  @override
  String connectionKilobits(int value) {
    return '$value kbit/s';
  }

  @override
  String get screenShareTitle => 'Bildschirm teilen';

  @override
  String get screenShareAction => 'Teilen';

  @override
  String get screenShareBestFor => 'Am besten für';

  @override
  String get screenShareAndroidHint =>
      'Als Nächstes fragt Android, ob du den ganzen Bildschirm oder eine App teilen willst.';

  @override
  String get screenShareWaylandHint =>
      'Dein System fragt, welcher Bildschirm oder welches Fenster geteilt wird.';

  @override
  String get screenShareText => 'Text und Folien';

  @override
  String get screenShareTextDetail =>
      'Scharf und leicht: wenige Bilder pro Sekunde.';

  @override
  String get screenShareMotion => 'Videos und Spiele';

  @override
  String get screenShareMotionDetail =>
      'Flüssig: 30 Bilder pro Sekunde, aufwendiger auf beiden Seiten.';

  @override
  String get screenShareSource => 'Bildschirm oder Fenster';

  @override
  String get screenShareSound => 'Ton teilen';

  @override
  String get screenShareSoundWindow => 'Nur die App dieses Fensters.';

  @override
  String get screenShareSoundScreen => 'Alles, was du hörst, ohne den Anruf.';

  @override
  String get screenShareSoundAny =>
      'Bei einem Fenster dessen App, bei einem Bildschirm alles, was du hörst, ohne den Anruf.';

  @override
  String get screenShareSoundPhone =>
      'Alles, was auf dem Handy läuft, ohne den Anruf. Manche Apps erlauben das nicht.';

  @override
  String get screenShareListFailed =>
      'Bildschirme und Fenster lassen sich nicht auflisten.';

  @override
  String get screenShareChooseTitle => 'Wähle einen Bildschirm';

  @override
  String get screenShareChooseHint =>
      'Wähle im Fenster deines Systems den Bildschirm, den du teilen willst. Wisetalk nutzt ihn bis zum Neustart. Damit du jedes Mal gefragt wirst und einzelne Fenster teilen kannst, installiere das PipeWire-Plugin für GStreamer.';

  @override
  String get soundStream => 'Ton übertragen…';

  @override
  String get soundStop => 'Tonübertragung beenden';

  @override
  String get soundEnd => 'Beenden';

  @override
  String soundTaken(String name) {
    return '$name überträgt schon Ton.';
  }

  @override
  String get soundTitle => 'Ton übertragen';

  @override
  String get soundStart => 'Übertragen';

  @override
  String get soundPrograms => 'Läuft gerade';

  @override
  String get soundOpenPrograms => 'Geöffnete Programme';

  @override
  String get soundEverything => 'Alles außer Wisetalk';

  @override
  String get soundNothing =>
      'Gerade spielt kein Programm etwas ab. Starte eins, dann erscheint es hier.';

  @override
  String get soundHint =>
      'Trag Kopfhörer, sonst nimmt dein Mikrofon den Ton noch einmal auf. Die anderen hören das Programm so laut, wie es selbst eingestellt ist.';

  @override
  String get soundHintMac =>
      'Auf dem Mac wird der Ton in Mono übertragen. Solange dein Mikrofon an ist, ist er mit deiner Stimme gemischt, und die anderen können ihn nicht getrennt leiser stellen. macOS muss Wisetalk die Bildschirmaufnahme erlauben.';

  @override
  String get soundName => 'Was läuft';

  @override
  String get soundOptional => 'Optional';

  @override
  String get soundScreenFirst =>
      'Dein Bildschirm wird schon mit Ton geteilt. Beende das Teilen zuerst.';

  @override
  String get soundFailed => 'Der Ton kann nicht übertragen werden.';

  @override
  String get soundQuit =>
      'Das Programm wurde beendet, damit auch deine Tonübertragung.';

  @override
  String get soundEnded => 'Deine Tonübertragung ist beendet.';

  @override
  String get soundStrip => 'Tonübertragung';

  @override
  String soundStreams(String name) {
    return '$name überträgt Ton';
  }

  @override
  String get soundYours => 'Du überträgst Ton';

  @override
  String get soundMark => 'Überträgt Ton';

  @override
  String get soundVolume => 'Lautstärke der Übertragung';

  @override
  String get soundMute => 'Übertragung für mich stummschalten';

  @override
  String get soundUnmute => 'Übertragung wieder hören';

  @override
  String get problemOnlyManagersStreamSound =>
      'Nur wer den Kanal verwaltet, kann Ton darin übertragen.';

  @override
  String get problemSoundTitleLength => 'Ein Titel hat höchstens 60 Zeichen.';

  @override
  String get problemNotSignedIn => 'Du bist nicht angemeldet.';

  @override
  String get problemAccountRequired => 'Melde dich zuerst mit einem Konto an.';

  @override
  String get problemAccountBanned => 'Dieses Konto ist gesperrt.';

  @override
  String get problemSignedOutByProvider =>
      'Dein Anmeldedienst hat dich abgemeldet. Melde dich erneut an.';

  @override
  String get problemServiceAccount =>
      'Dieses Token gehört zu einem Dienst, nicht zu einer Person. Melde dich mit deinem eigenen Konto an.';

  @override
  String get problemSignInUnavailable =>
      'Der Anmeldedienst antwortet nicht. Versuch es in einer Minute noch einmal.';

  @override
  String get problemLastIdentity =>
      'Das ist deine einzige Anmeldeart. Füge im Webclient eine weitere hinzu, bevor du sie entfernst.';

  @override
  String get problemSignInCodeInvalid =>
      'Dieser Anmeldecode ist nicht mehr gültig. Melde dich erneut an.';

  @override
  String get problemBrowserCheckMissing =>
      'Die Browserprüfung fehlt. Lade die Seite neu und versuch es noch einmal.';

  @override
  String get problemBrowserCheckFailed =>
      'Die Browserprüfung ist fehlgeschlagen. Lade die Seite neu und versuch es noch einmal.';

  @override
  String get problemBrowserCheckExpired =>
      'Die Browserprüfung ist abgelaufen. Versuch es noch einmal.';

  @override
  String get problemGuestSignInClosed =>
      'Die Gastanmeldung ist gerade geschlossen. Melde dich mit einem Konto an.';

  @override
  String get problemGuestAddressBlocked =>
      'Gäste von dieser Adresse sind vorübergehend blockiert.';

  @override
  String get problemTooManyGuests =>
      'Gerade sind zu viele Gäste da. Versuch es später noch einmal oder melde dich mit einem Konto an.';

  @override
  String get problemTooManyGuestSignIns =>
      'Zu viele Gastanmeldungen von dieser Adresse. Versuch es später noch einmal.';

  @override
  String get problemNameBelongsToAccount =>
      'Dieser Name gehört zu einem Konto.';

  @override
  String get problemAccountsCantBeGuests =>
      'Mit einem Konto kannst du kein Gast sein.';

  @override
  String get problemNoSuchAccount => 'Dieses Konto gibt es nicht.';

  @override
  String get problemNoSuchChannel => 'Diesen Kanal gibt es nicht mehr.';

  @override
  String get problemNoSuchSpace => 'Diesen Bereich gibt es nicht mehr.';

  @override
  String get problemNoSuchEmoji => 'Dieses Emoji gibt es nicht.';

  @override
  String get problemNoSuchGuest => 'Dieser Gast ist nicht mehr online.';

  @override
  String get problemNoSuchPicture => 'Dieses Bild ist nicht mehr da.';

  @override
  String get problemNoSuchMessage => 'Diese Nachricht ist nicht mehr da.';

  @override
  String get problemNoAvatar => 'Es gibt keinen Avatar.';

  @override
  String get problemNotBanned => 'Dieses Konto ist nicht gesperrt.';

  @override
  String get problemDisplayNameLength => 'Ein Name hat 1 bis 32 Zeichen.';

  @override
  String get problemChannelNameLength => 'Ein Kanalname hat 1 bis 64 Zeichen.';

  @override
  String get problemSpaceNameLength => 'Ein Bereichsname hat 1 bis 64 Zeichen.';

  @override
  String get problemEmojiNameInvalid =>
      'Ein Emoji-Name hat 2 bis 32 Zeichen aus a–z, 0–9 und _.';

  @override
  String get problemIconInvalid =>
      'Ein Icon ist ein einzelnes Emoji oder ein :custom_emoji:.';

  @override
  String get problemBrandingInvalid =>
      'Namen haben bis zu 40 Zeichen, der Slogan bis zu 120, ohne Steuerzeichen.';

  @override
  String get problemChannelLimitInvalid =>
      'In einen Kanal passen 1 bis 99 Personen, oder er hat kein Limit.';

  @override
  String get problemBitrateInvalid =>
      'Die Audio-Bitrate muss zwischen 6 und 510 kbit/s liegen.';

  @override
  String get problemPictureType => 'Das Bild muss PNG, JPEG oder WebP sein.';

  @override
  String get problemAvatarTooLarge => 'Das Bild ist größer als 256 KB.';

  @override
  String get problemEmojiTooLarge => 'Das Bild ist größer als 128 KB.';

  @override
  String get problemChatPictureTooLarge =>
      'Ein Bild darf bis zu 20 MB groß sein.';

  @override
  String get problemPictureIdTaken => 'Dieses Bild ist schon da.';

  @override
  String get problemChatFullOfPictures =>
      'Dieser Chat hat zu viele Bilder, bis er sich leert.';

  @override
  String get problemTooManyPictures => 'Das sind viele Bilder. Warte kurz.';

  @override
  String get problemManageNotPerRole =>
      'Verwalten lässt sich nicht pro Rolle vergeben.';

  @override
  String get problemOwnersHaveEveryPermission =>
      'Inhaber und Admins haben immer alle Berechtigungen.';

  @override
  String get problemOneOverridePerRole => 'Nur eine Regel pro Rolle.';

  @override
  String get problemWhitelistUnknownAccount =>
      'Die Zulassungsliste nennt ein Konto, das es nicht gibt.';

  @override
  String get problemGuestsNeverWhitelisted =>
      'Gäste kommen nie durch eine Zulassungsliste.';

  @override
  String get problemPushSubscriptionInvalid =>
      'Der Browser hat ein fehlerhaftes Benachrichtigungsabo gesendet.';

  @override
  String get problemPushEndpointNotPublic =>
      'Die Benachrichtigungsadresse muss eine öffentliche HTTPS-Adresse sein.';

  @override
  String get problemNotAllowedInChannel =>
      'Das darfst du in diesem Kanal nicht.';

  @override
  String get problemMayNotEnter => 'Du darfst diesen Kanal nicht betreten.';

  @override
  String get problemTheyMayNotEnter =>
      'Diese Person darf diesen Kanal nicht betreten.';

  @override
  String get problemMayNotModerate =>
      'Du darfst diesen Kanal nicht moderieren.';

  @override
  String get problemCantModerateYourself =>
      'Du kannst dich nicht selbst moderieren.';

  @override
  String get problemModerateRank =>
      'Du darfst niemanden mit gleichem oder höherem Rang moderieren.';

  @override
  String get problemBanRank =>
      'Du darfst niemanden mit gleichem oder höherem Rang sperren.';

  @override
  String get problemRoleRank =>
      'Du darfst nur Rollen unter deiner vergeben, und nur an Leute unter dir.';

  @override
  String get problemOnlyAdminsManageServer =>
      'Nur Inhaber und Admins des Servers verwalten den Server.';

  @override
  String get problemOnlyAdminsManageBans =>
      'Nur Inhaber und Admins des Servers verwalten Sperren.';

  @override
  String get problemOnlyAdminsManageEmoji =>
      'Nur Inhaber und Admins des Servers verwalten eigene Emoji.';

  @override
  String get problemOnlyAdminsManageSpaces =>
      'Nur Inhaber und Admins des Servers verwalten Bereiche.';

  @override
  String get problemOnlyAdminsChooseChannelOwners =>
      'Nur Inhaber und Admins des Servers bestimmen Kanalinhaber.';

  @override
  String get problemOnlyAdminsChooseSpaceOwners =>
      'Nur Inhaber und Admins des Servers bestimmen Bereichsinhaber.';

  @override
  String get problemOnlySpaceManagersManageSpace =>
      'Nur Admins und der Inhaber des Bereichs verwalten ihn.';

  @override
  String get problemOnlySpaceManagersCreateChannels =>
      'Kanäle erstellen dürfen nur Admins und, in ihrem Bereich, Bereichsinhaber.';

  @override
  String get problemMoveIntoOwnSpace =>
      'Du darfst Kanäle nur in einen Bereich verschieben, den du verwaltest.';

  @override
  String get problemOnlyModeratorsInvite =>
      'Einladen darf nur, wer den Kanal moderieren darf.';

  @override
  String get problemGuestsCantCreateChannels =>
      'Gäste dürfen keine Kanäle erstellen.';

  @override
  String get problemGuestsCantInvite => 'Gäste können nicht einladen.';

  @override
  String get problemGuestsCantBan => 'Gäste können nicht sperren.';

  @override
  String get problemGuestsCantGetNotifications =>
      'Gäste können keine Benachrichtigungen bekommen.';

  @override
  String get problemGuestsHaveNoAvatar => 'Gäste haben keinen Avatar.';

  @override
  String get problemNotYourDevice => 'Das ist nicht dein Gerät.';

  @override
  String get problemDeviceOfAnotherAccount =>
      'Dieses Gerät gehört zu einem anderen Konto.';

  @override
  String get problemOwnMessagesOnly =>
      'Du darfst nur deine eigenen Nachrichten löschen.';

  @override
  String get problemChannelFull => 'Dieser Kanal ist voll.';

  @override
  String get problemInviteUsed =>
      'Diese Einladung gilt nicht mehr. Bitte um eine neue.';

  @override
  String get problemTooManyInvites =>
      'Zu viele offene Einladungen. Widerrufe einige oder warte, bis sie ablaufen.';

  @override
  String get problemInviteUntilInvalid =>
      'Eine Einladung kann höchstens 30 Tage ab jetzt gelten.';

  @override
  String get problemNoSuchInvite => 'Diese Einladung gibt es nicht mehr.';

  @override
  String get problemInviteRevoked =>
      'Die Einladung, mit der du hereinkamst, wurde widerrufen.';

  @override
  String get problemJoinChannelFirst => 'Tritt zuerst dem Kanal bei.';

  @override
  String get problemNotInVoice => 'Du bist in keinem Sprachkanal.';

  @override
  String get problemNotInThatChannel => 'Du bist nicht in diesem Kanal.';

  @override
  String get problemPersonNotInYourChannel =>
      'Diese Person ist nicht in deinem Kanal.';

  @override
  String get problemPersonNotInCall =>
      'Diese Person ist nicht im Anruf dieses Kanals.';

  @override
  String get problemMoveUnsupported =>
      'Die App dieser Person unterstützt das Verschieben nicht und muss erst aktualisiert werden.';

  @override
  String get problemDeviceNotInChannel => 'Dieses Gerät ist nicht im Kanal.';

  @override
  String get problemDeviceNotOnline =>
      'Dieses Gerät ist nicht online oder darf nicht rein.';

  @override
  String get problemVoiceNotConfigured =>
      'Sprachanrufe sind auf diesem Server nicht eingerichtet.';

  @override
  String get problemSummonNeedsAccount =>
      'Melde dich mit einem Konto an, um andere zu rufen.';

  @override
  String get problemCantSummonYourself => 'Du kannst dich nicht selbst rufen.';

  @override
  String get problemAlreadyHere => 'Die Person ist schon hier.';

  @override
  String get problemSummonsOff => 'Die Person hat Rufe ausgeschaltet.';

  @override
  String get problemSummonedRecently =>
      'Du hast die Person vor weniger als 5 Minuten gerufen.';

  @override
  String get problemMessageLength => 'Eine Nachricht hat 1 bis 2000 Zeichen.';

  @override
  String get problemUploadPictureFirst => 'Das Bild wurde nicht hochgeladen.';

  @override
  String get problemPictureNotAccepted =>
      'Dieser Chat nimmt dieses Bild nicht an.';

  @override
  String get problemChatHasNoKey => 'Dieser Chat hat noch keinen Schlüssel.';

  @override
  String get problemNobodyHasChatKey =>
      'Niemand, der online ist, hat den Schlüssel dieses Chats.';

  @override
  String get problemNotCurrentChatKey =>
      'Das ist nicht der aktuelle Schlüssel des Chats.';

  @override
  String get problemChatKeyChanged =>
      'Der Schlüssel des Chats hat sich geändert. Versuch es noch einmal.';

  @override
  String get problemEnvelopesForAnotherKey =>
      'Die Schlüssel wurden für einen anderen Chatschlüssel versiegelt.';

  @override
  String get problemSealForYourself =>
      'Versiegle den Schlüssel auch für dich selbst.';

  @override
  String get problemSealDeviceCount =>
      'Ein Schlüssel wird für 1 bis 1000 Geräte versiegelt.';

  @override
  String get problemNoLongerAllowed =>
      'Du hast keinen Zugang mehr zu diesem Kanal.';

  @override
  String get problemJoinedElsewhere =>
      'Du bist von einem anderen Gerät aus beigetreten.';

  @override
  String problemKickedBy(String by) {
    return '$by hat dich aus dem Kanal geworfen.';
  }

  @override
  String problemGuestRemovedBy(String by) {
    return '$by hat dich entfernt. Gäste von deiner Adresse sind für einen Tag gesperrt.';
  }

  @override
  String get problemBannedFromServer => 'Du bist auf diesem Server gesperrt.';

  @override
  String get problemGuestSignInClosedByAdmin =>
      'Ein Admin hat die Gastanmeldung geschlossen.';

  @override
  String get problemHelloFirst =>
      'Die Verbindung war noch nicht bereit. Lade die Seite neu.';

  @override
  String get problemUnreadableCommand =>
      'Der Server konnte das nicht lesen. Lade die Seite neu.';

  @override
  String get problemUnsupportedProtocol =>
      'Diese Wisetalk-Version ist zu alt für den Server. Lade die Seite neu.';

  @override
  String get problemSlowDown => 'Etwas langsamer, bitte.';

  @override
  String get problemTooManyCommands =>
      'Zu viele Aktionen auf einmal. Etwas langsamer, bitte.';

  @override
  String get problemGone => 'Das ist nicht mehr da.';

  @override
  String get problemInternal => 'Auf dem Server ist etwas schiefgelaufen.';

  @override
  String get problemTooLarge => 'Das ist zu groß zum Senden.';

  @override
  String get problemUnavailable =>
      'Der Server antwortet nicht. Versuch es in einer Minute noch einmal.';

  @override
  String get secretsUnavailable =>
      'Wisetalk kann den Passwortspeicher deines Systems nicht öffnen, in dem deine Server und Schlüssel liegen. Entsperre ihn oder starte dein Gerät neu und versuch es dann noch einmal.';

  @override
  String get signOutFailed =>
      'Du bist hier noch angemeldet. Wisetalk erreicht weder den Server noch den Passwortspeicher deines Systems. Prüfe deine Verbindung oder entsperre den Speicher und versuch es dann noch einmal.';

  @override
  String get gamesSpy => 'Spion';

  @override
  String get gamesSpyAbout =>
      'Alle haben dasselbe Wort, nur der Spion nicht. Er blufft und will, dass ihr jemand Unschuldigen verurteilt.';

  @override
  String get gamesMafia => 'Mafia';

  @override
  String get gamesMafiaAbout =>
      'Nachts wählt die Mafia ein Opfer. Tagsüber beraten alle und stimmen ab, wer zur Mafia gehört.';

  @override
  String get gamesWhoAmI => 'Wer bin ich?';

  @override
  String get gamesWhoAmIAbout =>
      'Du siehst alle Figuren außer deiner eigenen und findest mit Ja-Nein-Fragen heraus, wer du bist.';

  @override
  String get gamesStart => 'Spiel starten…';

  @override
  String get gamesEnd => 'Spiel beenden';

  @override
  String get gamesEndTitle => 'Spiel beenden?';

  @override
  String get gamesEndMessage =>
      'Die Runde bricht für alle ab, und niemand gewinnt sie.';

  @override
  String gamesPlayedHere(String game) {
    return 'Hier wird gespielt: $game';
  }

  @override
  String get gamesHushed => 'Das Spiel hält dein Mikrofon gerade stumm';

  @override
  String gamesTable(String game) {
    return 'Tisch: $game';
  }

  @override
  String gamesRound(int count) {
    return 'Runde $count';
  }

  @override
  String get gamesWatching =>
      'Du schaust zu. Die Karten bleiben bis zum Ende der Runde geheim, danach kannst du dich dazusetzen.';

  @override
  String gamesTimeLeft(String time) {
    return 'Verbleibende Zeit: $time';
  }

  @override
  String get gamesTenSeconds => 'Noch zehn Sekunden';

  @override
  String gamesVotedBy(String names) {
    return 'Stimmen von $names';
  }

  @override
  String get gamesCardYours => 'Deine Karte';

  @override
  String get gamesCardPeek => 'Halten zum Spähen, tippen zum Umdrehen';

  @override
  String get gamesCardCover => 'Tippen zum Zudecken';

  @override
  String get gamesCardSharing =>
      'Du teilst deinen Bildschirm: Andere sehen vielleicht deine Karte';

  @override
  String get gamesSeatYou => 'Du';

  @override
  String get gamesSeatSeated => 'Am Tisch';

  @override
  String get gamesSeatWatching => 'Schaut zu';

  @override
  String get gamesSeatDropped =>
      'Verbindung weg, der Platz bleibt eine Minute frei';

  @override
  String get gamesSeatGone => 'Hat das Spiel verlassen';

  @override
  String get gamesLobbyReady => 'Genug Spieler. Es kann losgehen.';

  @override
  String get gamesLobbyWait => 'Gleich geht es los.';

  @override
  String get gamesLobbyStart => 'Starten';

  @override
  String get gamesLobbySitDown => 'Hinsetzen';

  @override
  String get gamesLobbyGetUp => 'Aufstehen';

  @override
  String get gamesLobbySitHere => 'Hier sitzen';

  @override
  String get gamesLobbyFree => 'Frei';

  @override
  String get gamesLobbyFull => 'Der Tisch ist voll.';

  @override
  String get gamesLobbyChange => 'Ändern…';

  @override
  String get gamesFactsCommissioner => 'Mit Kommissar';

  @override
  String get gamesFactsDoctor => 'Mit Arzt';

  @override
  String gamesFactsNight(String time) {
    return 'Eine Nacht dauert $time';
  }

  @override
  String get gamesFactsHush => 'Nachts sind die Mikrofone aus';

  @override
  String get gamesFactsDealPlayers =>
      'Alle suchen für jemand anderen eine Figur aus';

  @override
  String get gamesFactsDealRandom => 'Figuren werden gelost';

  @override
  String gamesFactsTurn(String time) {
    return '$time pro Frage';
  }

  @override
  String get gamesFactsNoLimit => 'Fragen ohne Zeitlimit';

  @override
  String get gamesPresetEverywhere => 'Alle Sprachen';

  @override
  String get gamesLaunchTitle => 'Spiel starten';

  @override
  String get gamesLaunchChangeTitle => 'Spiel ändern';

  @override
  String get gamesLaunchWhich => 'Spiel';

  @override
  String gamesLaunchPlayers(int min, int max) {
    return '$min bis $max Spieler';
  }

  @override
  String gamesLaunchMinutes(int min, int max) {
    return '$min bis $max Minuten';
  }

  @override
  String get gamesLaunchPreset => 'Vorlage';

  @override
  String get gamesLaunchSearch => 'Suchen';

  @override
  String get gamesLaunchNoMatch => 'Nichts gefunden.';

  @override
  String get gamesLaunchNoPresets =>
      'Für dieses Spiel ist keine Vorlage eingeschaltet. Ein Admin kann welche hinzufügen.';

  @override
  String get gamesLaunchLoadFailed => 'Die Vorlagen lassen sich nicht laden.';

  @override
  String get gamesLaunchSettings => 'Einstellungen';

  @override
  String get gamesLaunchOpen => 'Tisch eröffnen';

  @override
  String get gamesLaunchChange => 'Ändern';

  @override
  String get gamesSetupByPlayers => 'Nach Spielerzahl';

  @override
  String get gamesSetupMinutes => 'Zeit für alle Hinweise';

  @override
  String get gamesSetupSpies => 'Spione';

  @override
  String get gamesSetupSpiesDetail => 'Zwei erst ab 7 Spielern';

  @override
  String get gamesSetupMafia => 'Mafiosi';

  @override
  String get gamesSetupCommissioner => 'Kommissar';

  @override
  String get gamesSetupCommissionerDetail => 'Überprüft jede Nacht eine Person';

  @override
  String get gamesSetupDoctor => 'Arzt';

  @override
  String get gamesSetupDoctorDetail => 'Schützt jede Nacht eine Person';

  @override
  String get gamesSetupWith => 'Ja';

  @override
  String get gamesSetupWithout => 'Nein';

  @override
  String get gamesSetupNight => 'Nacht';

  @override
  String get gamesSetupDay => 'Tag';

  @override
  String get gamesSetupVote => 'Abstimmung';

  @override
  String get gamesSetupHush => 'Mikrofone ausschalten';

  @override
  String get gamesSetupHushDetail =>
      'Nachts bei allen, bei Ausgeschiedenen bis zum Ende';

  @override
  String get gamesSetupDeal => 'Wer sucht die Figuren aus';

  @override
  String get gamesSetupDealPlayers => 'Die Spieler füreinander';

  @override
  String get gamesSetupDealRandom => 'Der Zufall';

  @override
  String get gamesSetupOwnWords => 'Eigene Figuren';

  @override
  String get gamesSetupOwnWordsDetail =>
      'Auch jemand, der nicht in der Vorlage steht';

  @override
  String get gamesSetupTurn => 'Zeit pro Frage';

  @override
  String get gamesSetupNoLimit => 'Unbegrenzt';

  @override
  String get gamesMenuTitle => 'Spieloptionen';

  @override
  String get gamesMenuChange => 'Spiel ändern…';

  @override
  String get gamesMenuLeave => 'Spiel verlassen';

  @override
  String get gamesMenuRemove => 'Spieler entfernen';

  @override
  String get gamesResultsWinners => 'Gewonnen haben';

  @override
  String get gamesResultsAgain => 'Noch einmal';

  @override
  String get gamesResultsWait =>
      'Wer das Spiel leitet, kann eine neue Runde starten.';

  @override
  String get gamesRulesOpen => 'Spielregeln';

  @override
  String gamesRulesTitle(String game) {
    return 'So geht es: $game';
  }

  @override
  String get gamesRulesSpy1 =>
      'Stimmt über ein Thema ab. Dann bekommen alle eine Karte mit demselben Wort daraus, nur auf der Karte des Spions steht keins. In großer Runde gibt es zwei Spione, die nichts voneinander wissen.';

  @override
  String get gamesRulesSpy2 =>
      'Gebt reihum laut einen Hinweis auf das Wort, ohne es zu nennen. Ist er zu vage, wirkst du wie der Spion. Ist er zu klar, errät der Spion das Wort.';

  @override
  String get gamesRulesSpy3 =>
      'Sobald alle einen Hinweis gegeben haben, darfst du jemanden anklagen, einmal pro Runde. Die Uhr hält an, und die anderen stimmen ab. Alle müssen zustimmen, bei zwei Spionen darf einer dagegen sein. Verurteilt ihr jemand Unschuldigen, gewinnt der Spion.';

  @override
  String get gamesRulesSpy4 =>
      'Der Spion darf außerdem jederzeit das Wort nennen: Richtig gewinnt, falsch verliert. Ist die Zeit um, wird ein letztes Mal abgestimmt. Trifft es keinen Spion, hat der Spion gewonnen.';

  @override
  String get gamesRulesMafia1 =>
      'Alle bekommen eine geheime Rolle. Die Mafia kennt sich untereinander. Die Bürger kennen nur sich selbst.';

  @override
  String get gamesRulesMafia2 =>
      'Nachts wählt die Mafia ein Opfer, der Kommissar überprüft jemanden und der Arzt schützt jemanden. Auch die Bürger tippen einen Verdächtigen an, damit sich niemand verrät. In der ersten Nacht stirbt niemand.';

  @override
  String get gamesRulesMafia3 =>
      'Tagsüber reden alle und stimmen dann ab, wer gehen muss. Bei Gleichstand wird noch einmal abgestimmt. Steht es wieder gleich, geht niemand. Wer geht, entscheidet selbst, ob die Karte gezeigt wird.';

  @override
  String get gamesRulesMafia4 =>
      'Die Stadt gewinnt, wenn kein Mafioso mehr übrig ist. Die Mafia gewinnt, sobald sie so viele sind wie alle anderen.';

  @override
  String get gamesRulesWhoAmI1 =>
      'Alle tragen einen Zettel mit einer Figur. Du siehst alle Zettel außer deinem eigenen.';

  @override
  String get gamesRulesWhoAmI2 =>
      'Wenn du dran bist, stell laut eine Frage, auf die man mit Ja oder Nein antworten kann. Die anderen tippen ihre Antwort an. Solange die meisten nicht Nein sagen, fragst du weiter.';

  @override
  String get gamesRulesWhoAmI3 =>
      'Wenn du es zu wissen glaubst, rate. Liegst du richtig, siehst du deinen Zettel und bekommst deinen Platz. Liegst du falsch, ist der Nächste dran.';

  @override
  String get gamesRulesWhoAmI4 =>
      'Wer zuerst richtig rät, gewinnt die Runde. Wer als Letzter übrig ist, hat noch drei Fragen, dann werden alle Zettel gezeigt.';

  @override
  String gamesCharacters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Figuren',
      one: '$count Figur',
    );
    return '$_temp0';
  }

  @override
  String gamesLobbyMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Es fehlen noch $count Spieler.',
      one: 'Ein Spieler fehlt noch.',
    );
    return '$_temp0';
  }

  @override
  String gamesLobbySeated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count am Tisch',
      one: '$count am Tisch',
    );
    return '$_temp0';
  }

  @override
  String gamesFactsSpies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Spione',
      one: 'Ein Spion',
    );
    return '$_temp0';
  }

  @override
  String gamesFactsMafia(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Mafiosi',
      one: 'Ein Mafioso',
    );
    return '$_temp0';
  }

  @override
  String gamesSeatWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Runden gewonnen',
      one: '$count Runde gewonnen',
    );
    return '$_temp0';
  }

  @override
  String get problemGameTextInvalid =>
      'Schreib eine Zeile mit höchstens 60 Zeichen.';

  @override
  String get gamesNewer =>
      'Dieses Spiel ist neuer als deine App. Aktualisiere sie, um mitzuspielen.';

  @override
  String get problemNoSuchPreset =>
      'Diese Vorlage gibt es auf dem Server nicht mehr.';

  @override
  String get problemPresetBuiltIn =>
      'Diese Vorlage ist mitgeliefert und lässt sich nur ausschalten.';

  @override
  String problemPresetInvalid(String path, String detail) {
    return 'Die Vorlage passt nicht: $path $detail';
  }

  @override
  String get problemTooManyPresets =>
      'Dieser Server hat schon die höchste Zahl an Vorlagen. Lösche erst eine.';

  @override
  String get problemOnlyManagersRunGames =>
      'Nur wer den Kanal verwaltet, kann darin Spiele leiten.';

  @override
  String get problemGameOff =>
      'Dieses Spiel ist auf diesem Server ausgeschaltet.';

  @override
  String get problemNoGame => 'In diesem Kanal wird gerade nichts gespielt.';

  @override
  String get problemGameAlreadyOpen => 'In diesem Kanal wird schon gespielt.';

  @override
  String get problemGameSetupInvalid =>
      'Diese Einstellungen passen nicht zum Spiel.';

  @override
  String problemGameNeedsPlayers(int min) {
    return 'Es fehlen noch Spieler. Für dieses Spiel braucht es mindestens $min.';
  }

  @override
  String problemGameFull(int max) {
    return 'Der Tisch ist voll. Hier spielen höchstens $max mit.';
  }

  @override
  String get problemNotAPlayer => 'Du schaust bei diesem Spiel nur zu.';

  @override
  String get problemNotNow => 'Das geht an dieser Stelle des Spiels nicht.';

  @override
  String gamesMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Minuten',
      one: '$count Minute',
    );
    return '$_temp0';
  }

  @override
  String gamesSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sekunden',
      one: '$count Sekunde',
    );
    return '$_temp0';
  }

  @override
  String gamesFactsHints(String time) {
    return 'Hinweise: $time';
  }

  @override
  String gamesFactsHint(String time) {
    return '$time pro Hinweis';
  }

  @override
  String get gamesFactsWords => 'Alle sehen die ganze Wortliste';

  @override
  String get gamesLaunchThemeVote => 'Über das Thema wird am Tisch abgestimmt.';

  @override
  String get gamesSetupHint => 'Zeit pro Hinweis';

  @override
  String get gamesSetupWords => 'Alle Wörter zeigen';

  @override
  String get gamesSetupWordsDetail =>
      'Alle sehen die Wortliste des Themas. Leichter für den Spion';

  @override
  String get gamesSpyDossier => 'Deine Akte';

  @override
  String gamesSpyTheme(String theme) {
    return 'Thema: $theme';
  }

  @override
  String get gamesSpyCardSpy => 'Du bist der Spion';

  @override
  String get gamesSpyCardSpyHint =>
      'Sag etwas Vages zum Thema, wenn du dran bist. Lass jemand Unschuldigen verurteilen oder errate das Wort.';

  @override
  String gamesSpyCardSaid(String word) {
    return 'Dein Wort: $word.';
  }

  @override
  String get gamesSpyTurnYours => 'Du bist dran: gib einen Hinweis';

  @override
  String get gamesSpyTurnHow =>
      'Gib laut einen Hinweis, ohne das Wort zu nennen. Kein Wort? Dann bluffe.';

  @override
  String gamesSpyTurnOther(String name) {
    return '$name gibt einen Hinweis';
  }

  @override
  String gamesSpyTurnNext(String name) {
    return 'Danach: $name';
  }

  @override
  String get gamesSpyTurnYouNext =>
      'Danach bist du dran. Überleg dir einen Hinweis.';

  @override
  String get gamesSpyTurnSaid => 'Gesagt';

  @override
  String get gamesSpyTurnPass => 'Weiter zur nächsten Person';

  @override
  String get gamesSpyNotesTitle => 'Wer was gesagt hat';

  @override
  String get gamesSpyNotesPrivate => 'Deine Notizen siehst nur du.';

  @override
  String gamesSpyNotesOf(String name) {
    return 'Deine Notiz zu $name';
  }

  @override
  String get gamesSpyNotesPlaceholder => 'Welcher Hinweis?';

  @override
  String get gamesSpyWordsTitle => 'Wörter des Themas';

  @override
  String get gamesSpyWordsHint =>
      'Tippe ein Wort an, um es zu streichen. Nur du siehst das.';

  @override
  String get gamesSpyThemesTitle => 'Stimmt über das Thema ab';

  @override
  String get gamesSpyThemesHint =>
      'Tippe dein Thema an. Bis zum Start kannst du dich umentscheiden.';

  @override
  String get gamesSpyThemesSit => 'Abstimmen dürfen alle, die am Tisch sitzen.';

  @override
  String get gamesSpyThemesDefault => 'Vorgabe';

  @override
  String get gamesSpyThemesNone => 'Gilt, wenn niemand abstimmt';

  @override
  String get gamesSpyThemesLeads => 'Liegt vorn';

  @override
  String gamesSpyThemesLeader(String theme) {
    return '$theme liegt vorn.';
  }

  @override
  String get gamesSpyThemesTie => 'Gleichstand: das Los entscheidet';

  @override
  String get gamesSpyAccuseOpen => 'Anklagen…';

  @override
  String get gamesSpyAccuseEarly =>
      'Anklagen darfst du, sobald alle einen Hinweis gegeben haben.';

  @override
  String get gamesSpyAccuseOnce =>
      'Du darfst pro Runde einmal jemanden anklagen.';

  @override
  String get gamesSpyAccuseUsed =>
      'Du hast in dieser Runde schon jemanden angeklagt.';

  @override
  String get gamesSpyAccuseTitle => 'Wen klagst du an?';

  @override
  String get gamesSpyAccuseDetail =>
      'Tippe eine Person an. Die Uhr bleibt stehen, und die anderen stimmen ab.';

  @override
  String gamesSpyAccusationTitle(String suspect) {
    return 'Ist $suspect ein Spion?';
  }

  @override
  String gamesSpyAccusationBy(String by) {
    return '$by klagt an.';
  }

  @override
  String get gamesSpyAccusationAll => 'Alle müssen zustimmen.';

  @override
  String get gamesSpyAccusationButOne => 'Eine Person darf dagegen sein.';

  @override
  String gamesSpyAccusationYou(String by) {
    return '$by klagt dich an';
  }

  @override
  String get gamesSpyAccusationDefend =>
      'Verteidige dich laut, während die anderen abstimmen.';

  @override
  String gamesSpyAccusationYours(String suspect) {
    return 'Du klagst $suspect an';
  }

  @override
  String get gamesSpyAccusationConvince =>
      'Deine Stimme zählt schon. Überzeuge die anderen.';

  @override
  String gamesSpyAccusationStopped(String time) {
    return 'Die Uhr steht, übrig sind $time';
  }

  @override
  String get gamesSpyAccusationChoice => 'Deine Stimme';

  @override
  String get gamesSpyAccusationYes => 'Ja, ein Spion';

  @override
  String get gamesSpyAccusationNo => 'Nein';

  @override
  String gamesSpyAccusationFailed(String suspect) {
    return 'Nicht genug Stimmen gegen $suspect. Es geht weiter mit den Hinweisen.';
  }

  @override
  String get gamesSpyGuessOpen => 'Wort nennen…';

  @override
  String get gamesSpyVotesTitle => 'Wer abgestimmt hat';

  @override
  String get gamesSpyVotesIn => 'Hat abgestimmt';

  @override
  String get gamesSpyVotesWaiting => 'Hat noch nicht abgestimmt';

  @override
  String get gamesSpyLastTap =>
      'Tippe ein Foto an. Die meisten Stimmen entscheiden, bei Gleichstand entkommt der Spion.';

  @override
  String get gamesSpyLastVoted =>
      'Deine Stimme ist da. Du kannst sie ändern, bis alle abgestimmt haben.';

  @override
  String get gamesSpyLastWatch =>
      'Alle nennen einen Verdächtigen. Die meisten Stimmen entscheiden, bei Gleichstand entkommt der Spion.';

  @override
  String get gamesSpyGuessTitle => 'Wort nennen';

  @override
  String get gamesSpyGuessLabel => 'Das Wort';

  @override
  String get gamesSpyGuessSpy =>
      'Damit endet die Runde. Liegst du richtig, gewinnt der Spion, liegst du falsch, gewinnen alle anderen.';

  @override
  String get gamesSpyGuessOthers =>
      'Das kann nur der Spion, bei dir passiert nichts. Alle haben den Knopf, damit kein Bildschirm den Spion verrät.';

  @override
  String get gamesSpyGuessAction => 'Nennen';

  @override
  String gamesSpyJudgeTitle(String name) {
    return '$name ist der Spion. Zählt das?';
  }

  @override
  String get gamesSpyJudgeDetail =>
      'Vergleich die Antwort mit dem Wort auf deiner Karte. Gezählt wird nur, wer das Wort hat.';

  @override
  String get gamesSpyJudgeWatch =>
      'Die Mitspielenden vergleichen die Antwort mit dem Wort.';

  @override
  String get gamesSpyJudgeMine => 'Die anderen entscheiden';

  @override
  String get gamesSpyJudgeMineDetail =>
      'Sie stimmen ab, ob du das Wort genannt hast.';

  @override
  String get gamesSpyJudgeYes => 'Zählt';

  @override
  String get gamesSpyJudgeNo => 'Zählt nicht';

  @override
  String get gamesSpyTagAccuse => 'Anklagen';

  @override
  String get gamesSpyTagVote => 'Wählen';

  @override
  String get gamesSpyTagSuspect => 'Angeklagt';

  @override
  String get gamesSpyTagSpy => 'Spion';

  @override
  String get gamesSpyEndCaught => 'Der Spion ist gefasst';

  @override
  String get gamesSpyEndCalledOff => 'Die Runde ist abgebrochen';

  @override
  String gamesSpyEndConvicted(String player) {
    return 'Die Stimmen haben richtig getroffen: $player.';
  }

  @override
  String gamesSpyEndInnocent(String player) {
    return 'Die Stimmen trafen $player, und das war kein Spion.';
  }

  @override
  String gamesSpyEndGuessed(String player, String guess) {
    return '$player hat das Wort erraten: $guess.';
  }

  @override
  String gamesSpyEndWrong(String player, String guess) {
    return '$player hat das falsche Wort genannt: $guess.';
  }

  @override
  String get gamesSpyEndNoVerdict =>
      'Die letzte Abstimmung hat niemanden getroffen.';

  @override
  String get gamesSpyEndTooFew =>
      'Der Spion ist gegangen, oder es sind zu wenige übrig. Niemand gewinnt.';

  @override
  String get gamesSpyEndWord => 'Das Wort';

  @override
  String get gamesSpyStampSolved => 'Gelöst';

  @override
  String get gamesSpyStampUnsolved => 'Ungelöst';

  @override
  String get gamesSpyStampCalledOff => 'Abgebrochen';

  @override
  String get gamesSpySealed => 'Versiegelte Akte';

  @override
  String get gamesSkipVote => 'Zur Abstimmung';

  @override
  String get gamesSkipNight => 'Nacht beginnen';

  @override
  String get gamesSkipWord => 'Letztes Wort beenden';

  @override
  String get gamesSkipQuestions => 'Mit den Fragen beginnen';

  @override
  String get gamesSkipQuestion => 'Diese Frage beenden';

  @override
  String get gamesSkipTitle => 'Jetzt weitermachen?';

  @override
  String get gamesSkipMessage =>
      'Das endet sofort für alle, egal wie viel Zeit noch bleibt.';

  @override
  String get gamesSetupTheme => 'Thema, wenn niemand abstimmt';

  @override
  String get gamesSpyUntilVote => 'bis zur letzten Abstimmung';

  @override
  String gamesWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wörter',
      one: '$count Wort',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyAmong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Spione unter euch',
      one: 'Ein Spion unter euch',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyLastTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Die Zeit ist um. Wer ist ein Spion?',
      one: 'Die Zeit ist um. Wer ist der Spion?',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyEndAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Die Spione gewinnen',
      one: 'Der Spion gewinnt',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyEndSpies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Die Spione',
      one: 'Der Spion',
    );
    return '$_temp0';
  }

  @override
  String get gamesMafiaRoleCivilian => 'Bürger';

  @override
  String get gamesMafiaRoleMafia => 'Mafia';

  @override
  String get gamesMafiaRoleCommissioner => 'Kommissar';

  @override
  String get gamesMafiaRoleDoctor => 'Arzt';

  @override
  String gamesMafiaRoleIs(String role) {
    return 'Rolle: $role';
  }

  @override
  String get gamesMafiaRoleSecret => 'Die Rolle bleibt bis zum Ende geheim.';

  @override
  String get gamesMafiaAboutCivilian =>
      'Finde tagsüber heraus, wer zur Mafia gehört, und stimm gegen sie.';

  @override
  String get gamesMafiaAboutMafia =>
      'Wähle nachts, wen es trifft. Gib dich tagsüber als Bürger aus.';

  @override
  String get gamesMafiaAboutCommissioner =>
      'Überprüfe jede Nacht eine Person. Die Antworten stehen in deinem Notizbuch.';

  @override
  String get gamesMafiaAboutDoctor =>
      'Schütze jede Nacht jemanden oder dich selbst, aber niemanden zweimal hintereinander.';

  @override
  String get gamesMafiaCardsTitle => 'Die Karten sind verteilt';

  @override
  String get gamesMafiaCardsDetail =>
      'Sieh dir deine an, ohne dass es jemand merkt. Es wird Nacht, wenn alle bereit sind.';

  @override
  String get gamesMafiaCardsWatch =>
      'Alle sehen sich ihre Karte an. Es wird Nacht, wenn sie bereit sind.';

  @override
  String get gamesMafiaCardsReady => 'Ich bin bereit';

  @override
  String get gamesMafiaCardsDeck => 'In dieser Runde';

  @override
  String get gamesMafiaReady => 'Bereit';

  @override
  String get gamesMafiaWaiting => 'Warten auf die anderen.';

  @override
  String gamesMafiaNightTitle(int day) {
    return 'Nacht $day';
  }

  @override
  String get gamesMafiaNightAsleep =>
      'Die Stadt schläft. Wenn die Kerze abgebrannt ist, wird es Morgen.';

  @override
  String get gamesMafiaNightMafia => 'Wen verliert die Stadt heute Nacht?';

  @override
  String get gamesMafiaNightMafiaTeam =>
      'Wen verliert die Stadt heute Nacht? Ihr seht gegenseitig eure Markierungen, die meisten entscheiden.';

  @override
  String get gamesMafiaNightCommissioner =>
      'Wen überprüfst du heute Nacht? Am Morgen steht die Antwort in deinem Notizbuch.';

  @override
  String get gamesMafiaNightDoctor => 'Wen schützt du heute Nacht?';

  @override
  String get gamesMafiaNightCivilian =>
      'Wen verdächtigst du? Das ändert nichts, deckt aber alle, die gerade etwas zu tun haben.';

  @override
  String gamesMafiaNightMeetTeam(String names) {
    return 'Ihr steckt unter einer Decke: $names. In der ersten Nacht stirbt niemand. Markiert jemanden, um euch abzusprechen.';
  }

  @override
  String get gamesMafiaNightMeetAlone =>
      'Du bist allein die Mafia. In der ersten Nacht stirbt niemand. Markiere irgendwen.';

  @override
  String get gamesMafiaNightMeetDoctor =>
      'In der ersten Nacht ist niemand in Gefahr. Tippe irgendwen an, damit du dich nicht verrätst.';

  @override
  String get gamesMafiaNightPrivate =>
      'Du teilst deinen Bildschirm, darum steht deine Aufgabe auf der Karte. Dreh sie erst um, wenn niemand zusieht.';

  @override
  String get gamesMafiaChange =>
      'Du kannst deine Wahl ändern, bis die Zeit um ist.';

  @override
  String get gamesMafiaTagTeam => 'Mit dir';

  @override
  String get gamesMafiaTagLastNight => 'Letzte Nacht';

  @override
  String get gamesMafiaDayWaking => 'Die Stadt erwacht';

  @override
  String gamesMafiaDayTitle(int day) {
    return 'Tag $day';
  }

  @override
  String get gamesMafiaDayTalk =>
      'Redet miteinander. Die Abstimmung beginnt, sobald genug Leute bereit sind.';

  @override
  String get gamesMafiaDayCheck =>
      'Deine Überprüfungen stehen im Notizbuch. Dreh deine Karte um, um sie zu lesen.';

  @override
  String get gamesMafiaDayReady => 'Bereit zur Abstimmung';

  @override
  String gamesMafiaDayCount(int count, int needed) {
    return 'Bereit: $count von $needed nötigen';
  }

  @override
  String get gamesMafiaPaperName => 'Morgenblatt';

  @override
  String gamesMafiaPaperKilled(String name) {
    return '$name ist nicht mehr aufgewacht';
  }

  @override
  String get gamesMafiaPaperYou => 'Du bist nicht mehr aufgewacht';

  @override
  String get gamesMafiaPaperQuiet => 'Alle sind aufgewacht';

  @override
  String get gamesMafiaPaperQuietWhy =>
      'Niemand wurde getötet. Warum, schreibt das Blatt nicht.';

  @override
  String get gamesMafiaPaperFirst =>
      'Die Mafia hat sich getroffen. Ab der nächsten Nacht ist niemand mehr sicher.';

  @override
  String get gamesMafiaVoteTitle => 'Wer muss die Stadt verlassen?';

  @override
  String get gamesMafiaVoteDetail =>
      'Die Stimmen bleiben bis zur Auszählung verdeckt.';

  @override
  String get gamesMafiaVoteAgain => 'Gleichstand. Noch einmal abstimmen';

  @override
  String gamesMafiaVoteAmong(String names) {
    return 'Nur zwischen $names. Steht es wieder gleich, geht niemand.';
  }

  @override
  String get gamesMafiaVoteNobody => 'Niemand';

  @override
  String get gamesMafiaVoteVoted => 'Hat abgestimmt';

  @override
  String gamesMafiaVoteCount(int count, int all) {
    return 'Abgestimmt: $count von $all';
  }

  @override
  String get gamesMafiaVerdictCounting => 'Die Stimmen werden gezählt';

  @override
  String get gamesMafiaVerdictOpen => 'Ein Zettel nach dem anderen.';

  @override
  String gamesMafiaVerdictOut(String name) {
    return '$name verlässt die Stadt';
  }

  @override
  String get gamesMafiaVerdictYou => 'Du verlässt die Stadt';

  @override
  String get gamesMafiaVerdictWord =>
      'Das letzte Wort gehört dieser Person. Lasst sie ausreden.';

  @override
  String get gamesMafiaVerdictYourWord =>
      'Das letzte Wort gehört dir. Sag es, bevor die Kerze abgebrannt ist.';

  @override
  String get gamesMafiaVerdictNobody => 'Niemand verlässt die Stadt';

  @override
  String get gamesMafiaVerdictTie => 'Es steht unentschieden.';

  @override
  String get gamesMafiaVerdictMost => 'Die meisten wollten, dass niemand geht.';

  @override
  String get gamesMafiaVerdictNone => 'Niemand hat abgestimmt.';

  @override
  String get gamesMafiaFallKilled => 'Nachts getötet';

  @override
  String get gamesMafiaFallVotedOut => 'Abgewählt';

  @override
  String get gamesMafiaFallLeft => 'Hat das Spiel verlassen';

  @override
  String get gamesMafiaFallenYou =>
      'Du bist raus. Schau und hör zu: Die Rollen der Lebenden bleiben bis zum Ende geheim.';

  @override
  String get gamesMafiaHushNight => 'Dein Mikrofon ist bis zum Morgen aus.';

  @override
  String get gamesMafiaHushFallen =>
      'Dein Mikrofon bleibt bis zum Ende der Runde aus.';

  @override
  String gamesMafiaNotesWith(String names) {
    return 'Mit dir: $names';
  }

  @override
  String get gamesMafiaNotesAlone => 'Du arbeitest allein.';

  @override
  String get gamesMafiaNotesEmpty => 'Noch keine Überprüfungen.';

  @override
  String get gamesMafiaNotesNotMafia => 'Nicht Mafia';

  @override
  String gamesMafiaNotesLastNight(String name) {
    return 'Letzte Nacht: $name. Heute muss es jemand anderes sein.';
  }

  @override
  String get gamesMafiaEndTown => 'Die Stadt gewinnt';

  @override
  String get gamesMafiaEndTownWhy => 'Kein Mafioso ist mehr übrig.';

  @override
  String get gamesMafiaEndHidden => 'Die Mafia gewinnt';

  @override
  String get gamesMafiaEndHiddenWhy =>
      'Sie sind so viele wie alle anderen, und die Stadt gehört ihnen.';

  @override
  String get gamesMafiaEndNobody => 'Niemand gewinnt';

  @override
  String get gamesMafiaEndNobodyWhy =>
      'Drei Nächte und Tage hintereinander ohne Verlust.';

  @override
  String get gamesMafiaEndRoles => 'Wer war wer';

  @override
  String get gamesMafiaEndStory => 'So lief es';

  @override
  String get gamesMafiaEndChecks => 'Dein Notizbuch';

  @override
  String get gamesMafiaStoryMet => 'Die Mafia traf sich. Alle wachten auf.';

  @override
  String get gamesMafiaStoryQuietNight => 'Alle wachten auf.';

  @override
  String get gamesMafiaStoryQuietDay => 'Die Stadt ließ alle bleiben.';

  @override
  String gamesMafiaStoryKilled(String name) {
    return '$name wachte nicht mehr auf.';
  }

  @override
  String gamesMafiaStoryVotedOut(String name) {
    return 'Die Stadt stimmte ab: $name musste gehen.';
  }

  @override
  String gamesMafiaStoryLeft(String name) {
    return '$name hat das Spiel verlassen.';
  }

  @override
  String gamesMafiaRevealCard(String name) {
    return 'Karte von $name';
  }

  @override
  String get gamesMafiaRevealAsk => 'Zeigst du deine Karte?';

  @override
  String get gamesMafiaRevealShow => 'Karte zeigen';

  @override
  String get gamesMafiaRevealHide => 'Verdeckt lassen';

  @override
  String get gamesMafiaRevealSilence =>
      'Wählst du nichts, bleibt sie verdeckt.';

  @override
  String gamesMafiaRevealChoosing(String name) {
    return '$name entscheidet, ob die Karte gezeigt wird.';
  }

  @override
  String get gamesMafiaHushLeft =>
      'Du hast die Runde verlassen. Dein Mikrofon bleibt aus, bis sie vorbei ist.';

  @override
  String get gamesWhoAnswerYes => 'Ja';

  @override
  String get gamesWhoAnswerNo => 'Nein';

  @override
  String get gamesWhoAnswerUnsure => 'Schwer zu sagen';

  @override
  String get gamesWhoAnswerYours => 'Deine Antwort';

  @override
  String get gamesWhoReady => 'Fertig';

  @override
  String gamesWhoReadyCount(int count, int all) {
    return 'Fertig: $count von $all';
  }

  @override
  String get gamesWhoOthers => 'Die anderen';

  @override
  String get gamesWhoRoster => 'Wer ist wer';

  @override
  String gamesWhoPlace(int place) {
    return 'Platz $place';
  }

  @override
  String gamesWhoStreak(int count) {
    return '$count in Folge';
  }

  @override
  String get gamesWhoGaveUp => 'Aufgegeben';

  @override
  String get gamesWhoGiveUp => 'Aufgeben';

  @override
  String get gamesWhoGiveUpTitle => 'Aufgeben?';

  @override
  String get gamesWhoGiveUpMessage =>
      'Du siehst deinen Zettel und beantwortest weiter die Fragen der anderen, bekommst in dieser Runde aber keinen Platz.';

  @override
  String get gamesWhoPass => 'Passen';

  @override
  String get gamesWhoSharing =>
      'Du teilst deinen Bildschirm, deshalb sind die Zettel gefaltet. Klappst du einen auf, sehen ihn alle.';

  @override
  String gamesWhoNoteOf(String name) {
    return 'Zettel von $name';
  }

  @override
  String get gamesWhoNoteMine => 'für dich verborgen';

  @override
  String get gamesWhoNoteFolded => 'gefaltet';

  @override
  String get gamesWhoNoteMineWhy =>
      'Alle außer dir können diesen Zettel lesen. Frag sie danach.';

  @override
  String get gamesWhoNoteCovered =>
      'Du schaust zu, deshalb bleiben die Zettel bis zum Ende der Runde gefaltet. So verrät niemand aus Versehen etwas.';

  @override
  String gamesWhoPickTitle(String name) {
    return 'Wer ist $name?';
  }

  @override
  String gamesWhoPickDetail(String name) {
    return 'Such eine Figur aus und kleb den Zettel an. Alle können ihn lesen, nur $name nicht.';
  }

  @override
  String get gamesWhoPickSearch => 'Figur suchen';

  @override
  String get gamesWhoPickSurprise => 'Überrasch mich';

  @override
  String get gamesWhoPickIdeas => 'Drei Ideen';

  @override
  String get gamesWhoPickNone => 'Hier gibt es keine Figur mit diesem Namen.';

  @override
  String gamesWhoPickWords(String text) {
    return '„$text“ aufschreiben';
  }

  @override
  String get gamesWhoPickWordsDetail => 'Nicht auf der Liste, in deinen Worten';

  @override
  String get gamesWhoPickStick => 'Ankleben';

  @override
  String get gamesWhoPickLoadFailed =>
      'Die Figuren können nicht geladen werden.';

  @override
  String gamesWhoPickedTitle(String name) {
    return '$name trägt deinen Zettel';
  }

  @override
  String get gamesWhoPickedDetail =>
      'Du kannst ihn ändern, bis alle fertig sind. Auch für dich sucht hier jemand etwas aus.';

  @override
  String get gamesWhoPickedChange => 'Andere Figur wählen';

  @override
  String get gamesWhoWaitTitle => 'Die Zettel werden geschrieben';

  @override
  String get gamesWhoWaitDetail =>
      'Alle suchen eine Figur für jemand anderen aus. Die Fragen beginnen, wenn alle Zettel kleben.';

  @override
  String get gamesWhoTurnMine => 'Du bist dran: Frag laut';

  @override
  String get gamesWhoTurnMineDetail =>
      'Stell eine Frage, auf die man mit Ja oder Nein antworten kann.';

  @override
  String get gamesWhoTurnYes => 'Die Antwort war Ja. Frag weiter.';

  @override
  String get gamesWhoTurnUnsure =>
      'Das ließ sich nicht sagen. Frag etwas anderes.';

  @override
  String gamesWhoTurnOther(String name) {
    return '$name fragt';
  }

  @override
  String get gamesWhoTurnListen => 'Hör dir die Frage an und antworte.';

  @override
  String get gamesWhoTurnAnswered =>
      'Du kannst deine Antwort ändern, bis alle geantwortet haben.';

  @override
  String get gamesWhoTurnWatch => 'Die Mitspielenden antworten.';

  @override
  String get gamesWhoGuessOpen => 'Ich weiß, wer ich bin';

  @override
  String get gamesWhoGuessTitle => 'Wer bist du?';

  @override
  String get gamesWhoGuessDetail =>
      'Liegst du falsch, ist jemand anderes dran.';

  @override
  String get gamesWhoGuessSearch => 'Dein Tipp';

  @override
  String gamesWhoGuessWords(String text) {
    return '„$text“ sagen';
  }

  @override
  String get gamesWhoGuessWordsDetail =>
      'Nicht auf der Liste, also entscheiden die anderen, ob es zählt.';

  @override
  String get gamesWhoGuessKnown => 'Du erfährst sofort, ob es stimmt.';

  @override
  String get gamesWhoGuessSay => 'Das bin ich';

  @override
  String get gamesWhoJudgeTitle => 'Zählt das?';

  @override
  String gamesWhoJudgeDetail(String name) {
    return '$name hat es anders ausgedrückt. Vergleich es mit dem Zettel.';
  }

  @override
  String get gamesWhoJudgeWatch =>
      'Die Mitspielenden vergleichen es mit dem Zettel.';

  @override
  String get gamesWhoJudgeMine => 'Die anderen entscheiden';

  @override
  String get gamesWhoJudgeMineDetail =>
      'Sie stimmen ab, ob deine Worte zum Zettel passen.';

  @override
  String get gamesWhoJudgeYes => 'Zählt';

  @override
  String get gamesWhoJudgeNo => 'Zählt nicht';

  @override
  String get gamesWhoJudgeVoted => 'Abgestimmt';

  @override
  String gamesWhoRevealSays(String guess) {
    return 'Ich bin $guess';
  }

  @override
  String gamesWhoRevealRight(String name, int place) {
    return '$name holt Platz $place';
  }

  @override
  String gamesWhoRevealRightMine(int place) {
    return 'Das bist du. Dein Platz: $place';
  }

  @override
  String gamesWhoRevealWrong(String name) {
    return 'Daneben: $name sucht weiter';
  }

  @override
  String get gamesWhoRevealWrongMine =>
      'Das bist du nicht. Weiter geht es mit jemand anderem.';

  @override
  String gamesWhoRevealNo(String name) {
    return 'Die Antwort für $name ist Nein';
  }

  @override
  String get gamesWhoRevealNoMine =>
      'Die Antwort war Nein. Jetzt ist jemand anderes dran.';

  @override
  String gamesWhoRevealGaveUp(String name) {
    return '$name gibt auf';
  }

  @override
  String get gamesWhoRevealGaveUpMine => 'Das warst du also';

  @override
  String get gamesWhoNotebookTitle => 'Mein Notizblock';

  @override
  String get gamesWhoNotebookOnly => 'Nur du siehst ihn';

  @override
  String get gamesWhoNotebookNow => 'Was fragst du?';

  @override
  String get gamesWhoNotebookUnnamed => 'Was hast du gefragt?';

  @override
  String gamesWhoNotebookNot(String guess) {
    return 'Nicht $guess';
  }

  @override
  String get gamesWhoNotebookEmpty =>
      'Hier bleiben die Antworten auf deine Fragen.';

  @override
  String gamesWhoEndFirst(String name) {
    return '$name hat es zuerst erraten';
  }

  @override
  String get gamesWhoEndFirstMine => 'Du hast es zuerst erraten';

  @override
  String get gamesWhoEndNobody => 'Niemand hat es erraten';

  @override
  String gamesWhoEndYou(String name) {
    return 'Auf deinem Zettel stand: $name.';
  }

  @override
  String get gamesWhoEndNotGuessed => 'Nicht erraten';

  @override
  String gamesWhoSharingPick(String name) {
    return 'Du teilst deinen Bildschirm, $name kann also sehen, was du aussuchst.';
  }

  @override
  String gamesWhoQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fragen',
      one: '$count Frage',
    );
    return '$_temp0';
  }

  @override
  String gamesWhoLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Fragen.',
      one: 'Noch $count Frage.',
    );
    return '$_temp0';
  }

  @override
  String gamesWhoEndAfter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nach $count Fragen',
      one: 'Nach $count Frage',
    );
    return '$_temp0';
  }

  @override
  String gamesWhoPickFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Treffer',
      one: '$count Treffer',
    );
    return '$_temp0';
  }

  @override
  String get gamesLeaveTitle => 'Spiel verlassen?';

  @override
  String get gamesLeaveMessage => 'In diese Runde kommst du nicht mehr zurück.';

  @override
  String gamesRemoveTitle(String name) {
    return '$name entfernen?';
  }

  @override
  String get gamesRemoveMessage =>
      'Zurück in diese Runde geht es dann nicht mehr.';

  @override
  String get gamesRemoveAction => 'Entfernen';

  @override
  String gamesLobbyStanding(String names) {
    return 'Noch nicht am Tisch: $names';
  }
}
