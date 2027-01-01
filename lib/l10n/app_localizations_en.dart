// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get brandingTagline => 'Voice and video chat for your community';

  @override
  String get brandingSignIn => 'Sign In';

  @override
  String brandingSignInWith(String provider) {
    return 'Sign In with $provider';
  }

  @override
  String brandingHostedBy(String community) {
    return 'Hosted by $community.';
  }

  @override
  String get signInServers => 'Servers';

  @override
  String get signInUnreachable => 'Can\'t reach the server.';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get cancel => 'Cancel';

  @override
  String get signInInBrowser => 'Continue in Your Browser…';

  @override
  String get signInAccountHelp =>
      'Your name, avatar and summons follow you everywhere.';

  @override
  String get signInOr => 'or';

  @override
  String get signInGuest => 'Join as a guest';

  @override
  String get signInGuestName => 'Your name';

  @override
  String get signInGuestHelp =>
      'Guests can talk and listen. They share video only if their invite allows it, and can’t be summoned.';

  @override
  String get signInJoining => 'Joining…';

  @override
  String get signInAsGuest => 'Continue as Guest';

  @override
  String get signInNobody => 'This server lets nobody in right now.';

  @override
  String get signInGuestsClosed => 'Guest sign-in is closed for now.';

  @override
  String get signInEncrypted => 'Calls are end-to-end encrypted.';

  @override
  String get signInNameLength => 'A name is 1 to 32 characters.';

  @override
  String get callMute => 'Mute';

  @override
  String get callUnmute => 'Unmute';

  @override
  String talkHold(String key) {
    return 'Hold $key to talk, click to mute';
  }

  @override
  String get talkHoldHere => 'Hold to talk, tap to mute';

  @override
  String get talkTalking => 'Talking';

  @override
  String get callCameraOn => 'Turn Camera On';

  @override
  String get callCameraOff => 'Turn Camera Off';

  @override
  String get callShareScreen => 'Share Screen';

  @override
  String get callStopSharing => 'Stop Sharing';

  @override
  String get callLeave => 'Leave';

  @override
  String get callServiceChannel => 'Calls';

  @override
  String get callServiceInCall => 'In a voice call';

  @override
  String get callServiceSharing => 'Sharing your screen';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsNicknames => 'Nicknames Instead of Names';

  @override
  String get settingsNicknamesDetail => 'Only you see people this way';

  @override
  String get settingsSystemDefault => 'System Default';

  @override
  String get settingsDone => 'Done';

  @override
  String chatTitle(String channel) {
    return 'Chat of $channel';
  }

  @override
  String get chatVanishes => 'Messages vanish 4 h after the last one';

  @override
  String chatClearsInHours(int hours, int minutes) {
    return 'Clears in $hours h $minutes min unless someone writes';
  }

  @override
  String chatClearsInMinutes(int minutes) {
    return 'Clears in $minutes min unless someone writes';
  }

  @override
  String get chatClose => 'Close Chat';

  @override
  String get chatEmpty => 'No messages yet. Say hi!';

  @override
  String get chatLoading => 'Loading…';

  @override
  String get chatGettingKey => 'Getting the chat key…';

  @override
  String get chatSendingPicture => 'Sending the picture…';

  @override
  String get chatPreparingPicture => 'Preparing the picture…';

  @override
  String get chatAddPicture => 'Add Picture';

  @override
  String chatMessageTo(String channel) {
    return 'Message $channel';
  }

  @override
  String get chatSend => 'Send';

  @override
  String get chatLocked =>
      'Encrypted with a key this device doesn\'t have: sent before it joined the chat.';

  @override
  String get chatGuest => 'guest';

  @override
  String get chatDeleteMessage => 'Delete Message';

  @override
  String chatMessageOptions(String name) {
    return 'Options for the message from $name';
  }

  @override
  String get chatReply => 'Reply';

  @override
  String get chatCopyText => 'Copy Text';

  @override
  String get chatOpenLink => 'Open Link';

  @override
  String get chatCopyLink => 'Copy Link';

  @override
  String get chatCopied => 'Copied.';

  @override
  String get chatPictureQuoted => 'a picture';

  @override
  String get chatSavePicture => 'Save Picture';

  @override
  String get chatPictureSaved => 'Picture saved.';

  @override
  String get chatPictureNotSaved => 'The picture could not be saved.';

  @override
  String get chatPictures => 'Pictures';

  @override
  String get chatInvalidMessage =>
      'A message is 1 to 2000 characters, without control characters.';

  @override
  String chatPictureNotSent(String reason) {
    return 'The picture didn\'t go out: $reason';
  }

  @override
  String get pictureFailed => 'Picture didn\'t load';

  @override
  String get pictureTooLarge => 'This picture is too large.';

  @override
  String get pictureUnreadable => 'This picture can\'t be read.';

  @override
  String trustNewDevice(String name) {
    return '$name joined from a new device.';
  }

  @override
  String trustMineAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new devices signed in to your account.',
      one: 'A new device signed in to your account.',
    );
    return '$_temp0';
  }

  @override
  String get trustMineChanged =>
      'Careful: a device of your account came with another key.';

  @override
  String get personKeyChanged => 'Careful: their device key has changed.';

  @override
  String get notificationOpen => 'Open';

  @override
  String get notificationChannel => 'Messages and summons';

  @override
  String notificationSummonTitle(String caller) {
    return '$caller is calling you';
  }

  @override
  String notificationSummonBody(String channel) {
    return 'Join $channel';
  }

  @override
  String get signInErrorRefused => 'Sign-in was cancelled.';

  @override
  String get signInErrorExpired => 'Sign-in took too long. Try again.';

  @override
  String get signInErrorBanned => 'This account is banned on this server.';

  @override
  String get signInErrorUnavailable =>
      'Account sign-in is not available right now.';

  @override
  String get signInErrorFailed => 'Sign-in failed. Try again.';

  @override
  String get signInErrorProviderGone =>
      'This sign-in method was turned off on this server. Choose another one.';

  @override
  String get signInErrorLinkedElsewhere =>
      'This sign-in already belongs to another account. Sign in with that account.';

  @override
  String get signInErrorLinkNeedsAccount =>
      'Sign in first, then add another sign-in method in the web client.';

  @override
  String get signInErrorDisabled =>
      'Your account is turned off at its sign-in provider. Ask whoever runs it to turn it back on.';

  @override
  String get signInNoBrowser => 'Can\'t open the browser to sign in.';

  @override
  String get signInBrowserDone =>
      'You\'re signed in. You can close this tab and go back to Wisetalk.';

  @override
  String get signInBrowserFailed =>
      'Signing in did not work. Go back to Wisetalk to try again.';

  @override
  String get updatesNotSelfUpdating =>
      'This build of Wisetalk doesn’t update itself.';

  @override
  String get updatesCannotCheck => 'Cannot check for updates. Try again later.';

  @override
  String updatesReady(String version) {
    return 'Wisetalk $version is ready: Restart to Update.';
  }

  @override
  String updatesAvailable(String version) {
    return 'Wisetalk $version is out: Update to $version.';
  }

  @override
  String updatesLatest(String version) {
    return 'Wisetalk $version is the latest.';
  }

  @override
  String get voiceMutedByModerator =>
      'A moderator muted you; only they can lift it.';

  @override
  String get voiceCameraUnavailable => 'Camera unavailable.';

  @override
  String get voiceCannotSwitchCamera => 'Cannot switch to that camera.';

  @override
  String get voiceScreenUnavailable => 'Screen sharing unavailable.';

  @override
  String get voiceServerMuted => 'A moderator muted you.';

  @override
  String voiceServerMutedBy(String by) {
    return '$by muted you.';
  }

  @override
  String get voiceServerUnmuted =>
      'A moderator lifted your mute. Unmute when you are ready.';

  @override
  String voiceServerUnmutedBy(String by) {
    return '$by lifted your mute. Unmute when you are ready.';
  }

  @override
  String voiceKicked(String reason) {
    return 'You left the channel: $reason.';
  }

  @override
  String get voiceCannotConnect => 'Cannot connect to voice.';

  @override
  String get voiceMicrophoneUnavailable =>
      'Microphone unavailable: you can listen, but not speak.';

  @override
  String get voiceCleaningFailed =>
      'Voice cleaning does not work on this computer. Simpler noise suppression is on instead.';

  @override
  String get voiceListenOnly => 'You can only listen in this channel.';

  @override
  String get videoYou => 'You';

  @override
  String connectionMilliseconds(int value) {
    return '$value ms';
  }

  @override
  String get connectionSignedOut => 'You were signed out.';

  @override
  String get apiUnreachable => 'Can\'t reach the server.';

  @override
  String get apiUnreachableCheck =>
      'Can\'t reach the server. Check the address and your connection.';

  @override
  String get apiNotWisetalk => 'That doesn\'t look like a Wisetalk server.';

  @override
  String apiRefused(int status) {
    return 'The server said no ($status).';
  }

  @override
  String get desktopComment => 'Voice and video chat for one community';

  @override
  String personYou(String name) {
    return '$name (you)';
  }

  @override
  String get personAudioVideoSettings => 'Audio and Video Settings…';

  @override
  String personVolume(int percent) {
    return 'Volume $percent%';
  }

  @override
  String get personMuteForMe => 'Mute for Me';

  @override
  String get personGuest => 'Guest';

  @override
  String get personUnmuteForMe => 'Unmute for Me';

  @override
  String get moderationServerMute => 'Server Mute';

  @override
  String get moderationLiftServerMute => 'Lift Server Mute';

  @override
  String get moderationMove => 'Move to…';

  @override
  String moderationMoveTitle(String name) {
    return 'Move $name to';
  }

  @override
  String moderationMovedYou(String by, String channel) {
    return '$by moved you to $channel.';
  }

  @override
  String get moderationKick => 'Kick from Channel';

  @override
  String moderationKickGuestTitle(String name) {
    return 'Kick $name?';
  }

  @override
  String get moderationKickGuestMessage =>
      'Guests have no account, so for a day nobody from their address can come in as a guest. If others share that address, an office for example, they are kept out too. Only an admin can lift this early.';

  @override
  String get personMakeServerAdmin => 'Make Server Admin';

  @override
  String get personRemoveServerAdmin => 'Remove Server Admin';

  @override
  String personNowAdmin(String name) {
    return '$name is now a server admin.';
  }

  @override
  String personNowMember(String name) {
    return '$name is now a member.';
  }

  @override
  String get moderationBan => 'Ban from Server…';

  @override
  String moderationBanTitle(String name) {
    return 'Ban $name?';
  }

  @override
  String moderationBanConfirm(String name) {
    return 'Ban $name from this server? Their sessions end right away.';
  }

  @override
  String get moderationBanAction => 'Ban';

  @override
  String moderationBanned(String name) {
    return '$name is banned.';
  }

  @override
  String get moderationBanGuest => 'Ban Guest for a Day…';

  @override
  String moderationBanGuestConfirm(String name) {
    return 'Remove $name and block guests from their address for a day?';
  }

  @override
  String moderationGuestBanned(String name) {
    return '$name is out; their address is blocked for a day.';
  }

  @override
  String channelMakeOwner(String channel) {
    return 'Make Owner of $channel';
  }

  @override
  String channelRemoveOwner(String channel) {
    return 'Remove as Owner of $channel';
  }

  @override
  String channelNewOwner(String name, String channel) {
    return '$name now owns $channel.';
  }

  @override
  String channelNoOwner(String channel) {
    return '$channel has no owner now.';
  }

  @override
  String spaceMakeOwner(String space) {
    return 'Make Owner of $space';
  }

  @override
  String spaceRemoveOwner(String space) {
    return 'Remove as Owner of $space';
  }

  @override
  String spaceNewOwner(String name, String space) {
    return '$name now owns $space.';
  }

  @override
  String spaceNoOwner(String space) {
    return '$space has no owner now.';
  }

  @override
  String channelAudioStereo(int kbps) {
    return 'Audio up to $kbps kbps, stereo';
  }

  @override
  String channelAudioMono(int kbps) {
    return 'Audio up to $kbps kbps, mono';
  }

  @override
  String get channelJoin => 'Join';

  @override
  String get channelOpenChat => 'Open Chat';

  @override
  String get channelOpenSettings => 'Channel Settings…';

  @override
  String get channelCopyLink => 'Copy Channel Link';

  @override
  String channelLinkCopied(String channel) {
    return 'Link to $channel copied.';
  }

  @override
  String get channelNotOpen => 'That channel is not open to you.';

  @override
  String get linkLeaveTitle => 'Leave This Call?';

  @override
  String linkLeaveMessage(String channel) {
    return 'A link leads somewhere else. Following it takes you out of the call in $channel.';
  }

  @override
  String get inviteCopyLink => 'Copy Invite Link';

  @override
  String inviteCopied(String channel) {
    return 'Invite link to $channel copied.';
  }

  @override
  String inviteCopiedWithKey(String channel) {
    return 'Invite to $channel copied. Once someone uses it, it lets anyone in for 10 minutes; unused, it lasts a day.';
  }

  @override
  String inviteCopiedRestricted(String channel) {
    return 'Invite link to $channel copied. It only works for people the channel already lets in.';
  }

  @override
  String get inviteCannotCreate => 'Cannot create an invite.';

  @override
  String get inviteWithOptions => 'Invite with Options…';

  @override
  String inviteOptionsTitle(String channel) {
    return 'Invite to $channel';
  }

  @override
  String get inviteWorks => 'Works';

  @override
  String get inviteDay => 'Until it’s used';

  @override
  String get inviteDayHint =>
      'The link works for a day. Once someone uses it, it lets anyone in for 10 minutes and then stops.';

  @override
  String inviteDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'For $count days',
      one: 'For $count day',
    );
    return '$_temp0';
  }

  @override
  String get inviteOpenHint =>
      'Anyone who has the link gets in until then, however many people use it. The web client lists a channel’s invites and revokes them.';

  @override
  String get inviteCustom => 'Until a time you choose';

  @override
  String get inviteUntil => 'Until';

  @override
  String get inviteVideo => 'Camera and screen for guests';

  @override
  String get inviteOlderServer =>
      'This server makes links for a day only: once someone uses one, it lets anyone in for 10 minutes.';

  @override
  String inviteCopiedUntil(String channel, String when) {
    return 'Invite to $channel copied. It lets anyone in until $when.';
  }

  @override
  String inviteJoined(String channel) {
    return 'You joined $channel with your microphone off.';
  }

  @override
  String get spaceNewChannel => 'New Channel in Space…';

  @override
  String get spaceOpenSettings => 'Space Settings…';

  @override
  String get spaceDelete => 'Delete Space…';

  @override
  String spaceDeleteConfirm(String space) {
    return 'Delete the space $space? Its channels move to the top level.';
  }

  @override
  String get workspaceMoveUp => 'Move Up';

  @override
  String get workspaceMoveDown => 'Move Down';

  @override
  String get workspaceCannotReorder => 'Cannot reorder.';

  @override
  String channelSettingsKbps(int kbps) {
    return '$kbps kbps';
  }

  @override
  String channelSettingsKbpsSpeech(int kbps) {
    return '$kbps kbps (speech)';
  }

  @override
  String channelSettingsKbpsMusic(int kbps) {
    return '$kbps kbps (music)';
  }

  @override
  String get createNewChannel => 'New Channel';

  @override
  String get createNewSpace => 'New Space';

  @override
  String get createSubmit => 'Create';

  @override
  String get createChannel => 'Channel';

  @override
  String get createSpace => 'Space';

  @override
  String get createChannelHint =>
      'A voice room people join, with its own chat.';

  @override
  String get createSpaceHint => 'A folder that groups channels in the sidebar.';

  @override
  String get createChannelPlaceholder => 'Team Blue';

  @override
  String get channelSettingsTitle => 'Channel Settings';

  @override
  String get channelSettingsOwnerHint =>
      'The owner manages this channel. Only admins choose who owns it.';

  @override
  String channelSettingsDeleteConfirm(String name) {
    return 'Delete $name? Everyone inside is dropped.';
  }

  @override
  String get channelSettingsPeopleAndSound => 'People and Sound';

  @override
  String get channelSettingsMaxPeople => 'Max People';

  @override
  String get channelSettingsNoLimit => 'No limit';

  @override
  String get channelSettingsAudioQuality => 'Audio Quality';

  @override
  String get channelSettingsStereo => 'Stereo';

  @override
  String get channelSettingsDelete => 'Delete Channel…';

  @override
  String get manageSpace => 'Space';

  @override
  String get manageOwner => 'Owner';

  @override
  String get manageAccess => 'Access';

  @override
  String get spaceSettingsTitle => 'Space Settings';

  @override
  String get spaceSettingsOwnerHint =>
      'The owner manages the space and every channel in it. Only admins choose who owns it.';

  @override
  String get accessAccountsOnly => 'Accounts Only';

  @override
  String get accessAccountsOnlyDetail =>
      'Everyone with an account, guests who have one too. To keep them out, use Whitelist Only.';

  @override
  String get accessWhitelistOnly => 'Whitelist Only';

  @override
  String get accessHidden => 'Hidden';

  @override
  String get accessHiddenDetail => 'Invisible to those who may not enter';

  @override
  String get accessFromSpace => 'Set by the space';

  @override
  String summonsTitle(String channel) {
    return 'Summon to $channel';
  }

  @override
  String get summonsSummon => 'Summon';

  @override
  String get summonsNickname => 'Nickname';

  @override
  String get summonsNoMatch => 'Nobody matching who could come here.';

  @override
  String get summonsHint =>
      'They get a notification that you are waiting. Once per 5 minutes per person.';

  @override
  String get summonsSearchFailed => 'Cannot search.';

  @override
  String get manageDeviceKey => 'Device Key';

  @override
  String manageDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get manageDelete => 'Delete';

  @override
  String get manageSave => 'Save';

  @override
  String get manageName => 'Name';

  @override
  String get manageNone => 'None';

  @override
  String get manageNobody => 'Nobody';

  @override
  String get manageSomeoneElse => 'Someone else';

  @override
  String get manageWhitelistInWeb =>
      'Edit the whitelist in the web client for now.';

  @override
  String get channelSettingsLimitHint =>
      'When the channel is full, only people who manage it can still join. From 1 to 99 people, or no limit.';

  @override
  String get spaceSettingsAccessHint =>
      'These limits apply to every channel in the space; a channel can only add its own. Edit the whitelist in the web client for now.';

  @override
  String get accessWhitelistOnlyListDetail =>
      'Only the people and roles on its list';

  @override
  String get summonsWho => 'Who?';

  @override
  String get settingsPictures => 'Pictures';

  @override
  String get profileAddPicture => 'Add Picture…';

  @override
  String get profileChangePicture => 'Change Picture…';

  @override
  String get profileRemovePicture => 'Remove Picture';

  @override
  String get profileUploadFailed => 'Cannot upload the picture.';

  @override
  String get profileRemoveFailed => 'Cannot remove the picture.';

  @override
  String get saveFailed => 'Cannot save.';

  @override
  String get settingsAudioVideo => 'Audio and Video';

  @override
  String get settingsMicrophone => 'Microphone';

  @override
  String get settingsCamera => 'Camera';

  @override
  String get settingsOutput => 'Output';

  @override
  String get settingsSpeakerphone => 'Speakerphone';

  @override
  String get settingsSpeakerphoneDetail =>
      'When off, calls play in the earpiece. A connected headset always comes first.';

  @override
  String get microphoneMode => 'Microphone Mode';

  @override
  String get microphoneOpen => 'Open';

  @override
  String get microphonePush => 'Push to Talk';

  @override
  String get microphonePushHint =>
      'Hold the talk key while you speak. You choose it under Shortcuts.';

  @override
  String get microphonePushHintTouch =>
      'Hold the microphone button while you speak. A tap mutes you.';

  @override
  String get settingsVoiceProcessing => 'Voice Processing';

  @override
  String get settingsVoiceProcessingOff => 'Off';

  @override
  String get settingsVoiceProcessingStandard => 'Standard';

  @override
  String get settingsVoiceProcessingIsolation => 'Voice Isolation';

  @override
  String get settingsVoiceProcessingOffHint =>
      'The best sound, but wear headphones: without echo cancellation others hear themselves through your speakers.';

  @override
  String get settingsVoiceProcessingStandardHint =>
      'Removes background noise and echo.';

  @override
  String get settingsVoiceProcessingIsolationHint =>
      'Removes noise and echo, and holds back other people nearby while you are silent. While you speak, they may still be heard.';

  @override
  String get settingsCues => 'Owl Sounds';

  @override
  String get settingsCuesDetail =>
      'An owl hoots when someone comes or goes, and when something happens in a game. Shortcuts tick';

  @override
  String get settingsHowly => 'Howly’s Voice';

  @override
  String get settingsHowlyDetail =>
      'The owl who hosts the games. Without her voice you only read what she says';

  @override
  String get settingsHowlyVolume => 'Volume';

  @override
  String get settingsHowlyLanguage => 'Language';

  @override
  String get settingsHowlyFollows => 'As the interface';

  @override
  String get aboutHowly =>
      'Howly’s voice is synthetic, made with Qwen3-TTS (Apache-2.0). It is nobody’s real voice.';

  @override
  String get gamesHowlyName => 'Howly';

  @override
  String get gamesHowlyOpen => 'Howly, your host';

  @override
  String get gamesHowlyRepeat => 'Say It Again';

  @override
  String get gamesHowlyVoice => 'Voice';

  @override
  String get settingsPingAndLoss => 'Show Ping and Loss';

  @override
  String get settingsPingAndLossDetail =>
      'Next to the connection icon in a call';

  @override
  String get deviceTestMicrophone => 'Test Microphone';

  @override
  String get deviceTestMicrophoneDetail => 'Say something, and the bar moves';

  @override
  String get deviceTestLevel => 'Microphone level';

  @override
  String get deviceTestRecord => 'Record 5 Seconds and Listen';

  @override
  String get deviceTestRecording => 'Recording, say something…';

  @override
  String get deviceTestPlaying => 'Playing it back…';

  @override
  String get deviceTestSound => 'Play Test Sound';

  @override
  String get deviceTestCamera => 'Test Camera';

  @override
  String get deviceTestPreview => 'Your camera';

  @override
  String get deviceTestHint =>
      'Nothing you say or show here leaves this device, and the test ends when you close Settings.';

  @override
  String get deviceTestInCall =>
      'Leave the call to test your microphone, speakers and camera.';

  @override
  String get deviceTestMicrophoneFailed =>
      'The microphone can’t be used. Check that it is plugged in and that the system lets Wisetalk use it.';

  @override
  String get deviceTestListenFailed =>
      'The recording didn’t work. Try again or choose another output.';

  @override
  String get deviceTestSoundFailed =>
      'The sound didn’t play. Choose another output.';

  @override
  String get deviceTestCameraFailed =>
      'The camera can’t be used. Check that it is plugged in, that no other app has it, and that the system lets Wisetalk use it.';

  @override
  String get settingsSignInMethods => 'Sign-in Methods';

  @override
  String get settingsSignInMethodsHint =>
      'Add or remove them in the web client.';

  @override
  String get summonsHeader => 'Summons';

  @override
  String get summonsAllow => 'Others May Summon Me';

  @override
  String get settingsNotificationsHere => 'Notifications on This Device';

  @override
  String get settingsNotificationsHint =>
      'Shown while Wisetalk is in the background.';

  @override
  String get settingsNotifyMessages => 'New Messages';

  @override
  String get settingsNotifyMessagesDetail =>
      'In your call’s chat and chats you opened';

  @override
  String get settingsNotifySummons => 'Summons';

  @override
  String get settingsNotifySummonsDetail =>
      'When someone calls you into a channel';

  @override
  String get settingsStayConnected => 'Stay Connected';

  @override
  String get settingsStayConnectedDetail =>
      'Summons arrive while Wisetalk is closed';

  @override
  String get settingsStayConnectedHint =>
      'Wisetalk keeps one quiet connection and a notification of its own. Some phones put it to sleep anyway: on Samsung, keep it out of Sleeping apps; on Xiaomi, turn on Autostart.';

  @override
  String get settingsStayConnectedSteps => 'Steps for This Phone';

  @override
  String get settingsKeepRunning => 'Keep Running When Closed';

  @override
  String get settingsKeepRunningHint =>
      'Closing the window then only hides it: calls and notifications go on. Open Wisetalk again from the tray or from your list of apps.';

  @override
  String get trayOpen => 'Open Wisetalk';

  @override
  String get trayQuit => 'Quit Wisetalk';

  @override
  String get stayConnectedTitle => 'Wisetalk is connected';

  @override
  String stayConnectedBody(String server) {
    return 'Waiting for summons from $server';
  }

  @override
  String get stayConnectedChannel => 'Staying connected';

  @override
  String get batteryTitle => 'Let Wisetalk Stay Connected?';

  @override
  String get batteryBody =>
      'Android puts apps to sleep to save battery, and a summons would wait until you open Wisetalk. Let it stay out of battery optimization: it keeps one quiet connection, a few kilobytes an hour.';

  @override
  String get batteryLater => 'Not Now';

  @override
  String get batteryContinue => 'Continue';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsCrashReports => 'Send Crash Reports';

  @override
  String get settingsCrashReportsHint =>
      'When something in Wisetalk breaks, tell its developers what broke and where in the code. Never your messages, names, keys or servers.';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsShortcuts => 'Shortcuts';

  @override
  String get settingsShortcutsRecording =>
      'Press the new keys. Backspace removes the shortcut, Esc keeps it.';

  @override
  String get settingsShortcutsGlobal =>
      'In a call they work whatever app is in front, otherwise in Wisetalk’s window. Click one to change it.';

  @override
  String get settingsShortcutsWayland =>
      'On Wayland they work only while Wisetalk’s window is in front. Click one to change it.';

  @override
  String get settingsShortcutPressKeys => 'Press keys…';

  @override
  String get settingsShortcutNone => 'None';

  @override
  String settingsShortcutTaken(String keys, String action) {
    return '$keys is already $action.';
  }

  @override
  String get settingsSystemShortcuts => 'Shortcuts in Any App';

  @override
  String get settingsSystemShortcutsHint =>
      'In a call they work whatever app is in front. Your system assigns the keys and keeps them in its own settings.';

  @override
  String get settingsSystemShortcutsTalk =>
      'On GNOME, any other key you press while holding the talk key closes the microphone.';

  @override
  String get settingsSystemShortcutsSetUp => 'Set Up…';

  @override
  String get settingsSystemShortcutsChange => 'Change in System Settings…';

  @override
  String get shortcutTalk => 'Talk Key';

  @override
  String get shortcutToggleMute => 'Microphone On or Off';

  @override
  String get shortcutToggleAway => 'Away or Back';

  @override
  String get shortcutMute => 'Microphone Off';

  @override
  String get shortcutUnmute => 'Microphone On';

  @override
  String get shortcutUnusableKey => 'That key can’t be used for a shortcut.';

  @override
  String shortcutTyping(String first, String second) {
    return 'Add $first or $second, or use F1 to F24.';
  }

  @override
  String shortcutReserved(String keys) {
    return '$keys belongs to the system or to every app.';
  }

  @override
  String get sheetDiscardTitle => 'Discard Changes?';

  @override
  String get sheetDiscardMessage => 'What you changed here is not saved yet.';

  @override
  String get sheetDiscard => 'Discard';

  @override
  String get sheetKeepEditing => 'Keep Editing';

  @override
  String serversRemoveTitle(String server) {
    return 'Remove $server?';
  }

  @override
  String get serversRemoveMessage =>
      'This device signs out of it and forgets it. You can add it again with its address.';

  @override
  String get serversRemove => 'Remove';

  @override
  String get serversAddressHelp =>
      'Ask whoever runs your community for its address.';

  @override
  String get serversConnecting => 'Connecting…';

  @override
  String get serversConnect => 'Connect';

  @override
  String get serversWhich => 'Which server is your community on?';

  @override
  String get serversYours => 'Your Servers';

  @override
  String get serversAddMenu => 'Add a Server…';

  @override
  String get serversAddTitle => 'Add a Server';

  @override
  String get serversBadAddress =>
      'Type the address of a server, like talk.example.com.';

  @override
  String get serversTooNew =>
      'This server is newer than this app. Update Wisetalk to join it.';

  @override
  String get serversTooOld =>
      'This server runs an older Wisetalk. Ask its admins to update it.';

  @override
  String serversTooOldVersion(String version) {
    return 'This server runs an older Wisetalk ($version). Ask its admins to update it.';
  }

  @override
  String get serversAddress => 'Address';

  @override
  String get serversMore => 'More';

  @override
  String get serversRemoveServer => 'Remove Server';

  @override
  String get channelSomeChannel => 'a channel';

  @override
  String workspaceMessageTitle(String name, String channel) {
    return '$name in $channel';
  }

  @override
  String get workspaceMessageEncrypted => 'Wrote an encrypted message.';

  @override
  String get workspaceMessagePicture => 'Sent a picture.';

  @override
  String summonPushed(String name) {
    return '$name got a notification.';
  }

  @override
  String get summonPushedSomeone => 'They got a notification.';

  @override
  String summonNotPushed(String name) {
    return 'Summoned $name. They have notifications off, so only an open Wisetalk shows it.';
  }

  @override
  String get summonNotPushedSomeone =>
      'Summoned. They have notifications off, so only an open Wisetalk shows it.';

  @override
  String summonReceived(String from, String channel) {
    return '$from summons you to $channel.';
  }

  @override
  String get workspaceRoleChangedOwner => 'Your server role is now owner.';

  @override
  String get workspaceRoleChangedAdmin => 'Your server role is now admin.';

  @override
  String get workspaceRoleChangedModerator =>
      'Your server role is now moderator.';

  @override
  String get workspaceRoleChangedMember => 'Your server role is now member.';

  @override
  String get workspaceRoleChangedGuest => 'Your server role is now guest.';

  @override
  String get takeOverTitle => 'Join from This Device?';

  @override
  String takeOverSameChannel(String channel) {
    return 'You’re already in $channel on another device or tab. Joining $channel here takes you out of the call there.';
  }

  @override
  String takeOverOtherChannel(String there, String here) {
    return 'You’re in $there on another device or tab. Joining $here here takes you out of the call there.';
  }

  @override
  String get takeOverElsewhere =>
      'You’re in a call on another device or tab. Joining here takes you out of the call there.';

  @override
  String get takeOverJoinHere => 'Join Here';

  @override
  String get workspaceShowChannels => 'Show channels';

  @override
  String get workspaceHideChannels => 'Hide channels';

  @override
  String workspaceInVoice(int count) {
    return '$count in voice';
  }

  @override
  String get workspaceCreateTitle => 'New Channel or Space';

  @override
  String get workspaceStatusConnecting => 'Connecting…';

  @override
  String get workspaceStatusOffline => 'Offline…';

  @override
  String get workspaceEmptyAdmin =>
      'No channels yet. Create one with the + button.';

  @override
  String get workspaceEmpty => 'No channels yet. An admin can add some.';

  @override
  String get workspaceMore => 'More';

  @override
  String get workspaceCheckForUpdates => 'Check for Updates';

  @override
  String get workspaceChangeServer => 'Change Server';

  @override
  String get workspaceSignOut => 'Sign Out';

  @override
  String get personMutedForYou => 'Muted for you';

  @override
  String get awayTitle => 'Away';

  @override
  String get awayDescription => 'Away: microphone and sound off';

  @override
  String get handRaise => 'Raise Hand';

  @override
  String get handLower => 'Lower Hand';

  @override
  String get handRaised => 'Hand raised';

  @override
  String get callMutedByModerator => 'Muted by a moderator';

  @override
  String workspaceDrag(String name) {
    return 'Drag $name';
  }

  @override
  String get workspaceDropEndHint => 'Drop here for the end of the list';

  @override
  String workspaceUpdateDownloaded(String version) {
    return 'Wisetalk $version is downloaded';
  }

  @override
  String workspaceUpdateOut(String version) {
    return 'Wisetalk $version is out';
  }

  @override
  String get workspaceRestartToUpdate => 'Restart to Update';

  @override
  String workspaceUpdateTo(String version) {
    return 'Update to $version';
  }

  @override
  String get workspaceWelcomeTitle => 'Pick a Voice Channel';

  @override
  String get workspaceWelcomeHint => 'Click a channel to join.';

  @override
  String get callJoining => 'Joining…';

  @override
  String get callWaitingForKey => 'Waiting for the call key…';

  @override
  String get callEncrypted => 'End-to-end encrypted';

  @override
  String videoScreen(String name) {
    return '$name · screen';
  }

  @override
  String get videoSharing => 'You’re sharing your screen';

  @override
  String videoPage(int page, int pages) {
    return 'Page $page of $pages';
  }

  @override
  String get videoPagePrevious => 'Previous Page';

  @override
  String get videoPageNext => 'Next Page';

  @override
  String get videoFullScreen => 'Full Screen';

  @override
  String get videoExitFullScreen => 'Exit Full Screen';

  @override
  String get videoFloat => 'Show Over Other Apps';

  @override
  String get videoDock => 'Back to Wisetalk';

  @override
  String get videoFloatByHand =>
      'To keep it above other windows, right-click the title bar and turn on Always on Top.';

  @override
  String get connectionExcellent => 'Excellent';

  @override
  String get connectionGood => 'Good';

  @override
  String get connectionPoor => 'Poor';

  @override
  String get connectionLost => 'Lost';

  @override
  String get connectionChecking => 'Checking';

  @override
  String connectionStatus(String quality) {
    return 'Connection: $quality';
  }

  @override
  String get connectionLabel => 'Connection';

  @override
  String connectionShort(String ping, String loss) {
    return '$ping · $loss loss';
  }

  @override
  String connectionPingLoss(String ping, String loss) {
    return 'Ping $ping, loss $loss';
  }

  @override
  String get connectionPing => 'Ping';

  @override
  String get connectionOutgoingLoss => 'Outgoing Loss';

  @override
  String get connectionIncomingLoss => 'Incoming Loss';

  @override
  String get connectionJitter => 'Jitter';

  @override
  String get connectionMicrophone => 'Microphone';

  @override
  String get connectionNotSending => 'Not sending';

  @override
  String connectionKilobits(int value) {
    return '$value kbps';
  }

  @override
  String get screenShareTitle => 'Share Your Screen';

  @override
  String get screenShareAction => 'Share';

  @override
  String get screenShareBestFor => 'Best For';

  @override
  String get screenShareAndroidHint =>
      'Android asks next whether to share the entire screen or one app.';

  @override
  String get screenShareWaylandHint =>
      'Your system asks which screen or window to share.';

  @override
  String get screenShareText => 'Text and Slides';

  @override
  String get screenShareTextDetail => 'Sharp and light: a few frames a second.';

  @override
  String get screenShareMotion => 'Video and Games';

  @override
  String get screenShareMotionDetail =>
      'Smooth: 30 frames a second, heavier on both ends.';

  @override
  String get screenShareSource => 'Screen or Window';

  @override
  String get screenShareSound => 'Share Sound';

  @override
  String get screenShareSoundWindow => 'Only this window\'s app.';

  @override
  String get screenShareSoundScreen => 'Everything you hear, without the call.';

  @override
  String get screenShareSoundAny =>
      'A window\'s app, or for a screen everything you hear, without the call.';

  @override
  String get screenShareSoundPhone =>
      'Everything the phone plays, without the call. Some apps don\'t allow it.';

  @override
  String get screenShareListFailed => 'Can\'t list screens and windows.';

  @override
  String get screenShareChooseTitle => 'Choose a Screen';

  @override
  String get screenShareChooseHint =>
      'Pick the screen to share in your system\'s window. Wisetalk will keep using it until it restarts. To be asked every time and to share single windows, install the PipeWire plugin for GStreamer.';

  @override
  String get soundStream => 'Stream Sound…';

  @override
  String get soundStop => 'Stop Streaming Sound';

  @override
  String get soundEnd => 'Stop';

  @override
  String soundTaken(String name) {
    return '$name is streaming sound already.';
  }

  @override
  String get soundTitle => 'Stream Sound';

  @override
  String get soundStart => 'Stream';

  @override
  String get soundPrograms => 'Playing Now';

  @override
  String get soundOpenPrograms => 'Open Programs';

  @override
  String get soundEverything => 'Everything but Wisetalk';

  @override
  String get soundNothing =>
      'No program is playing. Start one and it will show up here.';

  @override
  String get soundHint =>
      'Wear headphones, or your microphone will pick the sound up again. Others hear the program as loud as its own volume is set.';

  @override
  String get soundHintMac =>
      'On a Mac the sound goes out in mono. While your microphone is on, it is mixed into your voice, and others can’t turn it down separately. macOS must allow Wisetalk to record the screen.';

  @override
  String get soundName => 'What’s playing';

  @override
  String get soundOptional => 'Optional';

  @override
  String get soundScreenFirst =>
      'Your screen already goes out with its sound. Stop sharing it first.';

  @override
  String get soundFailed => 'Cannot stream the sound.';

  @override
  String get soundQuit =>
      'The program has quit, so your sound stream has ended.';

  @override
  String get soundEnded => 'Your sound stream has ended.';

  @override
  String get soundStrip => 'Sound stream';

  @override
  String soundStreams(String name) {
    return '$name is streaming sound';
  }

  @override
  String get soundYours => 'You are streaming sound';

  @override
  String get soundMark => 'Streaming sound';

  @override
  String get soundVolume => 'Volume of the stream';

  @override
  String get soundMute => 'Mute the Stream for Me';

  @override
  String get soundUnmute => 'Unmute the Stream for Me';

  @override
  String get problemOnlyManagersStreamSound =>
      'Only people who manage the channel stream sound into it.';

  @override
  String get problemSoundTitleLength => 'A title is at most 60 characters.';

  @override
  String get problemNotSignedIn => 'You’re not signed in.';

  @override
  String get problemAccountRequired => 'Sign in with an account first.';

  @override
  String get problemAccountBanned => 'This account is banned.';

  @override
  String get problemSignedOutByProvider =>
      'Your sign-in provider signed you out. Sign in again.';

  @override
  String get problemServiceAccount =>
      'This token belongs to a service, not a person. Sign in with your own account.';

  @override
  String get problemSignInUnavailable =>
      'The sign-in provider isn’t answering. Try again in a minute.';

  @override
  String get problemLastIdentity =>
      'This is your only way to sign in. Add another one in the web client before removing it.';

  @override
  String get problemSignInCodeInvalid =>
      'This sign-in code is no longer valid. Sign in again.';

  @override
  String get problemBrowserCheckMissing =>
      'The browser check is missing. Reload and try again.';

  @override
  String get problemBrowserCheckFailed =>
      'The browser check failed. Reload and try again.';

  @override
  String get problemBrowserCheckExpired =>
      'The browser check expired. Try again.';

  @override
  String get problemGuestSignInClosed =>
      'Guest sign-in is closed right now. Sign in with an account.';

  @override
  String get problemGuestAddressBlocked =>
      'Guests from this address are blocked for a while.';

  @override
  String get problemTooManyGuests =>
      'Too many guests right now. Try again later or sign in with an account.';

  @override
  String get problemTooManyGuestSignIns =>
      'Too many guest sign-ins from this address. Try again later.';

  @override
  String get problemNameBelongsToAccount => 'This name belongs to an account.';

  @override
  String get problemAccountsCantBeGuests => 'Accounts can’t be guests.';

  @override
  String get problemNoSuchAccount => 'This account doesn’t exist.';

  @override
  String get problemNoSuchChannel => 'This channel doesn’t exist any more.';

  @override
  String get problemNoSuchSpace => 'This space doesn’t exist any more.';

  @override
  String get problemNoSuchEmoji => 'This emoji doesn’t exist.';

  @override
  String get problemNoSuchGuest => 'This guest isn’t online any more.';

  @override
  String get problemNoSuchPicture => 'This picture is gone.';

  @override
  String get problemNoSuchMessage => 'This message is gone.';

  @override
  String get problemNoAvatar => 'There’s no avatar.';

  @override
  String get problemNotBanned => 'This account isn’t banned.';

  @override
  String get problemDisplayNameLength => 'A name is 1 to 32 characters.';

  @override
  String get problemChannelNameLength =>
      'A channel name is 1 to 64 characters.';

  @override
  String get problemSpaceNameLength => 'A space name is 1 to 64 characters.';

  @override
  String get problemEmojiNameInvalid =>
      'An emoji name is 2 to 32 of a–z, 0–9 and _.';

  @override
  String get problemIconInvalid => 'An icon is one emoji or a :custom_emoji:.';

  @override
  String get problemBrandingInvalid =>
      'Names are up to 40 characters, the tagline up to 120, without control characters.';

  @override
  String get problemChannelLimitInvalid =>
      'A channel holds 1 to 99 people, or has no limit.';

  @override
  String get problemBitrateInvalid =>
      'The audio bitrate must be 6 to 510 kbit/s.';

  @override
  String get problemPictureType => 'The picture must be PNG, JPEG or WebP.';

  @override
  String get problemAvatarTooLarge => 'The picture is larger than 256 KB.';

  @override
  String get problemEmojiTooLarge => 'The picture is larger than 128 KB.';

  @override
  String get problemChatPictureTooLarge => 'A picture can be up to 20 MB.';

  @override
  String get problemPictureIdTaken => 'This picture is already there.';

  @override
  String get problemChatFullOfPictures =>
      'This chat holds too many pictures until it clears.';

  @override
  String get problemTooManyPictures =>
      'That’s a lot of pictures. Wait a little.';

  @override
  String get problemManageNotPerRole => 'Managing can’t be given per role.';

  @override
  String get problemOwnersHaveEveryPermission =>
      'Owners and admins always have every permission.';

  @override
  String get problemOneOverridePerRole => 'Only one rule per role.';

  @override
  String get problemWhitelistUnknownAccount =>
      'The whitelist names an account that doesn’t exist.';

  @override
  String get problemGuestsNeverWhitelisted =>
      'Guests can never pass a whitelist.';

  @override
  String get problemPushSubscriptionInvalid =>
      'The browser sent a broken notification subscription.';

  @override
  String get problemPushEndpointNotPublic =>
      'The notification address must be a public HTTPS address.';

  @override
  String get problemNotAllowedInChannel =>
      'You may not do this in this channel.';

  @override
  String get problemMayNotEnter => 'You may not enter this channel.';

  @override
  String get problemTheyMayNotEnter => 'They may not enter this channel.';

  @override
  String get problemMayNotModerate => 'You may not moderate this channel.';

  @override
  String get problemCantModerateYourself => 'You can’t moderate yourself.';

  @override
  String get problemModerateRank =>
      'You may not moderate someone of your rank or above.';

  @override
  String get problemBanRank => 'You may not ban someone of your rank or above.';

  @override
  String get problemRoleRank =>
      'You may only give roles below yours to people below you.';

  @override
  String get problemOnlyAdminsManageServer =>
      'Only server owners and admins manage the server.';

  @override
  String get problemOnlyAdminsManageBans =>
      'Only server owners and admins manage bans.';

  @override
  String get problemOnlyAdminsManageEmoji =>
      'Only server owners and admins manage custom emoji.';

  @override
  String get problemOnlyAdminsManageSpaces =>
      'Only server owners and admins manage spaces.';

  @override
  String get problemOnlyAdminsChooseChannelOwners =>
      'Only server owners and admins choose channel owners.';

  @override
  String get problemOnlyAdminsChooseSpaceOwners =>
      'Only server owners and admins choose space owners.';

  @override
  String get problemOnlySpaceManagersManageSpace =>
      'Only admins and the space’s owner manage it.';

  @override
  String get problemOnlySpaceManagersCreateChannels =>
      'Only admins, and space owners in their space, may create channels.';

  @override
  String get problemMoveIntoOwnSpace =>
      'You may only move channels into a space you manage.';

  @override
  String get problemOnlyModeratorsInvite =>
      'Only people who may moderate the channel hand out invites.';

  @override
  String get problemGuestsCantCreateChannels =>
      'Guests may not create channels.';

  @override
  String get problemGuestsCantInvite => 'Guests can’t invite.';

  @override
  String get problemGuestsCantBan => 'Guests can’t ban.';

  @override
  String get problemGuestsCantGetNotifications =>
      'Guests can’t get notifications.';

  @override
  String get problemGuestsHaveNoAvatar => 'Guests have no avatar.';

  @override
  String get problemNotYourDevice => 'That isn’t your device.';

  @override
  String get problemDeviceOfAnotherAccount =>
      'This device belongs to another account.';

  @override
  String get problemOwnMessagesOnly => 'You may only delete your own messages.';

  @override
  String get problemChannelFull => 'This channel is full.';

  @override
  String get problemInviteUsed =>
      'This invite no longer works. Ask for a new one.';

  @override
  String get problemTooManyInvites =>
      'Too many open invites. Revoke some, or wait until they expire.';

  @override
  String get problemInviteUntilInvalid =>
      'An invite works until a time within the next 30 days.';

  @override
  String get problemNoSuchInvite => 'This invite is already gone.';

  @override
  String get problemInviteRevoked => 'The invite you came in with was revoked.';

  @override
  String get problemJoinChannelFirst => 'Join the channel first.';

  @override
  String get problemNotInVoice => 'You’re not in a voice channel.';

  @override
  String get problemNotInThatChannel => 'You’re not in that channel.';

  @override
  String get problemPersonNotInYourChannel =>
      'That person isn’t in your channel.';

  @override
  String get problemPersonNotInCall =>
      'That person isn’t in this channel’s call.';

  @override
  String get problemMoveUnsupported =>
      'Their app can’t be moved, it needs an update first.';

  @override
  String get problemDeviceNotInChannel => 'That device isn’t in the channel.';

  @override
  String get problemDeviceNotOnline =>
      'That device isn’t online or may not enter.';

  @override
  String get problemVoiceNotConfigured => 'Voice isn’t set up on this server.';

  @override
  String get problemSummonNeedsAccount => 'Sign in with an account to summon.';

  @override
  String get problemCantSummonYourself => 'You can’t summon yourself.';

  @override
  String get problemAlreadyHere => 'They’re already here.';

  @override
  String get problemSummonsOff => 'They turned summons off.';

  @override
  String get problemSummonedRecently =>
      'You summoned them less than 5 minutes ago.';

  @override
  String get problemMessageLength => 'A message is 1 to 2000 characters.';

  @override
  String get problemUploadPictureFirst => 'The picture didn’t upload.';

  @override
  String get problemPictureNotAccepted =>
      'This chat doesn’t take this picture.';

  @override
  String get problemChatHasNoKey => 'This chat has no key yet.';

  @override
  String get problemNobodyHasChatKey => 'Nobody online has this chat’s key.';

  @override
  String get problemNotCurrentChatKey => 'That isn’t the chat’s current key.';

  @override
  String get problemChatKeyChanged => 'The chat’s key changed. Try again.';

  @override
  String get problemEnvelopesForAnotherKey =>
      'The keys were sealed for another chat key.';

  @override
  String get problemSealForYourself => 'Seal the key for yourself too.';

  @override
  String get problemSealDeviceCount => 'A key is sealed for 1 to 1000 devices.';

  @override
  String get problemNoLongerAllowed =>
      'You no longer have access to this channel.';

  @override
  String get problemJoinedElsewhere => 'You joined from another device.';

  @override
  String problemKickedBy(String by) {
    return '$by removed you from the channel.';
  }

  @override
  String problemGuestRemovedBy(String by) {
    return '$by removed you. Guests from your address are blocked for a day.';
  }

  @override
  String get problemBannedFromServer => 'You’re banned from this server.';

  @override
  String get problemGuestSignInClosedByAdmin =>
      'An admin closed guest sign-in.';

  @override
  String get problemHelloFirst =>
      'The connection wasn’t ready. Reload the page.';

  @override
  String get problemUnreadableCommand =>
      'The server couldn’t read that. Reload the page.';

  @override
  String get problemUnsupportedProtocol =>
      'This version of Wisetalk is too old for the server. Reload the page.';

  @override
  String get problemSlowDown => 'Slow down a little.';

  @override
  String get problemTooManyCommands =>
      'Too many actions at once. Slow down a little.';

  @override
  String get problemGone => 'That’s gone.';

  @override
  String get problemInternal => 'Something went wrong on the server.';

  @override
  String get problemTooLarge => 'That’s too big to send.';

  @override
  String get problemUnavailable =>
      'The server isn’t answering. Try again in a minute.';

  @override
  String get secretsUnavailable =>
      'Wisetalk can’t open your system’s password storage, where it keeps your servers and keys. Unlock it or restart your device, then try again.';

  @override
  String get signOutFailed =>
      'You’re still signed in here. Wisetalk can’t reach the server or open your system’s password storage. Check your connection or unlock the storage, then try again.';

  @override
  String get gamesSpy => 'Spy';

  @override
  String get gamesSpyAbout =>
      'Everybody has the same word except the spy, who bluffs and wants somebody innocent convicted.';

  @override
  String get gamesMafia => 'Mafia';

  @override
  String get gamesMafiaAbout =>
      'By night the mafia picks a victim. By day everybody talks and votes on who the mafia is.';

  @override
  String get gamesWhoAmI => 'Who Am I';

  @override
  String get gamesWhoAmIAbout =>
      'You see everybody’s character but your own, and find out who you are with yes-or-no questions.';

  @override
  String get gamesStart => 'Start a Game…';

  @override
  String get gamesEnd => 'End the Game';

  @override
  String get gamesEndTitle => 'End the Game?';

  @override
  String get gamesEndMessage =>
      'The round stops here for everybody, and nobody wins it.';

  @override
  String gamesPlayedHere(String game) {
    return 'Game on: $game';
  }

  @override
  String get gamesHushed => 'The game keeps your microphone off for now';

  @override
  String gamesTable(String game) {
    return 'Table: $game';
  }

  @override
  String gamesRound(int count) {
    return 'Round $count';
  }

  @override
  String get gamesWatching =>
      'You are watching. The cards stay secret until the round is over, and then you can sit down for the next one.';

  @override
  String gamesTimeLeft(String time) {
    return 'Time left: $time';
  }

  @override
  String get gamesTenSeconds => 'Ten seconds left';

  @override
  String gamesVotedBy(String names) {
    return 'Votes from $names';
  }

  @override
  String get gamesCardYours => 'Your card';

  @override
  String get gamesCardPeek => 'Hold to peek, tap to turn over';

  @override
  String get gamesCardCover => 'Tap to cover it again';

  @override
  String get gamesCardSharing =>
      'You are sharing your screen: others may see your card';

  @override
  String get gamesSeatYou => 'You';

  @override
  String get gamesSeatSeated => 'At the table';

  @override
  String get gamesSeatWatching => 'Watching';

  @override
  String get gamesSeatDropped =>
      'Lost the connection, the seat is kept for a minute';

  @override
  String get gamesSeatGone => 'Left the game';

  @override
  String get gamesLobbyReady => 'Enough players. Start when you like.';

  @override
  String get gamesLobbyWait => 'Waiting for the start.';

  @override
  String get gamesLobbyStart => 'Start';

  @override
  String get gamesLobbySitDown => 'Sit Down';

  @override
  String get gamesLobbyGetUp => 'Get Up';

  @override
  String get gamesLobbySitHere => 'Sit here';

  @override
  String get gamesLobbyFree => 'Free';

  @override
  String get gamesLobbyFull => 'The table is full.';

  @override
  String get gamesLobbyChange => 'Change…';

  @override
  String get gamesFactsCommissioner => 'With a commissioner';

  @override
  String get gamesFactsDoctor => 'With a doctor';

  @override
  String gamesFactsNight(String time) {
    return 'A night lasts $time';
  }

  @override
  String get gamesFactsHush => 'Microphones are off at night';

  @override
  String get gamesFactsDealPlayers =>
      'Everybody picks a character for somebody else';

  @override
  String get gamesFactsDealRandom => 'Characters are drawn at random';

  @override
  String gamesFactsTurn(String time) {
    return '$time for a question';
  }

  @override
  String get gamesFactsNoLimit => 'Questions take as long as they take';

  @override
  String get gamesPresetEverywhere => 'All languages';

  @override
  String get gamesLaunchTitle => 'Start a Game';

  @override
  String get gamesLaunchChangeTitle => 'Change the Game';

  @override
  String get gamesLaunchWhich => 'Game';

  @override
  String gamesLaunchPlayers(int min, int max) {
    return '$min to $max players';
  }

  @override
  String gamesLaunchMinutes(int min, int max) {
    return '$min to $max minutes';
  }

  @override
  String get gamesLaunchPreset => 'Preset';

  @override
  String get gamesLaunchSearch => 'Search';

  @override
  String get gamesLaunchNoMatch => 'Nothing matches.';

  @override
  String get gamesLaunchNoPresets =>
      'No presets for this game are switched on. An admin can add some.';

  @override
  String get gamesLaunchLoadFailed => 'Cannot load the presets.';

  @override
  String get gamesLaunchSettings => 'Settings';

  @override
  String get gamesLaunchOpen => 'Open the Table';

  @override
  String get gamesLaunchChange => 'Change';

  @override
  String get gamesSetupByPlayers => 'By number of players';

  @override
  String get gamesSetupMinutes => 'Time for all hints';

  @override
  String get gamesSetupSpies => 'Spies';

  @override
  String get gamesSetupSpiesDetail => 'Two only from 7 players on';

  @override
  String get gamesSetupMafia => 'Mafiosi';

  @override
  String get gamesSetupCommissioner => 'Commissioner';

  @override
  String get gamesSetupCommissionerDetail => 'Checks one person every night';

  @override
  String get gamesSetupDoctor => 'Doctor';

  @override
  String get gamesSetupDoctorDetail => 'Protects one person every night';

  @override
  String get gamesSetupWith => 'Yes';

  @override
  String get gamesSetupWithout => 'No';

  @override
  String get gamesSetupNight => 'Night';

  @override
  String get gamesSetupDay => 'Day';

  @override
  String get gamesSetupVote => 'Vote';

  @override
  String get gamesSetupHush => 'Turn microphones off';

  @override
  String get gamesSetupHushDetail =>
      'At night for everybody, and for the fallen until the end';

  @override
  String get gamesSetupDeal => 'Who picks the characters';

  @override
  String get gamesSetupDealPlayers => 'Players, for each other';

  @override
  String get gamesSetupDealRandom => 'Chance';

  @override
  String get gamesSetupOwnWords => 'Own characters';

  @override
  String get gamesSetupOwnWordsDetail =>
      'Write anybody, also from outside the preset';

  @override
  String get gamesSetupTurn => 'Time for a question';

  @override
  String get gamesSetupNoLimit => 'No limit';

  @override
  String get gamesMenuTitle => 'Game options';

  @override
  String get gamesMenuChange => 'Change the Game…';

  @override
  String get gamesMenuLeave => 'Leave the Game';

  @override
  String get gamesMenuRemove => 'Remove a Player';

  @override
  String get gamesResultsWinners => 'Winners';

  @override
  String get gamesResultsAgain => 'Play Again';

  @override
  String get gamesResultsWait =>
      'Whoever runs the game can start another round.';

  @override
  String get gamesRulesOpen => 'How to Play';

  @override
  String gamesRulesTitle(String game) {
    return 'How to Play $game';
  }

  @override
  String get gamesRulesSpy1 =>
      'Vote for a theme. Everybody then gets a card with the same word of that theme, and only the spy’s card has none. In a big company there are two spies, who do not know each other.';

  @override
  String get gamesRulesSpy2 =>
      'Take turns to hint at the word aloud without naming it. Too vague a hint makes you look like the spy, too clear a one tells the spy the word.';

  @override
  String get gamesRulesSpy3 =>
      'When everybody has given a hint, you may accuse somebody, once a round. The clock stops and the others vote. They all have to agree; against two spies one may disagree. If you convict somebody innocent, the spy wins.';

  @override
  String get gamesRulesSpy4 =>
      'The spy can also name the word at any time: right wins, wrong loses. When the time is up there is one last vote. If it does not catch a spy, the spy wins.';

  @override
  String get gamesRulesMafia1 =>
      'Everybody gets a secret role. The mafia know each other. The civilians know only themselves.';

  @override
  String get gamesRulesMafia2 =>
      'At night the mafia choose a victim, the commissioner checks somebody and the doctor protects somebody. The civilians tap a suspect too, so that nobody gives themselves away. In the first night nobody dies.';

  @override
  String get gamesRulesMafia3 =>
      'By day everybody talks and then votes on who has to go. After a tie there is one more vote. If that is a tie too, nobody goes. Whoever goes decides whether to show their card.';

  @override
  String get gamesRulesMafia4 =>
      'The town wins when no mafioso is left. The mafia win once they are as many as all the others.';

  @override
  String get gamesRulesWhoAmI1 =>
      'Everybody wears a note with a character on it. You see all the notes but your own.';

  @override
  String get gamesRulesWhoAmI2 =>
      'On your turn, ask aloud something the others can answer with yes or no. They tap their answers. Unless most say no, you ask on.';

  @override
  String get gamesRulesWhoAmI3 =>
      'When you think you know, guess. If you are right, you see your note and take your place. If you are wrong, the turn passes.';

  @override
  String get gamesRulesWhoAmI4 =>
      'The first to guess wins the round. The last one left gets three more questions before all the notes come off.';

  @override
  String gamesCharacters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count characters',
      one: '$count character',
    );
    return '$_temp0';
  }

  @override
  String gamesLobbyMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more players are needed.',
      one: 'One more player is needed.',
    );
    return '$_temp0';
  }

  @override
  String gamesLobbySeated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count at the table',
      one: '$count at the table',
    );
    return '$_temp0';
  }

  @override
  String gamesFactsSpies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spies',
      one: 'One spy',
    );
    return '$_temp0';
  }

  @override
  String gamesFactsMafia(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mafiosi',
      one: 'One mafioso',
    );
    return '$_temp0';
  }

  @override
  String gamesSeatWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Won $count rounds',
      one: 'Won $count round',
    );
    return '$_temp0';
  }

  @override
  String get problemGameTextInvalid =>
      'Write one line of at most 60 characters.';

  @override
  String get gamesNewer =>
      'This game is newer than your app. Update the app to play it.';

  @override
  String get problemNoSuchPreset =>
      'This preset is not on the server any more.';

  @override
  String get problemPresetBuiltIn =>
      'This preset came with the server. It can only be turned off.';

  @override
  String problemPresetInvalid(String path, String detail) {
    return 'The preset does not fit: $path $detail';
  }

  @override
  String get problemTooManyPresets =>
      'This server has as many presets as it can. Delete one first.';

  @override
  String get problemOnlyManagersRunGames =>
      'Only people who manage the channel can run games in it.';

  @override
  String get problemGameOff => 'This game is switched off on this server.';

  @override
  String get problemNoGame => 'There is no game in this channel.';

  @override
  String get problemGameAlreadyOpen => 'A game is already on in this channel.';

  @override
  String get problemGameSetupInvalid => 'These settings don’t fit the game.';

  @override
  String problemGameNeedsPlayers(int min) {
    return 'Not enough players yet. This game needs at least $min.';
  }

  @override
  String problemGameFull(int max) {
    return 'The table is full. This game takes at most $max players.';
  }

  @override
  String get problemNotAPlayer => 'You are watching this game, not playing it.';

  @override
  String get problemNotNow => 'That can’t be done at this moment of the game.';

  @override
  String gamesMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '$count minute',
    );
    return '$_temp0';
  }

  @override
  String gamesSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seconds',
      one: '$count second',
    );
    return '$_temp0';
  }

  @override
  String gamesFactsHints(String time) {
    return 'Hints for $time';
  }

  @override
  String gamesFactsHint(String time) {
    return '$time for a hint';
  }

  @override
  String get gamesFactsWords => 'Everybody sees all the words';

  @override
  String get gamesLaunchThemeVote => 'Players vote for the theme at the table.';

  @override
  String get gamesSetupHint => 'Time for one hint';

  @override
  String get gamesSetupWords => 'Show all the words';

  @override
  String get gamesSetupWordsDetail =>
      'Everybody sees the list of the theme. Easier for the spy';

  @override
  String get gamesSpyDossier => 'Your file';

  @override
  String gamesSpyTheme(String theme) {
    return 'Theme: $theme';
  }

  @override
  String get gamesSpyCardSpy => 'You are the spy';

  @override
  String get gamesSpyCardSpyHint =>
      'On your turn, say something vague that could fit the theme. Get somebody innocent convicted, or guess the word.';

  @override
  String gamesSpyCardSaid(String word) {
    return 'Your word: $word.';
  }

  @override
  String get gamesSpyTurnYours => 'Your turn: give a hint';

  @override
  String get gamesSpyTurnHow =>
      'Give a hint aloud without naming the word. No word? Bluff.';

  @override
  String gamesSpyTurnOther(String name) {
    return '$name gives a hint';
  }

  @override
  String gamesSpyTurnNext(String name) {
    return 'Next: $name';
  }

  @override
  String get gamesSpyTurnYouNext => 'You are next. Think of a hint.';

  @override
  String get gamesSpyTurnSaid => 'Said It';

  @override
  String get gamesSpyTurnPass => 'Pass the Turn On';

  @override
  String get gamesSpyNotesTitle => 'Who said what';

  @override
  String get gamesSpyNotesPrivate => 'Only you see your notes.';

  @override
  String gamesSpyNotesOf(String name) {
    return 'Your note on $name';
  }

  @override
  String get gamesSpyNotesPlaceholder => 'What is the hint?';

  @override
  String get gamesSpyWordsTitle => 'Words of the theme';

  @override
  String get gamesSpyWordsHint =>
      'Tap a word to cross it off. Only you see the marks.';

  @override
  String get gamesSpyThemesTitle => 'Vote for a theme';

  @override
  String get gamesSpyThemesHint =>
      'Tap the one you want. You can change your mind until the start.';

  @override
  String get gamesSpyThemesSit => 'Those who sit at the table vote.';

  @override
  String get gamesSpyThemesDefault => 'default';

  @override
  String get gamesSpyThemesNone => 'Played if nobody votes';

  @override
  String get gamesSpyThemesLeads => 'Leads the vote';

  @override
  String gamesSpyThemesLeader(String theme) {
    return '$theme leads the vote.';
  }

  @override
  String get gamesSpyThemesTie => 'A tie: chance decides';

  @override
  String get gamesSpyAccuseOpen => 'Accuse…';

  @override
  String get gamesSpyAccuseEarly =>
      'You may accuse somebody once everybody has given a hint.';

  @override
  String get gamesSpyAccuseOnce => 'You may accuse somebody once a round.';

  @override
  String get gamesSpyAccuseUsed =>
      'You have made your accusation for this round.';

  @override
  String get gamesSpyAccuseTitle => 'Whom do you accuse?';

  @override
  String get gamesSpyAccuseDetail =>
      'Tap a person. The clock stops and the others vote.';

  @override
  String gamesSpyAccusationTitle(String suspect) {
    return 'Is $suspect a spy?';
  }

  @override
  String gamesSpyAccusationBy(String by) {
    return '$by thinks so.';
  }

  @override
  String get gamesSpyAccusationAll => 'Everybody has to agree.';

  @override
  String get gamesSpyAccusationButOne => 'One of you may disagree.';

  @override
  String gamesSpyAccusationYou(String by) {
    return '$by accuses you';
  }

  @override
  String get gamesSpyAccusationDefend =>
      'Defend yourself aloud while the others vote.';

  @override
  String gamesSpyAccusationYours(String suspect) {
    return 'You accuse $suspect';
  }

  @override
  String get gamesSpyAccusationConvince =>
      'Your vote is in. Convince the others.';

  @override
  String gamesSpyAccusationStopped(String time) {
    return 'The clock has stopped with $time left';
  }

  @override
  String get gamesSpyAccusationChoice => 'Your vote';

  @override
  String get gamesSpyAccusationYes => 'Yes, a spy';

  @override
  String get gamesSpyAccusationNo => 'No';

  @override
  String gamesSpyAccusationFailed(String suspect) {
    return 'Not enough votes against $suspect. The hints go on.';
  }

  @override
  String get gamesSpyGuessOpen => 'Name the Word…';

  @override
  String get gamesSpyVotesTitle => 'Who has voted';

  @override
  String get gamesSpyVotesIn => 'Has voted';

  @override
  String get gamesSpyVotesWaiting => 'Has not voted yet';

  @override
  String get gamesSpyLastTap =>
      'Tap a photo. The most votes convict, and after a tie the spy gets away.';

  @override
  String get gamesSpyLastVoted =>
      'Your vote is in. You can change it until everybody has voted.';

  @override
  String get gamesSpyLastWatch =>
      'Everybody names a suspect. The most votes convict, and after a tie the spy gets away.';

  @override
  String get gamesSpyGuessTitle => 'Name the Word';

  @override
  String get gamesSpyGuessLabel => 'The word';

  @override
  String get gamesSpyGuessSpy =>
      'The round ends with this. If you are right, the spy wins; if not, everybody else does.';

  @override
  String get gamesSpyGuessOthers =>
      'Only the spy can do this. Nothing happens if you do. The button is there for everybody so that no screen gives the spy away.';

  @override
  String get gamesSpyGuessAction => 'Name It';

  @override
  String gamesSpyJudgeTitle(String name) {
    return '$name is the spy. Does it count?';
  }

  @override
  String get gamesSpyJudgeDetail =>
      'Compare the answer with the word on your card. Only those who have the word are counted.';

  @override
  String get gamesSpyJudgeWatch =>
      'The players compare the answer with the word.';

  @override
  String get gamesSpyJudgeMine => 'The others decide';

  @override
  String get gamesSpyJudgeMineDetail =>
      'They are voting on whether you named the word.';

  @override
  String get gamesSpyJudgeYes => 'It Counts';

  @override
  String get gamesSpyJudgeNo => 'It Doesn’t';

  @override
  String get gamesSpyTagAccuse => 'Accuse';

  @override
  String get gamesSpyTagVote => 'Vote';

  @override
  String get gamesSpyTagSuspect => 'Accused';

  @override
  String get gamesSpyTagSpy => 'Spy';

  @override
  String get gamesSpyEndCaught => 'The spy is caught';

  @override
  String get gamesSpyEndCalledOff => 'The round is called off';

  @override
  String gamesSpyEndConvicted(String player) {
    return 'The votes were right about $player.';
  }

  @override
  String gamesSpyEndInnocent(String player) {
    return 'The votes went against $player, who was no spy.';
  }

  @override
  String gamesSpyEndGuessed(String player, String guess) {
    return '$player named the word: $guess.';
  }

  @override
  String gamesSpyEndWrong(String player, String guess) {
    return '$player named the wrong word: $guess.';
  }

  @override
  String get gamesSpyEndNoVerdict => 'The last vote did not settle on anybody.';

  @override
  String get gamesSpyEndTooFew =>
      'The spy left, or too few players stayed. Nobody wins.';

  @override
  String get gamesSpyEndWord => 'The word';

  @override
  String get gamesSpyStampSolved => 'Solved';

  @override
  String get gamesSpyStampUnsolved => 'Unsolved';

  @override
  String get gamesSpyStampCalledOff => 'Called off';

  @override
  String get gamesSpySealed => 'Sealed file';

  @override
  String get gamesSkipVote => 'Go to the Vote';

  @override
  String get gamesSkipNight => 'Start the Night';

  @override
  String get gamesSkipWord => 'End the Last Word';

  @override
  String get gamesSkipQuestions => 'Start the Questions';

  @override
  String get gamesSkipQuestion => 'End This Question';

  @override
  String get gamesSkipTitle => 'Go On Now?';

  @override
  String get gamesSkipMessage =>
      'This ends at once for everybody, however much time is left.';

  @override
  String get gamesSetupTheme => 'Theme if nobody votes';

  @override
  String get gamesSpyUntilVote => 'until the last vote';

  @override
  String gamesWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '$count word',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyAmong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spies among you',
      one: 'One spy among you',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyLastTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Time is up. Who is a spy?',
      one: 'Time is up. Who is the spy?',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyEndAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The spies win',
      one: 'The spy wins',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyEndSpies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The spies',
      one: 'The spy',
    );
    return '$_temp0';
  }

  @override
  String get gamesMafiaRoleCivilian => 'Civilian';

  @override
  String get gamesMafiaRoleMafia => 'Mafia';

  @override
  String get gamesMafiaRoleCommissioner => 'Commissioner';

  @override
  String get gamesMafiaRoleDoctor => 'Doctor';

  @override
  String gamesMafiaRoleIs(String role) {
    return 'Role: $role';
  }

  @override
  String get gamesMafiaRoleSecret => 'The role stays a secret until the end.';

  @override
  String get gamesMafiaAboutCivilian =>
      'Work out by day who the mafia is, and vote them out.';

  @override
  String get gamesMafiaAboutMafia =>
      'Choose who falls at night. By day, pass for a civilian.';

  @override
  String get gamesMafiaAboutCommissioner =>
      'Check one person every night. The answers are in your notebook.';

  @override
  String get gamesMafiaAboutDoctor =>
      'Protect one person every night, or yourself. Never the same one twice running.';

  @override
  String get gamesMafiaCardsTitle => 'The cards are dealt';

  @override
  String get gamesMafiaCardsDetail =>
      'Look at yours so that nobody else sees it. Night falls when everybody is ready.';

  @override
  String get gamesMafiaCardsWatch =>
      'Everybody is looking at their card. Night falls when they are ready.';

  @override
  String get gamesMafiaCardsReady => 'I Am Ready';

  @override
  String get gamesMafiaCardsDeck => 'In this round';

  @override
  String get gamesMafiaReady => 'Ready';

  @override
  String get gamesMafiaWaiting => 'Waiting for the others.';

  @override
  String gamesMafiaNightTitle(int day) {
    return 'Night $day';
  }

  @override
  String get gamesMafiaNightAsleep =>
      'The town is asleep. Morning comes when the candle has burned down.';

  @override
  String get gamesMafiaNightMafia => 'Whom does the town lose tonight?';

  @override
  String get gamesMafiaNightMafiaTeam =>
      'Whom does the town lose tonight? You see each other’s marks, and most marks decide.';

  @override
  String get gamesMafiaNightCommissioner =>
      'Whom do you check tonight? In the morning the answer is in your notebook.';

  @override
  String get gamesMafiaNightDoctor => 'Whom do you protect tonight?';

  @override
  String get gamesMafiaNightCivilian =>
      'Whom do you suspect? It changes nothing, but it covers those who have work to do.';

  @override
  String gamesMafiaNightMeetTeam(String names) {
    return 'You are in this together: $names. Nobody falls on the first night. Mark somebody to agree on a plan.';
  }

  @override
  String get gamesMafiaNightMeetAlone =>
      'You are the only mafioso. Nobody falls on the first night. Mark anybody.';

  @override
  String get gamesMafiaNightMeetDoctor =>
      'Nobody is in danger on the first night. Tap anybody, so that nobody can tell who you are.';

  @override
  String get gamesMafiaNightPrivate =>
      'You are sharing your screen, so what you do tonight is written on your card. Turn it over only when nobody watches.';

  @override
  String get gamesMafiaChange =>
      'You can change your choice until the time is up.';

  @override
  String get gamesMafiaTagTeam => 'With you';

  @override
  String get gamesMafiaTagLastNight => 'Last night';

  @override
  String get gamesMafiaDayWaking => 'The town wakes up';

  @override
  String gamesMafiaDayTitle(int day) {
    return 'Day $day';
  }

  @override
  String get gamesMafiaDayTalk =>
      'Talk it over. The vote begins once enough people are ready.';

  @override
  String get gamesMafiaDayCheck =>
      'Your checks are in your notebook. Turn your card over to read them.';

  @override
  String get gamesMafiaDayReady => 'Ready to Vote';

  @override
  String gamesMafiaDayCount(int count, int needed) {
    return 'Ready: $count of $needed needed';
  }

  @override
  String get gamesMafiaPaperName => 'The Morning Paper';

  @override
  String gamesMafiaPaperKilled(String name) {
    return '$name did not wake up';
  }

  @override
  String get gamesMafiaPaperYou => 'You did not wake up';

  @override
  String get gamesMafiaPaperQuiet => 'Everybody woke up';

  @override
  String get gamesMafiaPaperQuietWhy =>
      'Nobody was killed. Why, the paper does not say.';

  @override
  String get gamesMafiaPaperFirst =>
      'The mafia have met. From the next night on, nobody is safe.';

  @override
  String get gamesMafiaVoteTitle => 'Who leaves the town?';

  @override
  String get gamesMafiaVoteDetail =>
      'The votes stay face down until the count.';

  @override
  String get gamesMafiaVoteAgain => 'A tie. Vote once more';

  @override
  String gamesMafiaVoteAmong(String names) {
    return 'Only between $names. If it is a tie again, nobody leaves.';
  }

  @override
  String get gamesMafiaVoteNobody => 'Nobody';

  @override
  String get gamesMafiaVoteVoted => 'Voted';

  @override
  String gamesMafiaVoteCount(int count, int all) {
    return 'Voted: $count of $all';
  }

  @override
  String get gamesMafiaVerdictCounting => 'Counting the votes';

  @override
  String get gamesMafiaVerdictOpen => 'One ballot after another.';

  @override
  String gamesMafiaVerdictOut(String name) {
    return '$name leaves the town';
  }

  @override
  String get gamesMafiaVerdictYou => 'You leave the town';

  @override
  String get gamesMafiaVerdictWord =>
      'The last word is theirs. Let them speak.';

  @override
  String get gamesMafiaVerdictYourWord =>
      'The last word is yours. Say it before the candle burns down.';

  @override
  String get gamesMafiaVerdictNobody => 'Nobody leaves the town';

  @override
  String get gamesMafiaVerdictTie => 'The votes are tied.';

  @override
  String get gamesMafiaVerdictMost => 'Most votes were for nobody to leave.';

  @override
  String get gamesMafiaVerdictNone => 'Nobody voted.';

  @override
  String get gamesMafiaFallKilled => 'Killed at night';

  @override
  String get gamesMafiaFallVotedOut => 'Voted out';

  @override
  String get gamesMafiaFallLeft => 'Left the game';

  @override
  String get gamesMafiaFallenYou =>
      'You are out of the round. Watch and listen: the roles of the living stay secret until the end.';

  @override
  String get gamesMafiaHushNight => 'Your microphone is off until morning.';

  @override
  String get gamesMafiaHushFallen =>
      'Your microphone stays off until the round is over.';

  @override
  String gamesMafiaNotesWith(String names) {
    return 'With you: $names';
  }

  @override
  String get gamesMafiaNotesAlone => 'You work alone.';

  @override
  String get gamesMafiaNotesEmpty => 'No checks yet.';

  @override
  String get gamesMafiaNotesNotMafia => 'Not mafia';

  @override
  String gamesMafiaNotesLastNight(String name) {
    return 'Last night: $name. Tonight it has to be somebody else.';
  }

  @override
  String get gamesMafiaEndTown => 'The town wins';

  @override
  String get gamesMafiaEndTownWhy => 'No mafioso is left.';

  @override
  String get gamesMafiaEndHidden => 'The mafia wins';

  @override
  String get gamesMafiaEndHiddenWhy =>
      'They are as many as everybody else, and the town is theirs.';

  @override
  String get gamesMafiaEndNobody => 'Nobody wins';

  @override
  String get gamesMafiaEndNobodyWhy =>
      'Three nights and days in a row went by without a loss.';

  @override
  String get gamesMafiaEndRoles => 'Who was who';

  @override
  String get gamesMafiaEndStory => 'How it went';

  @override
  String get gamesMafiaEndChecks => 'Your notebook';

  @override
  String get gamesMafiaStoryMet => 'The mafia met. Everybody woke up.';

  @override
  String get gamesMafiaStoryQuietNight => 'Everybody woke up.';

  @override
  String get gamesMafiaStoryQuietDay => 'The town let everybody stay.';

  @override
  String gamesMafiaStoryKilled(String name) {
    return '$name did not wake up.';
  }

  @override
  String gamesMafiaStoryVotedOut(String name) {
    return 'The town voted $name out.';
  }

  @override
  String gamesMafiaStoryLeft(String name) {
    return '$name left the game.';
  }

  @override
  String gamesMafiaRevealCard(String name) {
    return 'Card of $name';
  }

  @override
  String get gamesMafiaRevealAsk => 'Do you show your card?';

  @override
  String get gamesMafiaRevealShow => 'Show My Card';

  @override
  String get gamesMafiaRevealHide => 'Keep It Hidden';

  @override
  String get gamesMafiaRevealSilence =>
      'If you do not choose, it stays hidden.';

  @override
  String gamesMafiaRevealChoosing(String name) {
    return '$name decides whether to show the card.';
  }

  @override
  String get gamesMafiaHushLeft =>
      'You left the round. Your microphone stays off until it is over.';

  @override
  String get gamesWhoAnswerYes => 'Yes';

  @override
  String get gamesWhoAnswerNo => 'No';

  @override
  String get gamesWhoAnswerUnsure => 'Can’t Say';

  @override
  String get gamesWhoAnswerYours => 'Your answer';

  @override
  String get gamesWhoReady => 'Ready';

  @override
  String gamesWhoReadyCount(int count, int all) {
    return 'Ready: $count of $all';
  }

  @override
  String get gamesWhoOthers => 'The others';

  @override
  String get gamesWhoRoster => 'Who Is Who';

  @override
  String gamesWhoPlace(int place) {
    return 'Place $place';
  }

  @override
  String gamesWhoStreak(int count) {
    return '$count in a row';
  }

  @override
  String get gamesWhoGaveUp => 'Gave up';

  @override
  String get gamesWhoGiveUp => 'Give Up';

  @override
  String get gamesWhoGiveUpTitle => 'Give Up?';

  @override
  String get gamesWhoGiveUpMessage =>
      'You will see your note and go on answering the others, but you get no place this round.';

  @override
  String get gamesWhoPass => 'Pass';

  @override
  String get gamesWhoSharing =>
      'You are sharing your screen, so the notes are folded. If you unfold one, everybody will see it.';

  @override
  String gamesWhoNoteOf(String name) {
    return 'Note of $name';
  }

  @override
  String get gamesWhoNoteMine => 'hidden from you';

  @override
  String get gamesWhoNoteFolded => 'folded';

  @override
  String get gamesWhoNoteMineWhy =>
      'Everybody but you can read this note. Ask them about it.';

  @override
  String get gamesWhoNoteCovered =>
      'You are watching, so the notes stay folded until the round is over. That way nobody gets a hint by accident.';

  @override
  String gamesWhoPickTitle(String name) {
    return 'Who is $name?';
  }

  @override
  String gamesWhoPickDetail(String name) {
    return 'Pick a character and stick the note on. Everybody will read it but $name.';
  }

  @override
  String get gamesWhoPickSearch => 'Find a character';

  @override
  String get gamesWhoPickSurprise => 'Surprise Me';

  @override
  String get gamesWhoPickIdeas => 'Three ideas';

  @override
  String get gamesWhoPickNone => 'No character by that name here.';

  @override
  String gamesWhoPickWords(String text) {
    return 'Write “$text”';
  }

  @override
  String get gamesWhoPickWordsDetail => 'Not on the list, in your own words';

  @override
  String get gamesWhoPickStick => 'Stick It On';

  @override
  String get gamesWhoPickLoadFailed => 'Cannot load the characters.';

  @override
  String gamesWhoPickedTitle(String name) {
    return 'Your note is on $name';
  }

  @override
  String get gamesWhoPickedDetail =>
      'You can change it until everybody is ready. Somebody here is picking for you too.';

  @override
  String get gamesWhoPickedChange => 'Pick Another';

  @override
  String get gamesWhoWaitTitle => 'The notes are being written';

  @override
  String get gamesWhoWaitDetail =>
      'Every player picks a character for somebody else. The questions start when all the notes are on.';

  @override
  String get gamesWhoTurnMine => 'Your turn: ask aloud';

  @override
  String get gamesWhoTurnMineDetail =>
      'Ask something they can answer with yes or no.';

  @override
  String get gamesWhoTurnYes => 'They said yes. Ask on.';

  @override
  String get gamesWhoTurnUnsure => 'They cannot say. Ask something else.';

  @override
  String gamesWhoTurnOther(String name) {
    return '$name asks';
  }

  @override
  String get gamesWhoTurnListen => 'Listen to the question, then answer.';

  @override
  String get gamesWhoTurnAnswered =>
      'You can change your answer until everybody has answered.';

  @override
  String get gamesWhoTurnWatch => 'The players answer.';

  @override
  String get gamesWhoGuessOpen => 'I Know Who I Am';

  @override
  String get gamesWhoGuessTitle => 'Who are you?';

  @override
  String get gamesWhoGuessDetail => 'If you are wrong, the turn passes.';

  @override
  String get gamesWhoGuessSearch => 'Your guess';

  @override
  String gamesWhoGuessWords(String text) {
    return 'Say “$text”';
  }

  @override
  String get gamesWhoGuessWordsDetail =>
      'Not on the list, so the others will decide whether it counts.';

  @override
  String get gamesWhoGuessKnown => 'You will know at once whether it is right.';

  @override
  String get gamesWhoGuessSay => 'That’s Me';

  @override
  String get gamesWhoJudgeTitle => 'Does it count?';

  @override
  String gamesWhoJudgeDetail(String name) {
    return '$name put it in other words. Compare them with the note.';
  }

  @override
  String get gamesWhoJudgeWatch => 'The players compare it with the note.';

  @override
  String get gamesWhoJudgeMine => 'The others decide';

  @override
  String get gamesWhoJudgeMineDetail =>
      'They are voting on whether your words fit the note.';

  @override
  String get gamesWhoJudgeYes => 'It Counts';

  @override
  String get gamesWhoJudgeNo => 'It Doesn’t';

  @override
  String get gamesWhoJudgeVoted => 'Voted';

  @override
  String gamesWhoRevealSays(String guess) {
    return 'I am $guess';
  }

  @override
  String gamesWhoRevealRight(String name, int place) {
    return '$name takes place $place';
  }

  @override
  String gamesWhoRevealRightMine(int place) {
    return 'That is you. Your place: $place';
  }

  @override
  String gamesWhoRevealWrong(String name) {
    return 'Wrong guess: $name goes on looking';
  }

  @override
  String get gamesWhoRevealWrongMine => 'That is not you. The turn passes.';

  @override
  String gamesWhoRevealNo(String name) {
    return 'The answer to $name is no';
  }

  @override
  String get gamesWhoRevealNoMine => 'They said no. The turn passes.';

  @override
  String gamesWhoRevealGaveUp(String name) {
    return '$name gives up';
  }

  @override
  String get gamesWhoRevealGaveUpMine => 'So this is who you were';

  @override
  String get gamesWhoNotebookTitle => 'My Notebook';

  @override
  String get gamesWhoNotebookOnly => 'Only you see it';

  @override
  String get gamesWhoNotebookNow => 'What are you asking?';

  @override
  String get gamesWhoNotebookUnnamed => 'What did you ask?';

  @override
  String gamesWhoNotebookNot(String guess) {
    return 'Not $guess';
  }

  @override
  String get gamesWhoNotebookEmpty =>
      'The answers to your questions will be kept here.';

  @override
  String gamesWhoEndFirst(String name) {
    return '$name guessed first';
  }

  @override
  String get gamesWhoEndFirstMine => 'You guessed first';

  @override
  String get gamesWhoEndNobody => 'Nobody guessed';

  @override
  String gamesWhoEndYou(String name) {
    return 'Your note said: $name.';
  }

  @override
  String get gamesWhoEndNotGuessed => 'Did not guess';

  @override
  String gamesWhoSharingPick(String name) {
    return 'You are sharing your screen, so $name can see what you pick.';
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
      other: '$count questions left.',
      one: '$count question left.',
    );
    return '$_temp0';
  }

  @override
  String gamesWhoEndAfter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'After $count questions',
      one: 'After $count question',
    );
    return '$_temp0';
  }

  @override
  String gamesWhoPickFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matches',
      one: '$count match',
    );
    return '$_temp0';
  }

  @override
  String get gamesLeaveTitle => 'Leave the Game?';

  @override
  String get gamesLeaveMessage => 'You cannot come back into this round.';

  @override
  String gamesRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get gamesRemoveMessage => 'They cannot come back into this round.';

  @override
  String get gamesRemoveAction => 'Remove';

  @override
  String gamesLobbyStanding(String names) {
    return 'Not at the table yet: $names';
  }
}
