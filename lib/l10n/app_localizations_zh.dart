// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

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

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get brandingTagline => '為你的社群打造的語音與視訊聊天';

  @override
  String get brandingSignIn => '登入';

  @override
  String brandingSignInWith(String provider) {
    return '使用 $provider 登入';
  }

  @override
  String brandingHostedBy(String community) {
    return '由 $community 託管。';
  }

  @override
  String get signInServers => '伺服器';

  @override
  String get signInUnreachable => '無法連線到伺服器。';

  @override
  String get tryAgain => '再試一次';

  @override
  String get cancel => '取消';

  @override
  String get signInInBrowser => '請在瀏覽器中繼續…';

  @override
  String get signInAccountHelp => '你的名稱、頭像和呼叫，走到哪裡都跟著你。';

  @override
  String get signInOr => '或';

  @override
  String get signInGuest => '以訪客身分加入';

  @override
  String get signInGuestName => '你的名稱';

  @override
  String get signInGuestHelp => '訪客可以說話和收聽。只有邀請允許時才能分享視訊，而且無法被呼叫。';

  @override
  String get signInJoining => '正在加入…';

  @override
  String get signInAsGuest => '以訪客身分繼續';

  @override
  String get signInNobody => '這個伺服器目前不讓任何人進入。';

  @override
  String get signInGuestsClosed => '訪客登入暫時關閉。';

  @override
  String get signInEncrypted => '通話採用端對端加密。';

  @override
  String get signInNameLength => '名稱長度須為 1 到 32 個字元。';

  @override
  String get callMute => '靜音';

  @override
  String get callUnmute => '取消靜音';

  @override
  String talkHold(String key) {
    return '按住 $key 說話，按一下靜音';
  }

  @override
  String get talkHoldHere => '按住說話，輕觸靜音';

  @override
  String get talkTalking => '大家聽得到你';

  @override
  String get callCameraOn => '開啟攝影機';

  @override
  String get callCameraOff => '關閉攝影機';

  @override
  String get callShareScreen => '分享螢幕';

  @override
  String get callStopSharing => '停止分享';

  @override
  String get callLeave => '離開';

  @override
  String get callServiceChannel => '通話';

  @override
  String get callServiceInCall => '語音通話中';

  @override
  String get callServiceSharing => '正在分享你的螢幕';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsLanguage => '語言';

  @override
  String get settingsNicknames => '以暱稱取代名稱';

  @override
  String get settingsNicknamesDetail => '只有你會這樣看到其他人';

  @override
  String get settingsSystemDefault => '系統預設';

  @override
  String get settingsDone => '完成';

  @override
  String chatTitle(String channel) {
    return '$channel 的聊天';
  }

  @override
  String get chatVanishes => '訊息會在最後一則發出 4 小時後消失';

  @override
  String chatClearsInHours(int hours, int minutes) {
    return '若無人發言，將於 $hours 小時 $minutes 分鐘後清除';
  }

  @override
  String chatClearsInMinutes(int minutes) {
    return '若無人發言，將於 $minutes 分鐘後清除';
  }

  @override
  String get chatClose => '關閉聊天';

  @override
  String get chatEmpty => '還沒有訊息，打聲招呼吧！';

  @override
  String get chatLoading => '載入中…';

  @override
  String get chatGettingKey => '正在取得聊天金鑰…';

  @override
  String get chatSendingPicture => '正在傳送圖片…';

  @override
  String get chatPreparingPicture => '正在準備圖片…';

  @override
  String get chatAddPicture => '加入圖片';

  @override
  String chatMessageTo(String channel) {
    return '傳訊息到 $channel';
  }

  @override
  String get chatSend => '傳送';

  @override
  String get chatLocked => '以此裝置沒有的金鑰加密：在此裝置加入聊天前傳送。';

  @override
  String get chatGuest => '訪客';

  @override
  String get chatDeleteMessage => '刪除訊息';

  @override
  String chatMessageOptions(String name) {
    return '$name 訊息的選項';
  }

  @override
  String get chatReply => '回覆';

  @override
  String get chatCopyText => '複製文字';

  @override
  String get chatOpenLink => '開啟連結';

  @override
  String get chatCopyLink => '複製連結';

  @override
  String get chatCopied => '已複製。';

  @override
  String get chatPictureQuoted => '一張圖片';

  @override
  String get chatSavePicture => '儲存圖片';

  @override
  String get chatPictureSaved => '圖片已儲存。';

  @override
  String get chatPictureNotSaved => '無法儲存圖片。';

  @override
  String get chatPictures => '圖片';

  @override
  String get chatInvalidMessage => '訊息長度須為 1 到 2000 個字元，且不得含控制字元。';

  @override
  String chatPictureNotSent(String reason) {
    return '圖片未送出：$reason';
  }

  @override
  String get pictureFailed => '圖片未載入';

  @override
  String get pictureTooLarge => '此圖片太大。';

  @override
  String get pictureUnreadable => '無法讀取此圖片。';

  @override
  String trustNewDevice(String name) {
    return '$name 從新裝置加入。';
  }

  @override
  String trustMineAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 個新裝置登入了你的帳號。',
    );
    return '$_temp0';
  }

  @override
  String get trustMineChanged => '注意：你帳號中的某個裝置使用了不同的金鑰。';

  @override
  String get personKeyChanged => '注意：這個人的裝置金鑰已變更。';

  @override
  String get notificationOpen => '開啟';

  @override
  String get notificationChannel => '訊息與呼叫';

  @override
  String notificationSummonTitle(String caller) {
    return '$caller 正在呼叫你';
  }

  @override
  String notificationSummonBody(String channel) {
    return '加入 $channel';
  }

  @override
  String get signInErrorRefused => '已取消登入。';

  @override
  String get signInErrorExpired => '登入逾時，請再試一次。';

  @override
  String get signInErrorBanned => '這個帳號已被此伺服器封鎖。';

  @override
  String get signInErrorUnavailable => '目前無法使用帳號登入。';

  @override
  String get signInErrorFailed => '登入失敗，請再試一次。';

  @override
  String get signInErrorProviderGone => '此伺服器已停用這種登入方式，請選擇其他方式。';

  @override
  String get signInErrorLinkedElsewhere => '這個登入方式已屬於另一個帳號，請用那個帳號登入。';

  @override
  String get signInErrorLinkNeedsAccount => '請先登入，再到網頁版加入其他登入方式。';

  @override
  String get signInErrorDisabled => '你的帳號已在登入提供者端停用。請管理者將它重新啟用。';

  @override
  String get signInNoBrowser => '無法開啟瀏覽器進行登入。';

  @override
  String get signInBrowserDone => '你已登入。可以關閉這個分頁，回到 Wisetalk。';

  @override
  String get signInBrowserFailed => '登入沒有成功。請回到 Wisetalk 再試一次。';

  @override
  String get updatesNotSelfUpdating => '這個 Wisetalk 版本不會自動更新。';

  @override
  String get updatesCannotCheck => '無法檢查更新，請稍後再試。';

  @override
  String updatesReady(String version) {
    return 'Wisetalk $version 已就緒：重新啟動即可更新。';
  }

  @override
  String updatesAvailable(String version) {
    return 'Wisetalk $version 已推出：請更新至 $version。';
  }

  @override
  String updatesLatest(String version) {
    return 'Wisetalk $version 已是最新版本。';
  }

  @override
  String get voiceMutedByModerator => '版主已將你靜音，只有版主能解除。';

  @override
  String get voiceCameraUnavailable => '無法使用攝影機。';

  @override
  String get voiceCannotSwitchCamera => '無法切換到該攝影機。';

  @override
  String get voiceScreenUnavailable => '無法使用螢幕分享。';

  @override
  String get voiceServerMuted => '版主已將你靜音。';

  @override
  String voiceServerMutedBy(String by) {
    return '$by 已將你靜音。';
  }

  @override
  String get voiceServerUnmuted => '版主已解除你的靜音。準備好後再開啟麥克風。';

  @override
  String voiceServerUnmutedBy(String by) {
    return '$by 已解除你的靜音。準備好後再開啟麥克風。';
  }

  @override
  String voiceKicked(String reason) {
    return '你已離開頻道：$reason。';
  }

  @override
  String get voiceCannotConnect => '無法連線到語音頻道。';

  @override
  String get voiceMicrophoneUnavailable => '無法使用麥克風：你可以聆聽，但無法發言。';

  @override
  String get voiceCleaningFailed => '語音淨化在這台電腦上無法運作，已改用較簡單的降噪。';

  @override
  String get voiceListenOnly => '你在這個頻道只能聆聽。';

  @override
  String get videoYou => '你';

  @override
  String connectionMilliseconds(int value) {
    return '$value ms';
  }

  @override
  String get connectionSignedOut => '你已被登出。';

  @override
  String get apiUnreachable => '無法連線到伺服器。';

  @override
  String get apiUnreachableCheck => '無法連線到伺服器。請檢查位址和網路連線。';

  @override
  String get apiNotWisetalk => '這看起來不像 Wisetalk 伺服器。';

  @override
  String apiRefused(int status) {
    return '伺服器拒絕了請求（$status）。';
  }

  @override
  String get desktopComment => '為一個社群打造的語音與視訊聊天';

  @override
  String personYou(String name) {
    return '$name（你）';
  }

  @override
  String get personAudioVideoSettings => '音訊與視訊設定…';

  @override
  String personVolume(int percent) {
    return '音量 $percent%';
  }

  @override
  String get personMuteForMe => '為我靜音';

  @override
  String get personGuest => '訪客';

  @override
  String get personUnmuteForMe => '為我取消靜音';

  @override
  String get moderationServerMute => '伺服器靜音';

  @override
  String get moderationLiftServerMute => '解除伺服器靜音';

  @override
  String get moderationMove => '移動到…';

  @override
  String moderationMoveTitle(String name) {
    return '將 $name 移動到';
  }

  @override
  String moderationMovedYou(String by, String channel) {
    return '$by 已將你移動到 $channel。';
  }

  @override
  String get moderationKick => '踢出頻道';

  @override
  String moderationKickGuestTitle(String name) {
    return '要踢出 $name 嗎？';
  }

  @override
  String get moderationKickGuestMessage =>
      '訪客沒有帳號，因此一天內任何人都無法從該位址以訪客身分加入。如果有其他人共用該位址（例如同一間辦公室），他們也無法加入。只有管理員能提前解除。';

  @override
  String get personMakeServerAdmin => '設為伺服器管理員';

  @override
  String get personRemoveServerAdmin => '移除伺服器管理員';

  @override
  String personNowAdmin(String name) {
    return '$name 現在是伺服器管理員。';
  }

  @override
  String personNowMember(String name) {
    return '$name 現在是成員。';
  }

  @override
  String get moderationBan => '從伺服器封鎖…';

  @override
  String moderationBanTitle(String name) {
    return '要封鎖 $name 嗎？';
  }

  @override
  String moderationBanConfirm(String name) {
    return '要在這個伺服器封鎖 $name 嗎？對方的工作階段會立即結束。';
  }

  @override
  String get moderationBanAction => '封鎖';

  @override
  String moderationBanned(String name) {
    return '已封鎖 $name。';
  }

  @override
  String get moderationBanGuest => '封鎖訪客一天…';

  @override
  String moderationBanGuestConfirm(String name) {
    return '要移除 $name，並封鎖該位址的訪客一天嗎？';
  }

  @override
  String moderationGuestBanned(String name) {
    return '已移除 $name，該位址封鎖一天。';
  }

  @override
  String channelMakeOwner(String channel) {
    return '設為 $channel 的擁有者';
  }

  @override
  String channelRemoveOwner(String channel) {
    return '移除 $channel 的擁有者身分';
  }

  @override
  String channelNewOwner(String name, String channel) {
    return '$name 現在是 $channel 的擁有者。';
  }

  @override
  String channelNoOwner(String channel) {
    return '$channel 現在沒有擁有者。';
  }

  @override
  String spaceMakeOwner(String space) {
    return '設為 $space 的擁有者';
  }

  @override
  String spaceRemoveOwner(String space) {
    return '移除 $space 的擁有者身分';
  }

  @override
  String spaceNewOwner(String name, String space) {
    return '$name 現在是 $space 的擁有者。';
  }

  @override
  String spaceNoOwner(String space) {
    return '$space 現在沒有擁有者。';
  }

  @override
  String channelAudioStereo(int kbps) {
    return '音訊最高 $kbps kbps，立體聲';
  }

  @override
  String channelAudioMono(int kbps) {
    return '音訊最高 $kbps kbps，單聲道';
  }

  @override
  String get channelJoin => '加入';

  @override
  String get channelOpenChat => '開啟聊天';

  @override
  String get channelOpenSettings => '頻道設定…';

  @override
  String get channelCopyLink => '複製頻道連結';

  @override
  String channelLinkCopied(String channel) {
    return '已複製 $channel 的連結。';
  }

  @override
  String get channelNotOpen => '你無法進入這個頻道。';

  @override
  String get linkLeaveTitle => '要離開這個通話嗎？';

  @override
  String linkLeaveMessage(String channel) {
    return '連結通往其他地方。開啟後，你會離開 $channel 的通話。';
  }

  @override
  String get inviteCopyLink => '複製邀請連結';

  @override
  String inviteCopied(String channel) {
    return '已複製 $channel 的邀請連結。';
  }

  @override
  String inviteCopiedWithKey(String channel) {
    return '已複製 $channel 的邀請。有人使用後，10 分鐘內任何人都能進入；若未使用，效期為一天。';
  }

  @override
  String inviteCopiedRestricted(String channel) {
    return '已複製 $channel 的邀請連結。只有頻道原本就允許的人能使用。';
  }

  @override
  String get inviteCannotCreate => '無法建立邀請。';

  @override
  String get inviteWithOptions => '使用選項邀請…';

  @override
  String inviteOptionsTitle(String channel) {
    return '$channel 的邀請';
  }

  @override
  String get inviteWorks => '有效時間';

  @override
  String get inviteDay => '直到有人使用';

  @override
  String get inviteDayHint => '連結效期為一天。有人使用後，10 分鐘內任何人都能進入，之後就會失效。';

  @override
  String inviteDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
    );
    return '$_temp0';
  }

  @override
  String get inviteOpenHint => '在那之前，任何有連結的人都能進入，不限人數。網頁用戶端可以列出並撤銷頻道的邀請。';

  @override
  String get inviteCustom => '直到指定時間';

  @override
  String get inviteUntil => '結束時間';

  @override
  String get inviteVideo => '訪客可使用攝影機和分享螢幕';

  @override
  String get inviteOlderServer => '這個伺服器只能建立效期一天的連結：有人使用後，10 分鐘內任何人都能進入。';

  @override
  String inviteCopiedUntil(String channel, String when) {
    return '已複製 $channel 的邀請。在 $when 之前任何人都能進入。';
  }

  @override
  String inviteJoined(String channel) {
    return '你已加入 $channel，麥克風為關閉狀態。';
  }

  @override
  String get spaceNewChannel => '在空間中新增頻道…';

  @override
  String get spaceOpenSettings => '空間設定…';

  @override
  String get spaceDelete => '刪除空間…';

  @override
  String spaceDeleteConfirm(String space) {
    return '要刪除空間「$space」嗎？其中的頻道會移到最上層。';
  }

  @override
  String get workspaceMoveUp => '上移';

  @override
  String get workspaceMoveDown => '下移';

  @override
  String get workspaceCannotReorder => '無法重新排序。';

  @override
  String channelSettingsKbps(int kbps) {
    return '$kbps kbps';
  }

  @override
  String channelSettingsKbpsSpeech(int kbps) {
    return '$kbps kbps（語音）';
  }

  @override
  String channelSettingsKbpsMusic(int kbps) {
    return '$kbps kbps（音樂）';
  }

  @override
  String get createNewChannel => '新增頻道';

  @override
  String get createNewSpace => '新增空間';

  @override
  String get createSubmit => '建立';

  @override
  String get createChannel => '頻道';

  @override
  String get createSpace => '空間';

  @override
  String get createChannelHint => '大家可以加入的語音房間，附有專屬聊天。';

  @override
  String get createSpaceHint => '在側邊欄中將頻道分組的資料夾。';

  @override
  String get createChannelPlaceholder => '藍隊';

  @override
  String get channelSettingsTitle => '頻道設定';

  @override
  String get channelSettingsOwnerHint => '擁有者管理這個頻道。只有管理員能指定擁有者。';

  @override
  String channelSettingsDeleteConfirm(String name) {
    return '要刪除 $name 嗎？裡面的人都會被中斷連線。';
  }

  @override
  String get channelSettingsPeopleAndSound => '人數與聲音';

  @override
  String get channelSettingsMaxPeople => '人數上限';

  @override
  String get channelSettingsNoLimit => '無限制';

  @override
  String get channelSettingsAudioQuality => '音質';

  @override
  String get channelSettingsStereo => '立體聲';

  @override
  String get channelSettingsDelete => '刪除頻道…';

  @override
  String get manageSpace => '空間';

  @override
  String get manageOwner => '擁有者';

  @override
  String get manageAccess => '存取';

  @override
  String get spaceSettingsTitle => '空間設定';

  @override
  String get spaceSettingsOwnerHint => '擁有者管理這個空間和其中所有頻道。只有管理員能指定擁有者。';

  @override
  String get accessAccountsOnly => '僅限帳號';

  @override
  String get accessAccountsOnlyDetail =>
      '所有擁有帳號的人，包括有帳號的訪客。若不想讓這些訪客進入，請使用「僅限白名單」。';

  @override
  String get accessWhitelistOnly => '僅限白名單';

  @override
  String get accessHidden => '隱藏';

  @override
  String get accessHiddenDetail => '不能進入的人看不到';

  @override
  String get accessFromSpace => '由空間設定';

  @override
  String summonsTitle(String channel) {
    return '呼叫到 $channel';
  }

  @override
  String get summonsSummon => '呼叫';

  @override
  String get summonsNickname => '暱稱';

  @override
  String get summonsNoMatch => '沒有符合且能進入這裡的人。';

  @override
  String get summonsHint => '對方會收到你正在等待的通知。每人每 5 分鐘一次。';

  @override
  String get summonsSearchFailed => '無法搜尋。';

  @override
  String get manageDeviceKey => '裝置金鑰';

  @override
  String manageDeleteTitle(String name) {
    return '要刪除 $name 嗎？';
  }

  @override
  String get manageDelete => '刪除';

  @override
  String get manageSave => '儲存';

  @override
  String get manageName => '名稱';

  @override
  String get manageNone => '無';

  @override
  String get manageNobody => '無人';

  @override
  String get manageSomeoneElse => '其他人';

  @override
  String get manageWhitelistInWeb => '白名單目前請在網頁版中編輯。';

  @override
  String get channelSettingsLimitHint => '頻道滿了之後，只有管理它的人還能加入。可設 1 到 99 人，或不限制。';

  @override
  String get spaceSettingsAccessHint =>
      '這些限制適用於空間內的每個頻道；頻道只能再加上自己的限制。白名單目前請在網頁版中編輯。';

  @override
  String get accessWhitelistOnlyListDetail => '只有名單上的人員和角色';

  @override
  String get summonsWho => '誰？';

  @override
  String get settingsPictures => '圖片';

  @override
  String get profileAddPicture => '加入頭像…';

  @override
  String get profileChangePicture => '更換頭像…';

  @override
  String get profileRemovePicture => '移除頭像';

  @override
  String get profileUploadFailed => '無法上傳圖片。';

  @override
  String get profileRemoveFailed => '無法移除圖片。';

  @override
  String get saveFailed => '無法儲存。';

  @override
  String get settingsAudioVideo => '音訊與視訊';

  @override
  String get settingsMicrophone => '麥克風';

  @override
  String get settingsCamera => '攝影機';

  @override
  String get settingsOutput => '輸出';

  @override
  String get settingsSpeakerphone => '擴音';

  @override
  String get settingsSpeakerphoneDetail => '關閉後，通話會從聽筒播放。已連接的耳機一律優先。';

  @override
  String get microphoneMode => '麥克風模式';

  @override
  String get microphoneOpen => '常開';

  @override
  String get microphonePush => '按鍵發話';

  @override
  String get microphonePushHint => '說話時按住發話鍵。可在「快捷鍵」中選擇按鍵。';

  @override
  String get microphonePushHintTouch => '說話時按住麥克風按鈕。輕觸一下即可靜音。';

  @override
  String get settingsVoiceProcessing => '語音處理';

  @override
  String get settingsVoiceProcessingOff => '關閉';

  @override
  String get settingsVoiceProcessingStandard => '標準';

  @override
  String get settingsVoiceProcessingIsolation => '語音隔離';

  @override
  String get settingsVoiceProcessingOffHint =>
      '音質最佳，但請戴上耳機：沒有回音消除，其他人會從你的喇叭聽到自己的聲音。';

  @override
  String get settingsVoiceProcessingStandardHint => '去除背景雜音與回音。';

  @override
  String get settingsVoiceProcessingIsolationHint =>
      '去除雜音與回音，並在你沒說話時壓低附近其他人的聲音。你說話時，仍可能聽到他們的聲音。';

  @override
  String get settingsCues => '貓頭鷹音效';

  @override
  String get settingsCuesDetail => '有人加入或離開，或是遊戲中有動靜時，貓頭鷹會叫；快捷鍵也會發出滴答聲';

  @override
  String get settingsHowly => 'Howly 的語音';

  @override
  String get settingsHowlyDetail => '主持遊戲的貓頭鷹。關掉語音後，她說的話只會以文字顯示';

  @override
  String get settingsHowlyVolume => '音量';

  @override
  String get settingsHowlyLanguage => '語言';

  @override
  String get settingsHowlyFollows => '與介面相同';

  @override
  String get aboutHowly => 'Howly 的聲音是用 Qwen3-TTS（Apache-2.0）合成的，不是任何真人的聲音。';

  @override
  String get gamesHowlyName => 'Howly';

  @override
  String get gamesHowlyOpen => '主持人 Howly';

  @override
  String get gamesHowlyRepeat => '再說一次';

  @override
  String get gamesHowlyVoice => '語音';

  @override
  String get settingsPingAndLoss => '顯示延遲與封包遺失';

  @override
  String get settingsPingAndLossDetail => '在通話中的連線圖示旁';

  @override
  String get deviceTestMicrophone => '測試麥克風';

  @override
  String get deviceTestMicrophoneDetail => '說句話，音量條就會移動';

  @override
  String get deviceTestLevel => '麥克風音量';

  @override
  String get deviceTestRecord => '錄製 5 秒並聆聽';

  @override
  String get deviceTestRecording => '錄音中，請說句話…';

  @override
  String get deviceTestPlaying => '播放中…';

  @override
  String get deviceTestSound => '播放測試音效';

  @override
  String get deviceTestCamera => '測試攝影機';

  @override
  String get deviceTestPreview => '你的攝影機';

  @override
  String get deviceTestHint => '你在這裡說的話和拍到的畫面都不會離開這部裝置，關閉設定後測試就會結束。';

  @override
  String get deviceTestInCall => '若要測試麥克風、喇叭和攝影機，請先離開通話。';

  @override
  String get deviceTestMicrophoneFailed => '無法使用麥克風。請確認已接上，且系統允許 Wisetalk 使用。';

  @override
  String get deviceTestListenFailed => '錄音沒有成功。請再試一次，或選擇其他輸出。';

  @override
  String get deviceTestSoundFailed => '音效沒有播放。請選擇其他輸出。';

  @override
  String get deviceTestCameraFailed =>
      '無法使用攝影機。請確認已接上、沒有被其他應用程式占用，且系統允許 Wisetalk 使用。';

  @override
  String get settingsSignInMethods => '登入方式';

  @override
  String get settingsSignInMethodsHint => '可在網頁版中新增或移除。';

  @override
  String get summonsHeader => '呼叫';

  @override
  String get summonsAllow => '允許他人呼叫我';

  @override
  String get settingsNotificationsHere => '在此裝置上通知';

  @override
  String get settingsNotificationsHint => 'Wisetalk 在背景執行時顯示。';

  @override
  String get settingsNotifyMessages => '新訊息';

  @override
  String get settingsNotifyMessagesDetail => '你通話中的聊天，以及你開過的聊天';

  @override
  String get settingsNotifySummons => '呼叫';

  @override
  String get settingsNotifySummonsDetail => '有人呼叫你進入頻道時';

  @override
  String get settingsStayConnected => '保持連線';

  @override
  String get settingsStayConnectedDetail => '即使 Wisetalk 已關閉，也能收到呼叫';

  @override
  String get settingsStayConnectedHint =>
      'Wisetalk 會保持一條安靜的連線，並顯示自己的通知。有些手機仍會讓它休眠：在 Samsung 上請將它移出「休眠中的應用程式」，在小米上請開啟自動啟動。';

  @override
  String get settingsStayConnectedSteps => '這支手機的設定步驟';

  @override
  String get settingsKeepRunning => '關閉後繼續執行';

  @override
  String get settingsKeepRunningHint =>
      '關閉視窗時只會將它隱藏，通話與通知會繼續。可從系統匣或 App 列表再次開啟 Wisetalk。';

  @override
  String get trayOpen => '開啟 Wisetalk';

  @override
  String get trayQuit => '結束 Wisetalk';

  @override
  String get stayConnectedTitle => 'Wisetalk 已連線';

  @override
  String stayConnectedBody(String server) {
    return '正在等待 $server 的呼叫';
  }

  @override
  String get stayConnectedChannel => '保持連線';

  @override
  String get batteryTitle => '讓 Wisetalk 保持連線？';

  @override
  String get batteryBody =>
      'Android 會讓應用程式休眠以節省電力，呼叫會等到你打開 Wisetalk 才出現。請將它排除在電池最佳化之外：它只保持一條安靜的連線，每小時幾 KB。';

  @override
  String get batteryLater => '以後再說';

  @override
  String get batteryContinue => '繼續';

  @override
  String get settingsPrivacy => '隱私權';

  @override
  String get settingsCrashReports => '傳送當機報告';

  @override
  String get settingsCrashReportsHint =>
      'Wisetalk 出問題時，告訴開發者哪裡壞了、在程式碼的哪個位置。絕不包含你的訊息、名稱、金鑰或伺服器。';

  @override
  String get settingsAbout => '關於';

  @override
  String get settingsShortcuts => '快捷鍵';

  @override
  String get settingsShortcutsRecording =>
      '按下新的按鍵。Backspace 移除快捷鍵，Esc 保留原本的設定。';

  @override
  String get settingsShortcutsGlobal =>
      '通話中，無論哪個 App 在前景都能使用；其他時候僅限 Wisetalk 視窗。點一下即可更改。';

  @override
  String get settingsShortcutsWayland =>
      '在 Wayland 上，只有 Wisetalk 視窗在前景時才能使用。點一下即可更改。';

  @override
  String get settingsShortcutPressKeys => '請按下按鍵…';

  @override
  String get settingsShortcutNone => '無';

  @override
  String settingsShortcutTaken(String keys, String action) {
    return '$keys 已用於「$action」。';
  }

  @override
  String get settingsSystemShortcuts => '在任何 App 中的快捷鍵';

  @override
  String get settingsSystemShortcutsHint =>
      '通話中，無論哪個 App 在前景都能使用。按鍵由系統指派，並保存在系統設定中。';

  @override
  String get settingsSystemShortcutsTalk => '在 GNOME 上，按住發話鍵時若按下其他按鍵，麥克風就會關閉。';

  @override
  String get settingsSystemShortcutsSetUp => '設定…';

  @override
  String get settingsSystemShortcutsChange => '在系統設定中更改…';

  @override
  String get shortcutTalk => '發話鍵';

  @override
  String get shortcutToggleMute => '開啟或關閉麥克風';

  @override
  String get shortcutToggleAway => '暫時離開或回來';

  @override
  String get shortcutMute => '關閉麥克風';

  @override
  String get shortcutUnmute => '開啟麥克風';

  @override
  String get shortcutUnusableKey => '這個按鍵無法用於快捷鍵。';

  @override
  String shortcutTyping(String first, String second) {
    return '請加上 $first 或 $second，或改用 F1 到 F24。';
  }

  @override
  String shortcutReserved(String keys) {
    return '$keys 已被系統或所有 App 使用。';
  }

  @override
  String get sheetDiscardTitle => '要捨棄變更嗎？';

  @override
  String get sheetDiscardMessage => '你在這裡的變更尚未儲存。';

  @override
  String get sheetDiscard => '捨棄';

  @override
  String get sheetKeepEditing => '繼續編輯';

  @override
  String serversRemoveTitle(String server) {
    return '要移除 $server 嗎？';
  }

  @override
  String get serversRemoveMessage => '此裝置會登出並忘記這個伺服器。之後可以用它的位址再次加入。';

  @override
  String get serversRemove => '移除';

  @override
  String get serversAddressHelp => '請向管理你社群的人詢問位址。';

  @override
  String get serversConnecting => '連線中…';

  @override
  String get serversConnect => '連線';

  @override
  String get serversWhich => '你的社群在哪個伺服器上？';

  @override
  String get serversYours => '你的伺服器';

  @override
  String get serversAddMenu => '加入伺服器…';

  @override
  String get serversAddTitle => '加入伺服器';

  @override
  String get serversBadAddress => '請輸入伺服器位址，例如 talk.example.com。';

  @override
  String get serversTooNew => '這個伺服器比此 App 新。請更新 Wisetalk 後再加入。';

  @override
  String get serversTooOld => '這個伺服器執行的是舊版 Wisetalk。請它的管理員更新。';

  @override
  String serversTooOldVersion(String version) {
    return '這個伺服器執行的是舊版 Wisetalk（$version）。請它的管理員更新。';
  }

  @override
  String get serversAddress => '位址';

  @override
  String get serversMore => '更多';

  @override
  String get serversRemoveServer => '移除伺服器';

  @override
  String get channelSomeChannel => '某個頻道';

  @override
  String workspaceMessageTitle(String name, String channel) {
    return '$name 在 $channel';
  }

  @override
  String get workspaceMessageEncrypted => '傳送了一則加密訊息。';

  @override
  String get workspaceMessagePicture => '傳送了一張圖片。';

  @override
  String summonPushed(String name) {
    return '$name 已收到通知。';
  }

  @override
  String get summonPushedSomeone => '已送出通知。';

  @override
  String summonNotPushed(String name) {
    return '已呼叫 $name。對方關閉了通知，只有開著的 Wisetalk 會顯示。';
  }

  @override
  String get summonNotPushedSomeone => '已呼叫。對方關閉了通知，只有開著的 Wisetalk 會顯示。';

  @override
  String summonReceived(String from, String channel) {
    return '$from 呼叫你到 $channel。';
  }

  @override
  String get workspaceRoleChangedOwner => '你在伺服器的角色現在是擁有者。';

  @override
  String get workspaceRoleChangedAdmin => '你在伺服器的角色現在是管理員。';

  @override
  String get workspaceRoleChangedModerator => '你在伺服器的角色現在是版主。';

  @override
  String get workspaceRoleChangedMember => '你在伺服器的角色現在是成員。';

  @override
  String get workspaceRoleChangedGuest => '你在伺服器的角色現在是訪客。';

  @override
  String get takeOverTitle => '要從此裝置加入嗎？';

  @override
  String takeOverSameChannel(String channel) {
    return '你已在另一部裝置或分頁上的 $channel 中。在這裡加入 $channel 會讓你離開那邊的通話。';
  }

  @override
  String takeOverOtherChannel(String there, String here) {
    return '你正在另一部裝置或分頁上的 $there 中。在這裡加入 $here 會讓你離開那邊的通話。';
  }

  @override
  String get takeOverElsewhere => '你已在另一部裝置或分頁上通話中。在這裡加入會讓你離開那邊的通話。';

  @override
  String get takeOverJoinHere => '在這裡加入';

  @override
  String get workspaceShowChannels => '顯示頻道';

  @override
  String get workspaceHideChannels => '隱藏頻道';

  @override
  String workspaceInVoice(int count) {
    return '$count 人在語音中';
  }

  @override
  String get workspaceCreateTitle => '新增頻道或空間';

  @override
  String get workspaceStatusConnecting => '連線中…';

  @override
  String get workspaceStatusOffline => '離線…';

  @override
  String get workspaceEmptyAdmin => '還沒有頻道。用 + 按鈕建立一個。';

  @override
  String get workspaceEmpty => '還沒有頻道。管理員可以新增。';

  @override
  String get workspaceMore => '更多';

  @override
  String get workspaceCheckForUpdates => '檢查更新';

  @override
  String get workspaceChangeServer => '切換伺服器';

  @override
  String get workspaceSignOut => '登出';

  @override
  String get personMutedForYou => '已為你靜音';

  @override
  String get awayTitle => '暫時離開';

  @override
  String get awayDescription => '暫時離開：麥克風和聲音已關閉';

  @override
  String get handRaise => '舉手';

  @override
  String get handLower => '放下手';

  @override
  String get handRaised => '已舉手';

  @override
  String get callMutedByModerator => '已被版主靜音';

  @override
  String workspaceDrag(String name) {
    return '拖曳 $name';
  }

  @override
  String get workspaceDropEndHint => '拖放到這裡即可移到清單最後';

  @override
  String workspaceUpdateDownloaded(String version) {
    return '已下載 Wisetalk $version';
  }

  @override
  String workspaceUpdateOut(String version) {
    return 'Wisetalk $version 已推出';
  }

  @override
  String get workspaceRestartToUpdate => '重新啟動以更新';

  @override
  String workspaceUpdateTo(String version) {
    return '更新至 $version';
  }

  @override
  String get workspaceWelcomeTitle => '選擇語音頻道';

  @override
  String get workspaceWelcomeHint => '點選頻道即可加入。';

  @override
  String get callJoining => '正在加入…';

  @override
  String get callWaitingForKey => '正在等待通話金鑰…';

  @override
  String get callEncrypted => '端對端加密';

  @override
  String videoScreen(String name) {
    return '$name · 螢幕';
  }

  @override
  String get videoSharing => '你正在分享螢幕';

  @override
  String videoPage(int page, int pages) {
    return '第 $page 頁，共 $pages 頁';
  }

  @override
  String get videoPagePrevious => '上一頁';

  @override
  String get videoPageNext => '下一頁';

  @override
  String get videoFullScreen => '全螢幕';

  @override
  String get videoExitFullScreen => '結束全螢幕';

  @override
  String get videoFloat => '顯示在其他 App 上方';

  @override
  String get videoDock => '返回 Wisetalk';

  @override
  String get videoFloatByHand => '若要讓視窗保持在最上層，請在標題列按右鍵並開啟「永遠在最上層」。';

  @override
  String get connectionExcellent => '極佳';

  @override
  String get connectionGood => '良好';

  @override
  String get connectionPoor => '不佳';

  @override
  String get connectionLost => '中斷';

  @override
  String get connectionChecking => '檢查中';

  @override
  String connectionStatus(String quality) {
    return '連線：$quality';
  }

  @override
  String get connectionLabel => '連線';

  @override
  String connectionShort(String ping, String loss) {
    return '$ping · 封包遺失 $loss';
  }

  @override
  String connectionPingLoss(String ping, String loss) {
    return '延遲 $ping，封包遺失 $loss';
  }

  @override
  String get connectionPing => '延遲';

  @override
  String get connectionOutgoingLoss => '上傳封包遺失';

  @override
  String get connectionIncomingLoss => '下載封包遺失';

  @override
  String get connectionJitter => '抖動';

  @override
  String get connectionMicrophone => '麥克風';

  @override
  String get connectionNotSending => '未傳送';

  @override
  String connectionKilobits(int value) {
    return '$value kbps';
  }

  @override
  String get screenShareTitle => '分享螢幕';

  @override
  String get screenShareAction => '分享';

  @override
  String get screenShareBestFor => '最適合';

  @override
  String get screenShareAndroidHint => '接下來 Android 會詢問要分享整個螢幕還是單一應用程式。';

  @override
  String get screenShareWaylandHint => '系統會詢問要分享哪個螢幕或視窗。';

  @override
  String get screenShareText => '文字與投影片';

  @override
  String get screenShareTextDetail => '清晰又輕量：每秒幾格畫面。';

  @override
  String get screenShareMotion => '影片與遊戲';

  @override
  String get screenShareMotionDetail => '流暢：每秒 30 格畫面，兩端的負擔都較重。';

  @override
  String get screenShareSource => '螢幕或視窗';

  @override
  String get screenShareSound => '分享聲音';

  @override
  String get screenShareSoundWindow => '只有這個視窗的應用程式。';

  @override
  String get screenShareSoundScreen => '你聽到的所有聲音，不含通話。';

  @override
  String get screenShareSoundAny => '視窗：該應用程式的聲音；螢幕：你聽到的所有聲音，不含通話。';

  @override
  String get screenShareSoundPhone => '手機播放的所有聲音，不含通話。有些應用程式不允許。';

  @override
  String get screenShareListFailed => '無法列出螢幕和視窗。';

  @override
  String get screenShareChooseTitle => '選擇螢幕';

  @override
  String get screenShareChooseHint =>
      '請在系統視窗中選擇要分享的螢幕。Wisetalk 會沿用這個螢幕，直到重新啟動。若要每次都詢問並可分享單一視窗，請安裝 GStreamer 的 PipeWire 外掛程式。';

  @override
  String get soundStream => '串流聲音…';

  @override
  String get soundStop => '停止串流聲音';

  @override
  String get soundEnd => '停止';

  @override
  String soundTaken(String name) {
    return '$name 已經在串流聲音。';
  }

  @override
  String get soundTitle => '串流聲音';

  @override
  String get soundStart => '串流';

  @override
  String get soundPrograms => '正在播放';

  @override
  String get soundOpenPrograms => '開啟中的程式';

  @override
  String get soundEverything => 'Wisetalk 以外的所有聲音';

  @override
  String get soundNothing => '目前沒有程式在播放。開始播放後就會出現在這裡。';

  @override
  String get soundHint => '請戴上耳機，否則麥克風會再次收到這些聲音。其他人聽到的音量就是程式本身設定的音量。';

  @override
  String get soundHintMac =>
      '在 Mac 上，聲音會以單聲道串流。麥克風開啟時，聲音會與你的語音混在一起，其他人無法單獨調低。macOS 必須允許 Wisetalk 錄製螢幕。';

  @override
  String get soundName => '正在播放什麼';

  @override
  String get soundOptional => '選填';

  @override
  String get soundScreenFirst => '你分享的螢幕已經帶有聲音。請先停止分享螢幕。';

  @override
  String get soundFailed => '無法串流聲音。';

  @override
  String get soundQuit => '程式已關閉，你的聲音串流也已結束。';

  @override
  String get soundEnded => '你的聲音串流已結束。';

  @override
  String get soundStrip => '聲音串流';

  @override
  String soundStreams(String name) {
    return '$name 正在串流聲音';
  }

  @override
  String get soundYours => '你正在串流聲音';

  @override
  String get soundMark => '正在串流聲音';

  @override
  String get soundVolume => '串流音量';

  @override
  String get soundMute => '為我將串流靜音';

  @override
  String get soundUnmute => '恢復聽到串流';

  @override
  String get problemOnlyManagersStreamSound => '只有管理此頻道的人才能在這裡串流聲音。';

  @override
  String get problemSoundTitleLength => '標題最多 60 個字元。';

  @override
  String get problemNotSignedIn => '你尚未登入。';

  @override
  String get problemAccountRequired => '請先使用帳號登入。';

  @override
  String get problemAccountBanned => '這個帳號已被封鎖。';

  @override
  String get problemSignedOutByProvider => '登入提供者已將你登出，請重新登入。';

  @override
  String get problemServiceAccount => '這個權杖屬於服務而不是個人，請用你自己的帳號登入。';

  @override
  String get problemSignInUnavailable => '登入提供者沒有回應，請一分鐘後再試。';

  @override
  String get problemLastIdentity => '這是你唯一的登入方式。請先在網頁版加入其他方式再移除它。';

  @override
  String get problemSignInCodeInvalid => '這個登入代碼已失效，請重新登入。';

  @override
  String get problemBrowserCheckMissing => '缺少瀏覽器檢查。請重新載入後再試一次。';

  @override
  String get problemBrowserCheckFailed => '瀏覽器檢查未通過。請重新載入後再試一次。';

  @override
  String get problemBrowserCheckExpired => '瀏覽器檢查已逾時，請再試一次。';

  @override
  String get problemGuestSignInClosed => '目前暫停訪客登入，請使用帳號登入。';

  @override
  String get problemGuestAddressBlocked => '來自此位址的訪客暫時被封鎖。';

  @override
  String get problemTooManyGuests => '目前訪客太多。請稍後再試，或使用帳號登入。';

  @override
  String get problemTooManyGuestSignIns => '此位址的訪客登入次數過多，請稍後再試。';

  @override
  String get problemNameBelongsToAccount => '這個名稱已屬於某個帳號。';

  @override
  String get problemAccountsCantBeGuests => '帳號無法以訪客身分登入。';

  @override
  String get problemNoSuchAccount => '這個帳號不存在。';

  @override
  String get problemNoSuchChannel => '這個頻道已不存在。';

  @override
  String get problemNoSuchSpace => '這個空間已不存在。';

  @override
  String get problemNoSuchEmoji => '這個表情符號不存在。';

  @override
  String get problemNoSuchGuest => '這位訪客已不在線上。';

  @override
  String get problemNoSuchPicture => '這張圖片已不存在。';

  @override
  String get problemNoSuchMessage => '這則訊息已不存在。';

  @override
  String get problemNoAvatar => '沒有頭像。';

  @override
  String get problemNotBanned => '這個帳號沒有被封鎖。';

  @override
  String get problemDisplayNameLength => '名稱長度須為 1 到 32 個字元。';

  @override
  String get problemChannelNameLength => '頻道名稱長度須為 1 到 64 個字元。';

  @override
  String get problemSpaceNameLength => '空間名稱長度須為 1 到 64 個字元。';

  @override
  String get problemEmojiNameInvalid => '表情符號名稱須為 2 到 32 個字元，只能使用 a–z、0–9 和 _。';

  @override
  String get problemIconInvalid => '圖示必須是一個表情符號或 :custom_emoji:。';

  @override
  String get problemBrandingInvalid => '名稱最多 40 個字元，標語最多 120 個字元，且不得包含控制字元。';

  @override
  String get problemChannelLimitInvalid => '頻道可容納 1 到 99 人，或不設上限。';

  @override
  String get problemBitrateInvalid => '音訊位元率必須介於 6 到 510 kbit/s。';

  @override
  String get problemPictureType => '圖片必須是 PNG、JPEG 或 WebP 格式。';

  @override
  String get problemAvatarTooLarge => '圖片超過 256 KB。';

  @override
  String get problemEmojiTooLarge => '圖片超過 128 KB。';

  @override
  String get problemChatPictureTooLarge => '圖片最大為 20 MB。';

  @override
  String get problemPictureIdTaken => '這張圖片已經存在。';

  @override
  String get problemChatFullOfPictures => '這個聊天的圖片已達上限，要等聊天清空後才能再傳。';

  @override
  String get problemTooManyPictures => '圖片太多了，請稍等一下。';

  @override
  String get problemManageNotPerRole => '管理權限無法依角色個別授予。';

  @override
  String get problemOwnersHaveEveryPermission => '擁有者和管理員永遠擁有所有權限。';

  @override
  String get problemOneOverridePerRole => '每個角色只能有一條規則。';

  @override
  String get problemWhitelistUnknownAccount => '白名單中有不存在的帳號。';

  @override
  String get problemGuestsNeverWhitelisted => '訪客永遠無法通過白名單。';

  @override
  String get problemPushSubscriptionInvalid => '瀏覽器送出的通知訂閱無效。';

  @override
  String get problemPushEndpointNotPublic => '通知位址必須是公開的 HTTPS 位址。';

  @override
  String get problemNotAllowedInChannel => '你不能在這個頻道執行此操作。';

  @override
  String get problemMayNotEnter => '你不能進入這個頻道。';

  @override
  String get problemTheyMayNotEnter => '對方不能進入這個頻道。';

  @override
  String get problemMayNotModerate => '你沒有這個頻道的版主權限。';

  @override
  String get problemCantModerateYourself => '你不能對自己執行版主操作。';

  @override
  String get problemModerateRank => '你不能對與你同級或更高階的人執行版主操作。';

  @override
  String get problemBanRank => '你不能封鎖與你同級或更高階的人。';

  @override
  String get problemRoleRank => '你只能將比你低的角色指派給比你低階的人。';

  @override
  String get problemOnlyAdminsManageServer => '只有伺服器擁有者和管理員可以管理伺服器。';

  @override
  String get problemOnlyAdminsManageBans => '只有伺服器擁有者和管理員可以管理封鎖。';

  @override
  String get problemOnlyAdminsManageEmoji => '只有伺服器擁有者和管理員可以管理自訂表情符號。';

  @override
  String get problemOnlyAdminsManageSpaces => '只有伺服器擁有者和管理員可以管理空間。';

  @override
  String get problemOnlyAdminsChooseChannelOwners => '只有伺服器擁有者和管理員可以指定頻道擁有者。';

  @override
  String get problemOnlyAdminsChooseSpaceOwners => '只有伺服器擁有者和管理員可以指定空間擁有者。';

  @override
  String get problemOnlySpaceManagersManageSpace => '只有管理員和空間擁有者可以管理這個空間。';

  @override
  String get problemOnlySpaceManagersCreateChannels =>
      '只有管理員，以及空間擁有者在自己的空間裡，可以建立頻道。';

  @override
  String get problemMoveIntoOwnSpace => '你只能將頻道移到你管理的空間。';

  @override
  String get problemOnlyModeratorsInvite => '只有能管理這個頻道的人可以發出邀請。';

  @override
  String get problemGuestsCantCreateChannels => '訪客不能建立頻道。';

  @override
  String get problemGuestsCantInvite => '訪客不能發出邀請。';

  @override
  String get problemGuestsCantBan => '訪客不能封鎖他人。';

  @override
  String get problemGuestsCantGetNotifications => '訪客無法接收通知。';

  @override
  String get problemGuestsHaveNoAvatar => '訪客沒有頭像。';

  @override
  String get problemNotYourDevice => '那不是你的裝置。';

  @override
  String get problemDeviceOfAnotherAccount => '這個裝置屬於另一個帳號。';

  @override
  String get problemOwnMessagesOnly => '你只能刪除自己的訊息。';

  @override
  String get problemChannelFull => '這個頻道已滿。';

  @override
  String get problemInviteUsed => '這個邀請已失效，請索取新的邀請。';

  @override
  String get problemTooManyInvites => '有效的邀請太多，請撤銷一些，或等它們過期。';

  @override
  String get problemInviteUntilInvalid => '邀請的期限必須在接下來的 30 天內。';

  @override
  String get problemNoSuchInvite => '這個邀請已不存在。';

  @override
  String get problemInviteRevoked => '你進入時使用的邀請已被撤銷。';

  @override
  String get problemJoinChannelFirst => '請先加入頻道。';

  @override
  String get problemNotInVoice => '你不在語音頻道中。';

  @override
  String get problemNotInThatChannel => '你不在那個頻道中。';

  @override
  String get problemPersonNotInYourChannel => '對方不在你的頻道中。';

  @override
  String get problemPersonNotInCall => '對方不在這個頻道的通話中。';

  @override
  String get problemMoveUnsupported => '對方的應用程式不支援移動，需要先更新。';

  @override
  String get problemDeviceNotInChannel => '那個裝置不在頻道中。';

  @override
  String get problemDeviceNotOnline => '那個裝置不在線上，或無權進入。';

  @override
  String get problemVoiceNotConfigured => '這個伺服器尚未設定語音。';

  @override
  String get problemSummonNeedsAccount => '請使用帳號登入才能呼叫他人。';

  @override
  String get problemCantSummonYourself => '你不能呼叫自己。';

  @override
  String get problemAlreadyHere => '對方已經在這裡了。';

  @override
  String get problemSummonsOff => '對方已關閉呼叫。';

  @override
  String get problemSummonedRecently => '你在 5 分鐘內已呼叫過對方。';

  @override
  String get problemMessageLength => '訊息長度須為 1 到 2000 個字元。';

  @override
  String get problemUploadPictureFirst => '圖片沒有上傳成功。';

  @override
  String get problemPictureNotAccepted => '這個聊天不接受這張圖片。';

  @override
  String get problemChatHasNoKey => '這個聊天還沒有金鑰。';

  @override
  String get problemNobodyHasChatKey => '線上沒有人持有這個聊天的金鑰。';

  @override
  String get problemNotCurrentChatKey => '那不是這個聊天目前的金鑰。';

  @override
  String get problemChatKeyChanged => '聊天金鑰已變更，請再試一次。';

  @override
  String get problemEnvelopesForAnotherKey => '這些金鑰封裝對應的是另一個聊天金鑰。';

  @override
  String get problemSealForYourself => '請也為自己封裝金鑰。';

  @override
  String get problemSealDeviceCount => '金鑰只能為 1 到 1000 個裝置封裝。';

  @override
  String get problemNoLongerAllowed => '你已無權進入這個頻道。';

  @override
  String get problemJoinedElsewhere => '你已從另一個裝置加入。';

  @override
  String problemKickedBy(String by) {
    return '$by 將你移出了頻道。';
  }

  @override
  String problemGuestRemovedBy(String by) {
    return '$by 將你移出。來自你位址的訪客將被封鎖一天。';
  }

  @override
  String get problemBannedFromServer => '你已被這個伺服器封鎖。';

  @override
  String get problemGuestSignInClosedByAdmin => '管理員已關閉訪客登入。';

  @override
  String get problemHelloFirst => '連線尚未就緒，請重新載入頁面。';

  @override
  String get problemUnreadableCommand => '伺服器無法讀取這個請求，請重新載入頁面。';

  @override
  String get problemUnsupportedProtocol => '這個版本的 Wisetalk 對伺服器來說太舊了，請重新載入頁面。';

  @override
  String get problemSlowDown => '請放慢一點。';

  @override
  String get problemTooManyCommands => '同時操作太多，請放慢一點。';

  @override
  String get problemGone => '那已經不存在了。';

  @override
  String get problemInternal => '伺服器發生錯誤。';

  @override
  String get problemTooLarge => '內容太大，無法傳送。';

  @override
  String get problemUnavailable => '伺服器沒有回應，請一分鐘後再試。';

  @override
  String get secretsUnavailable =>
      'Wisetalk 無法開啟系統的密碼儲存區，你的伺服器和金鑰都存放在那裡。請解鎖它或重新啟動裝置，然後再試一次。';

  @override
  String get signOutFailed =>
      '你在這裡仍處於登入狀態。Wisetalk 無法連線到伺服器，也無法開啟系統的密碼儲存區。請檢查網路連線或解鎖儲存區，然後再試一次。';

  @override
  String get gamesSpy => '間諜';

  @override
  String get gamesSpyAbout => '除了間諜，每個人都拿到同一個詞。間諜要裝懂，讓無辜的人被定罪。';

  @override
  String get gamesMafia => '黑手黨';

  @override
  String get gamesMafiaAbout => '夜晚黑手黨挑選受害者，白天大家討論並投票找出黑手黨。';

  @override
  String get gamesWhoAmI => '我是誰？';

  @override
  String get gamesWhoAmIAbout => '你看得到每個人的角色，唯獨看不到自己的，要用是非題問出自己是誰。';

  @override
  String get gamesStart => '開始遊戲…';

  @override
  String get gamesEnd => '結束遊戲';

  @override
  String get gamesEndTitle => '要結束遊戲嗎？';

  @override
  String get gamesEndMessage => '這一局會為所有人中止，沒有人獲勝。';

  @override
  String gamesPlayedHere(String game) {
    return '遊戲進行中：$game';
  }

  @override
  String get gamesHushed => '遊戲暫時關閉了你的麥克風';

  @override
  String gamesTable(String game) {
    return '遊戲桌：$game';
  }

  @override
  String gamesRound(int count) {
    return '第 $count 局';
  }

  @override
  String get gamesWatching => '你正在觀戰。這一局結束前牌面保密，之後你就能入座。';

  @override
  String gamesTimeLeft(String time) {
    return '剩餘時間：$time';
  }

  @override
  String get gamesTenSeconds => '剩下十秒';

  @override
  String gamesVotedBy(String names) {
    return '投票的人：$names';
  }

  @override
  String get gamesCardYours => '你的牌';

  @override
  String get gamesCardPeek => '按住偷看，輕點翻面';

  @override
  String get gamesCardCover => '輕點蓋回去';

  @override
  String get gamesCardSharing => '你正在分享螢幕，別人可能會看到你的牌';

  @override
  String get gamesSeatYou => '你';

  @override
  String get gamesSeatSeated => '已入座';

  @override
  String get gamesSeatWatching => '觀戰中';

  @override
  String get gamesSeatDropped => '連線中斷，座位保留一分鐘';

  @override
  String get gamesSeatGone => '已離開遊戲';

  @override
  String get gamesLobbyReady => '人數夠了，隨時可以開始。';

  @override
  String get gamesLobbyWait => '等待開始。';

  @override
  String get gamesLobbyStart => '開始';

  @override
  String get gamesLobbySitDown => '入座';

  @override
  String get gamesLobbyGetUp => '離座';

  @override
  String get gamesLobbySitHere => '坐這裡';

  @override
  String get gamesLobbyFree => '空位';

  @override
  String get gamesLobbyFull => '座位已滿。';

  @override
  String get gamesLobbyChange => '變更…';

  @override
  String get gamesFactsCommissioner => '有警長';

  @override
  String get gamesFactsDoctor => '有醫生';

  @override
  String gamesFactsNight(String time) {
    return '夜晚 $time';
  }

  @override
  String get gamesFactsHush => '夜晚麥克風關閉';

  @override
  String get gamesFactsDealPlayers => '每人為別人選一個角色';

  @override
  String get gamesFactsDealRandom => '角色隨機抽取';

  @override
  String gamesFactsTurn(String time) {
    return '每個問題 $time';
  }

  @override
  String get gamesFactsNoLimit => '提問不限時';

  @override
  String get gamesPresetEverywhere => '所有語言';

  @override
  String get gamesLaunchTitle => '開始遊戲';

  @override
  String get gamesLaunchChangeTitle => '變更遊戲';

  @override
  String get gamesLaunchWhich => '遊戲';

  @override
  String gamesLaunchPlayers(int min, int max) {
    return '$min 到 $max 人';
  }

  @override
  String gamesLaunchMinutes(int min, int max) {
    return '$min 到 $max 分鐘';
  }

  @override
  String get gamesLaunchPreset => '題庫';

  @override
  String get gamesLaunchSearch => '搜尋';

  @override
  String get gamesLaunchNoMatch => '沒有符合的結果。';

  @override
  String get gamesLaunchNoPresets => '這款遊戲沒有啟用的題庫，管理員可以新增。';

  @override
  String get gamesLaunchLoadFailed => '無法載入題庫。';

  @override
  String get gamesLaunchSettings => '設定';

  @override
  String get gamesLaunchOpen => '擺好遊戲桌';

  @override
  String get gamesLaunchChange => '變更';

  @override
  String get gamesSetupByPlayers => '依人數決定';

  @override
  String get gamesSetupMinutes => '提示總時間';

  @override
  String get gamesSetupSpies => '間諜人數';

  @override
  String get gamesSetupSpiesDetail => '7 人以上才能有兩名';

  @override
  String get gamesSetupMafia => '黑手黨人數';

  @override
  String get gamesSetupCommissioner => '警長';

  @override
  String get gamesSetupCommissionerDetail => '每晚查驗一人';

  @override
  String get gamesSetupDoctor => '醫生';

  @override
  String get gamesSetupDoctorDetail => '每晚保護一人';

  @override
  String get gamesSetupWith => '有';

  @override
  String get gamesSetupWithout => '沒有';

  @override
  String get gamesSetupNight => '夜晚';

  @override
  String get gamesSetupDay => '白天';

  @override
  String get gamesSetupVote => '投票';

  @override
  String get gamesSetupHush => '關閉麥克風';

  @override
  String get gamesSetupHushDetail => '夜晚全員關閉，出局者直到結束';

  @override
  String get gamesSetupDeal => '由誰選角色';

  @override
  String get gamesSetupDealPlayers => '玩家互相選';

  @override
  String get gamesSetupDealRandom => '隨機';

  @override
  String get gamesSetupOwnWords => '自創角色';

  @override
  String get gamesSetupOwnWordsDetail => '可以寫題庫以外的任何人';

  @override
  String get gamesSetupTurn => '每題時間';

  @override
  String get gamesSetupNoLimit => '不限';

  @override
  String get gamesMenuTitle => '遊戲選項';

  @override
  String get gamesMenuChange => '變更遊戲…';

  @override
  String get gamesMenuLeave => '離開遊戲';

  @override
  String get gamesMenuRemove => '移除玩家';

  @override
  String get gamesResultsWinners => '獲勝者';

  @override
  String get gamesResultsAgain => '再玩一局';

  @override
  String get gamesResultsWait => '主持人可以再開一局。';

  @override
  String get gamesRulesOpen => '玩法說明';

  @override
  String gamesRulesTitle(String game) {
    return '$game：玩法說明';
  }

  @override
  String get gamesRulesSpy1 =>
      '先投票選出主題。每個人都會拿到寫著同一個詞的牌，只有間諜的牌上沒有詞。人多時會有兩名間諜，他們互不知情。';

  @override
  String get gamesRulesSpy2 => '輪流大聲說出提示，但不能說出那個詞。太模糊會被當成間諜，太明顯則會讓間諜猜到。';

  @override
  String get gamesRulesSpy3 =>
      '所有人都給過提示後，每局可以指控一次。計時暫停，其他人投票，必須全數同意；有兩名間諜時，允許一人反對。如果定罪的是無辜的人，間諜就贏了。';

  @override
  String get gamesRulesSpy4 =>
      '間諜也可以隨時說出那個詞：說對就贏，說錯就輸。時間到時進行最後一次投票，沒抓到間諜就算間諜獲勝。';

  @override
  String get gamesRulesMafia1 => '每個人都有秘密身分。黑手黨彼此認識，平民只知道自己。';

  @override
  String get gamesRulesMafia2 =>
      '夜晚黑手黨選出受害者，警長查驗一人，醫生保護一人。平民也要點選一名嫌疑人，這樣誰都不會露餡。第一晚不會有人死亡。';

  @override
  String get gamesRulesMafia3 =>
      '白天大家討論，然後投票決定誰出局。平手時再投一次，若仍平手就沒有人出局。出局的人自己決定要不要亮牌。';

  @override
  String get gamesRulesMafia4 => '黑手黨全數出局時，好人獲勝；黑手黨人數與其他人一樣多時，黑手黨獲勝。';

  @override
  String get gamesRulesWhoAmI1 => '每個人頭上都貼著一張寫有角色的紙條。你看得到所有人的，唯獨看不到自己的。';

  @override
  String get gamesRulesWhoAmI2 =>
      '輪到你時，大聲問一個能用「是」或「否」回答的問題，其他人點選答案。只要多數人沒有回答「否」，你就能繼續問。';

  @override
  String get gamesRulesWhoAmI3 => '覺得知道答案時就猜。猜對了就能看到自己的紙條並排上名次，猜錯了就換下一個人。';

  @override
  String get gamesRulesWhoAmI4 => '最先猜中的人贏得這一局。最後剩下的人還有三個問題，之後公開所有紙條。';

  @override
  String gamesCharacters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個角色',
    );
    return '$_temp0';
  }

  @override
  String gamesLobbyMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '還需要 $count 人。',
    );
    return '$_temp0';
  }

  @override
  String gamesLobbySeated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已有 $count 人入座',
    );
    return '$_temp0';
  }

  @override
  String gamesFactsSpies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 名間諜',
    );
    return '$_temp0';
  }

  @override
  String gamesFactsMafia(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 名黑手黨',
    );
    return '$_temp0';
  }

  @override
  String gamesSeatWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '贏了 $count 局',
    );
    return '$_temp0';
  }

  @override
  String get problemGameTextInvalid => '請寫一行，最多 60 個字元。';

  @override
  String get gamesNewer => '這個遊戲比你的應用程式新。請更新應用程式再玩。';

  @override
  String get problemNoSuchPreset => '伺服器上已經沒有這個題庫。';

  @override
  String get problemPresetBuiltIn => '這是伺服器內建的題庫，只能停用。';

  @override
  String problemPresetInvalid(String path, String detail) {
    return '題庫不符合格式：$path $detail';
  }

  @override
  String get problemTooManyPresets => '這個伺服器的題庫數量已達上限，請先刪除一個。';

  @override
  String get problemOnlyManagersRunGames => '只有管理這個頻道的人才能主持遊戲。';

  @override
  String get problemGameOff => '這個伺服器已關閉這款遊戲。';

  @override
  String get problemNoGame => '這個頻道目前沒有遊戲。';

  @override
  String get problemGameAlreadyOpen => '這個頻道已經有遊戲在進行。';

  @override
  String get problemGameSetupInvalid => '這些設定不適用於這款遊戲。';

  @override
  String problemGameNeedsPlayers(int min) {
    return '人數還不夠，這款遊戲至少要 $min 人。';
  }

  @override
  String problemGameFull(int max) {
    return '座位已滿，這款遊戲最多 $max 人。';
  }

  @override
  String get problemNotAPlayer => '你正在觀戰，沒有參加遊戲。';

  @override
  String get problemNotNow => '遊戲進行到這裡時不能這麼做。';

  @override
  String gamesMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分鐘',
    );
    return '$_temp0';
  }

  @override
  String gamesSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 秒',
    );
    return '$_temp0';
  }

  @override
  String gamesFactsHints(String time) {
    return '提示時間：$time';
  }

  @override
  String gamesFactsHint(String time) {
    return '每個提示 $time';
  }

  @override
  String get gamesFactsWords => '所有人都看得到詞表';

  @override
  String get gamesLaunchThemeVote => '主題由玩家在桌上投票決定。';

  @override
  String get gamesSetupHint => '每個提示的時間';

  @override
  String get gamesSetupWords => '顯示所有詞';

  @override
  String get gamesSetupWordsDetail => '所有人都看得到主題的詞表，對間諜較有利';

  @override
  String get gamesSpyDossier => '你的檔案';

  @override
  String gamesSpyTheme(String theme) {
    return '主題：$theme';
  }

  @override
  String get gamesSpyCardSpy => '你是間諜';

  @override
  String get gamesSpyCardSpyHint => '輪到你時，說些符合主題的模糊話。讓無辜的人被定罪，或猜出那個詞。';

  @override
  String gamesSpyCardSaid(String word) {
    return '你的詞：$word。';
  }

  @override
  String get gamesSpyTurnYours => '輪到你了：給個提示';

  @override
  String get gamesSpyTurnHow => '大聲給個提示，但別說出那個詞。沒有詞？那就裝作有。';

  @override
  String gamesSpyTurnOther(String name) {
    return '$name 給提示';
  }

  @override
  String gamesSpyTurnNext(String name) {
    return '下一位：$name';
  }

  @override
  String get gamesSpyTurnYouNext => '下一位就是你，先想好提示。';

  @override
  String get gamesSpyTurnSaid => '說完了';

  @override
  String get gamesSpyTurnPass => '輪到下一位';

  @override
  String get gamesSpyNotesTitle => '誰說了什麼';

  @override
  String get gamesSpyNotesPrivate => '只有你看得到自己的筆記。';

  @override
  String gamesSpyNotesOf(String name) {
    return '關於 $name 的筆記';
  }

  @override
  String get gamesSpyNotesPlaceholder => '給了什麼提示？';

  @override
  String get gamesSpyWordsTitle => '主題的詞';

  @override
  String get gamesSpyWordsHint => '點一下就能劃掉一個詞，只有你看得到。';

  @override
  String get gamesSpyThemesTitle => '投票選主題';

  @override
  String get gamesSpyThemesHint => '點選你想要的主題，開始前都可以改。';

  @override
  String get gamesSpyThemesSit => '由入座的人投票。';

  @override
  String get gamesSpyThemesDefault => '預設';

  @override
  String get gamesSpyThemesNone => '沒有人投票就用這個';

  @override
  String get gamesSpyThemesLeads => '目前領先';

  @override
  String gamesSpyThemesLeader(String theme) {
    return '「$theme」目前領先。';
  }

  @override
  String get gamesSpyThemesTie => '平手：由抽籤決定';

  @override
  String get gamesSpyAccuseOpen => '指控…';

  @override
  String get gamesSpyAccuseEarly => '所有人都給過提示後才能指控。';

  @override
  String get gamesSpyAccuseOnce => '每局可以指控一次。';

  @override
  String get gamesSpyAccuseUsed => '這一局你已經指控過了。';

  @override
  String get gamesSpyAccuseTitle => '你要指控誰？';

  @override
  String get gamesSpyAccuseDetail => '點選一個人，計時會暫停，由其他人投票。';

  @override
  String gamesSpyAccusationTitle(String suspect) {
    return '$suspect 是間諜嗎？';
  }

  @override
  String gamesSpyAccusationBy(String by) {
    return '由 $by 提出指控。';
  }

  @override
  String get gamesSpyAccusationAll => '必須所有人都同意。';

  @override
  String get gamesSpyAccusationButOne => '最多可以有一人不同意。';

  @override
  String gamesSpyAccusationYou(String by) {
    return '$by 指控你';
  }

  @override
  String get gamesSpyAccusationDefend => '趁其他人投票時，大聲為自己辯護。';

  @override
  String gamesSpyAccusationYours(String suspect) {
    return '你指控 $suspect';
  }

  @override
  String get gamesSpyAccusationConvince => '你已算投了同意，去說服其他人吧。';

  @override
  String gamesSpyAccusationStopped(String time) {
    return '計時暫停，還剩 $time';
  }

  @override
  String get gamesSpyAccusationChoice => '你的投票';

  @override
  String get gamesSpyAccusationYes => '是間諜';

  @override
  String get gamesSpyAccusationNo => '不是';

  @override
  String gamesSpyAccusationFailed(String suspect) {
    return '指控 $suspect 的票數不夠，繼續給提示。';
  }

  @override
  String get gamesSpyGuessOpen => '說出那個詞…';

  @override
  String get gamesSpyVotesTitle => '誰投票了';

  @override
  String get gamesSpyVotesIn => '已投票';

  @override
  String get gamesSpyVotesWaiting => '尚未投票';

  @override
  String get gamesSpyLastTap => '點選一張照片。最高票者被定罪，平手則間諜逃脫。';

  @override
  String get gamesSpyLastVoted => '已收到你的投票。所有人投完之前都能更改。';

  @override
  String get gamesSpyLastWatch => '每個人指出一名嫌疑人。最高票者被定罪，平手則間諜逃脫。';

  @override
  String get gamesSpyGuessTitle => '說出那個詞';

  @override
  String get gamesSpyGuessLabel => '那個詞';

  @override
  String get gamesSpyGuessSpy => '這一局會就此結束。說對則間諜獲勝，說錯則其他人獲勝。';

  @override
  String get gamesSpyGuessOthers =>
      '只有間諜能這麼做，你按了也不會怎樣。每個人都有這個按鈕，這樣畫面就不會洩漏誰是間諜。';

  @override
  String get gamesSpyGuessAction => '說出來';

  @override
  String gamesSpyJudgeTitle(String name) {
    return '$name 就是間諜。算對嗎？';
  }

  @override
  String get gamesSpyJudgeDetail => '把答案和你牌上的詞比較看看。只計算有詞的人的票。';

  @override
  String get gamesSpyJudgeWatch => '玩家正在比對答案和詞。';

  @override
  String get gamesSpyJudgeMine => '由其他人決定';

  @override
  String get gamesSpyJudgeMineDetail => '他們正在投票，看你說的是不是那個詞。';

  @override
  String get gamesSpyJudgeYes => '算對';

  @override
  String get gamesSpyJudgeNo => '不算';

  @override
  String get gamesSpyTagAccuse => '指控';

  @override
  String get gamesSpyTagVote => '投票';

  @override
  String get gamesSpyTagSuspect => '被指控';

  @override
  String get gamesSpyTagSpy => '間諜';

  @override
  String get gamesSpyEndCaught => '抓到間諜了';

  @override
  String get gamesSpyEndCalledOff => '這一局中止了';

  @override
  String gamesSpyEndConvicted(String player) {
    return '大家投對了：$player。';
  }

  @override
  String gamesSpyEndInnocent(String player) {
    return '大家投錯了，$player 不是間諜。';
  }

  @override
  String gamesSpyEndGuessed(String player, String guess) {
    return '$player 說中了那個詞：$guess。';
  }

  @override
  String gamesSpyEndWrong(String player, String guess) {
    return '$player 說錯了：$guess。';
  }

  @override
  String get gamesSpyEndNoVerdict => '最後的投票沒有結果。';

  @override
  String get gamesSpyEndTooFew => '間諜離開了，或剩下的人太少。沒有人獲勝。';

  @override
  String get gamesSpyEndWord => '那個詞';

  @override
  String get gamesSpyStampSolved => '破案';

  @override
  String get gamesSpyStampUnsolved => '懸案';

  @override
  String get gamesSpyStampCalledOff => '中止';

  @override
  String get gamesSpySealed => '密封的檔案';

  @override
  String get gamesSkipVote => '進入投票';

  @override
  String get gamesSkipNight => '進入夜晚';

  @override
  String get gamesSkipWord => '結束最後發言';

  @override
  String get gamesSkipQuestions => '開始提問';

  @override
  String get gamesSkipQuestion => '結束這個問題';

  @override
  String get gamesSkipTitle => '現在就繼續？';

  @override
  String get gamesSkipMessage => '無論還剩多少時間，這個階段都會立刻為所有人結束。';

  @override
  String get gamesSetupTheme => '沒有人投票時的主題';

  @override
  String get gamesSpyUntilVote => '距離最後投票';

  @override
  String gamesWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個詞',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyAmong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '你們之中有 $count 名間諜',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyLastTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '時間到。誰是間諜？',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyEndAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '間諜獲勝',
    );
    return '$_temp0';
  }

  @override
  String gamesSpyEndSpies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '間諜',
    );
    return '$_temp0';
  }

  @override
  String get gamesMafiaRoleCivilian => '平民';

  @override
  String get gamesMafiaRoleMafia => '黑手黨';

  @override
  String get gamesMafiaRoleCommissioner => '警長';

  @override
  String get gamesMafiaRoleDoctor => '醫生';

  @override
  String gamesMafiaRoleIs(String role) {
    return '身分：$role';
  }

  @override
  String get gamesMafiaRoleSecret => '身分保密到結束。';

  @override
  String get gamesMafiaAboutCivilian => '白天找出黑手黨，投票讓他們出局。';

  @override
  String get gamesMafiaAboutMafia => '夜晚選出受害者，白天假裝平民。';

  @override
  String get gamesMafiaAboutCommissioner => '每晚查驗一人，結果寫在你的筆記本裡。';

  @override
  String get gamesMafiaAboutDoctor => '每晚保護一人，也可以是自己，但不能連續兩晚保護同一人。';

  @override
  String get gamesMafiaCardsTitle => '身分牌已發下';

  @override
  String get gamesMafiaCardsDetail => '看看自己的牌，別讓別人看到。所有人準備好後，夜晚就會降臨。';

  @override
  String get gamesMafiaCardsWatch => '大家正在看自己的牌，準備好後夜晚就會降臨。';

  @override
  String get gamesMafiaCardsReady => '準備好了';

  @override
  String get gamesMafiaCardsDeck => '這一局有';

  @override
  String get gamesMafiaReady => '已準備好';

  @override
  String get gamesMafiaWaiting => '等待其他人。';

  @override
  String gamesMafiaNightTitle(int day) {
    return '第 $day 夜';
  }

  @override
  String get gamesMafiaNightAsleep => '全城沉睡中。蠟燭燃盡時，天就亮了。';

  @override
  String get gamesMafiaNightMafia => '今晚，城裡要失去誰？';

  @override
  String get gamesMafiaNightMafiaTeam => '今晚，城裡要失去誰？你們看得到彼此的標記，以多數為準。';

  @override
  String get gamesMafiaNightCommissioner => '今晚要查驗誰？天亮後結果會寫在筆記本裡。';

  @override
  String get gamesMafiaNightDoctor => '今晚要保護誰？';

  @override
  String get gamesMafiaNightCivilian => '你懷疑誰？這不影響結果，但能掩護正在行動的人。';

  @override
  String gamesMafiaNightMeetTeam(String names) {
    return '你們是同夥：$names。第一晚不會有人死亡，先標記一人，商量好計畫。';
  }

  @override
  String get gamesMafiaNightMeetAlone => '你是唯一的黑手黨。第一晚不會有人死亡，隨意標記一人。';

  @override
  String get gamesMafiaNightMeetDoctor => '第一晚沒有人有危險。隨意點一個人，以免露餡。';

  @override
  String get gamesMafiaNightPrivate => '你正在分享螢幕，所以今晚的任務寫在你的牌上。沒人看時再翻開。';

  @override
  String get gamesMafiaChange => '時間結束前都可以更改選擇。';

  @override
  String get gamesMafiaTagTeam => '同夥';

  @override
  String get gamesMafiaTagLastNight => '昨晚';

  @override
  String get gamesMafiaDayWaking => '全城醒來';

  @override
  String gamesMafiaDayTitle(int day) {
    return '第 $day 天';
  }

  @override
  String get gamesMafiaDayTalk => '大家討論吧。準備好的人夠多時就開始投票。';

  @override
  String get gamesMafiaDayCheck => '查驗結果都記在筆記本裡，翻開你的牌就能看到。';

  @override
  String get gamesMafiaDayReady => '準備投票';

  @override
  String gamesMafiaDayCount(int count, int needed) {
    return '已準備：$count／需要 $needed 人';
  }

  @override
  String get gamesMafiaPaperName => '早報';

  @override
  String gamesMafiaPaperKilled(String name) {
    return '$name 沒有醒來';
  }

  @override
  String get gamesMafiaPaperYou => '你沒有醒來';

  @override
  String get gamesMafiaPaperQuiet => '所有人都醒來了';

  @override
  String get gamesMafiaPaperQuietWhy => '沒有人死亡，至於原因，報上沒寫。';

  @override
  String get gamesMafiaPaperFirst => '黑手黨已經碰面。從下一晚起，誰都不安全。';

  @override
  String get gamesMafiaVoteTitle => '誰要離開這座城？';

  @override
  String get gamesMafiaVoteDetail => '開票前，誰投給誰都保密。';

  @override
  String get gamesMafiaVoteAgain => '平手，再投一次';

  @override
  String gamesMafiaVoteAmong(String names) {
    return '只在 $names 之間選。若再平手，就沒有人出局。';
  }

  @override
  String get gamesMafiaVoteNobody => '沒有人';

  @override
  String get gamesMafiaVoteVoted => '已投票';

  @override
  String gamesMafiaVoteCount(int count, int all) {
    return '已投票：$count／$all';
  }

  @override
  String get gamesMafiaVerdictCounting => '開票中';

  @override
  String get gamesMafiaVerdictOpen => '一張一張來。';

  @override
  String gamesMafiaVerdictOut(String name) {
    return '$name 離開這座城';
  }

  @override
  String get gamesMafiaVerdictYou => '你要離開這座城';

  @override
  String get gamesMafiaVerdictWord => '請讓對方說最後一句話。';

  @override
  String get gamesMafiaVerdictYourWord => '最後的發言權是你的。趁蠟燭燃盡前說吧。';

  @override
  String get gamesMafiaVerdictNobody => '沒有人出局';

  @override
  String get gamesMafiaVerdictTie => '票數相同。';

  @override
  String get gamesMafiaVerdictMost => '最多人選擇「沒有人」。';

  @override
  String get gamesMafiaVerdictNone => '沒有人投票。';

  @override
  String get gamesMafiaFallKilled => '夜晚遇害';

  @override
  String get gamesMafiaFallVotedOut => '被投票出局';

  @override
  String get gamesMafiaFallLeft => '已離開遊戲';

  @override
  String get gamesMafiaFallenYou => '你已出局。看著、聽著吧，存活者的身分保密到結束。';

  @override
  String get gamesMafiaHushNight => '你的麥克風在天亮前保持關閉。';

  @override
  String get gamesMafiaHushFallen => '你的麥克風會關閉到這一局結束。';

  @override
  String gamesMafiaNotesWith(String names) {
    return '同夥：$names';
  }

  @override
  String get gamesMafiaNotesAlone => '你單獨行動。';

  @override
  String get gamesMafiaNotesEmpty => '還沒有查驗紀錄。';

  @override
  String get gamesMafiaNotesNotMafia => '不是黑手黨';

  @override
  String gamesMafiaNotesLastNight(String name) {
    return '昨晚保護了 $name，今晚得換一個人。';
  }

  @override
  String get gamesMafiaEndTown => '好人獲勝';

  @override
  String get gamesMafiaEndTownWhy => '黑手黨已全數出局。';

  @override
  String get gamesMafiaEndHidden => '黑手黨獲勝';

  @override
  String get gamesMafiaEndHiddenWhy => '黑手黨人數已和其他人一樣多，這座城歸他們了。';

  @override
  String get gamesMafiaEndNobody => '沒有人獲勝';

  @override
  String get gamesMafiaEndNobodyWhy => '連續三個晝夜都沒有人出局。';

  @override
  String get gamesMafiaEndRoles => '身分揭曉';

  @override
  String get gamesMafiaEndStory => '這一局的經過';

  @override
  String get gamesMafiaEndChecks => '你的筆記本';

  @override
  String get gamesMafiaStoryMet => '黑手黨碰面，所有人都醒來了。';

  @override
  String get gamesMafiaStoryQuietNight => '所有人都醒來了。';

  @override
  String get gamesMafiaStoryQuietDay => '沒有人被投票出局。';

  @override
  String gamesMafiaStoryKilled(String name) {
    return '$name 沒有醒來。';
  }

  @override
  String gamesMafiaStoryVotedOut(String name) {
    return '全城投票讓 $name 出局。';
  }

  @override
  String gamesMafiaStoryLeft(String name) {
    return '$name 離開了遊戲。';
  }

  @override
  String gamesMafiaRevealCard(String name) {
    return '$name 的牌';
  }

  @override
  String get gamesMafiaRevealAsk => '要亮出你的牌嗎？';

  @override
  String get gamesMafiaRevealShow => '亮牌';

  @override
  String get gamesMafiaRevealHide => '繼續保密';

  @override
  String get gamesMafiaRevealSilence => '不選的話，牌會一直蓋著。';

  @override
  String gamesMafiaRevealChoosing(String name) {
    return '$name 正在決定要不要亮牌。';
  }

  @override
  String get gamesMafiaHushLeft => '你已離開這一局，麥克風會關閉到它結束。';

  @override
  String get gamesWhoAnswerYes => '是';

  @override
  String get gamesWhoAnswerNo => '否';

  @override
  String get gamesWhoAnswerUnsure => '不好說';

  @override
  String get gamesWhoAnswerYours => '你的答案';

  @override
  String get gamesWhoReady => '已準備好';

  @override
  String gamesWhoReadyCount(int count, int all) {
    return '已準備好：$count / $all';
  }

  @override
  String get gamesWhoOthers => '其他人';

  @override
  String get gamesWhoRoster => '誰是誰';

  @override
  String gamesWhoPlace(int place) {
    return '第 $place 名';
  }

  @override
  String gamesWhoStreak(int count) {
    return '連續 $count 題';
  }

  @override
  String get gamesWhoGaveUp => '已放棄';

  @override
  String get gamesWhoGiveUp => '放棄';

  @override
  String get gamesWhoGiveUpTitle => '要放棄嗎？';

  @override
  String get gamesWhoGiveUpMessage => '你會看到自己的紙條，之後繼續回答其他人的問題，但這一局不會有名次。';

  @override
  String get gamesWhoPass => '跳過';

  @override
  String get gamesWhoSharing => '你正在分享螢幕，所以紙條都折起來了。打開的話，大家都會看到。';

  @override
  String gamesWhoNoteOf(String name) {
    return '$name 的紙條';
  }

  @override
  String get gamesWhoNoteMine => '對你保密';

  @override
  String get gamesWhoNoteFolded => '已折起';

  @override
  String get gamesWhoNoteMineWhy => '除了你，大家都看得到這張紙條。問問他們吧。';

  @override
  String get gamesWhoNoteCovered => '你正在觀戰，所以紙條會折著直到這局結束，以免不小心透露提示。';

  @override
  String gamesWhoPickTitle(String name) {
    return '$name 是誰？';
  }

  @override
  String gamesWhoPickDetail(String name) {
    return '選一個角色，把紙條貼上去。除了 $name，大家都看得到。';
  }

  @override
  String get gamesWhoPickSearch => '尋找角色';

  @override
  String get gamesWhoPickSurprise => '給我驚喜';

  @override
  String get gamesWhoPickIdeas => '三個點子';

  @override
  String get gamesWhoPickNone => '這裡沒有叫這個名字的角色。';

  @override
  String gamesWhoPickWords(String text) {
    return '寫上「$text」';
  }

  @override
  String get gamesWhoPickWordsDetail => '不在清單中，用你自己的話';

  @override
  String get gamesWhoPickStick => '貼上去';

  @override
  String get gamesWhoPickLoadFailed => '無法載入角色。';

  @override
  String gamesWhoPickedTitle(String name) {
    return '你的紙條已貼在 $name 身上';
  }

  @override
  String get gamesWhoPickedDetail => '在所有人準備好之前都可以更換。這裡也有人正在為你選角色。';

  @override
  String get gamesWhoPickedChange => '換一個';

  @override
  String get gamesWhoWaitTitle => '大家正在寫紙條';

  @override
  String get gamesWhoWaitDetail => '每位玩家都在為另一個人選角色。所有紙條貼好後就開始提問。';

  @override
  String get gamesWhoTurnMine => '輪到你了，大聲問吧';

  @override
  String get gamesWhoTurnMineDetail => '問一個能用「是」或「否」回答的問題。';

  @override
  String get gamesWhoTurnYes => '大家回答「是」。繼續問吧。';

  @override
  String get gamesWhoTurnUnsure => '大家說不準。換個問題吧。';

  @override
  String gamesWhoTurnOther(String name) {
    return '$name 發問中';
  }

  @override
  String get gamesWhoTurnListen => '聽完問題後作答。';

  @override
  String get gamesWhoTurnAnswered => '在所有人作答之前都可以更改答案。';

  @override
  String get gamesWhoTurnWatch => '由玩家作答。';

  @override
  String get gamesWhoGuessOpen => '我知道我是誰';

  @override
  String get gamesWhoGuessTitle => '你是誰？';

  @override
  String get gamesWhoGuessDetail => '猜錯就換下一個人。';

  @override
  String get gamesWhoGuessSearch => '你的猜測';

  @override
  String gamesWhoGuessWords(String text) {
    return '說「$text」';
  }

  @override
  String get gamesWhoGuessWordsDetail => '不在清單中，由其他人決定算不算。';

  @override
  String get gamesWhoGuessKnown => '馬上就會知道對不對。';

  @override
  String get gamesWhoGuessSay => '這就是我';

  @override
  String get gamesWhoJudgeTitle => '算對嗎？';

  @override
  String gamesWhoJudgeDetail(String name) {
    return '$name 用了自己的說法。和紙條比較看看。';
  }

  @override
  String get gamesWhoJudgeWatch => '玩家正在和紙條比對。';

  @override
  String get gamesWhoJudgeMine => '由其他人決定';

  @override
  String get gamesWhoJudgeMineDetail => '他們正在投票，看你說的和紙條是否相符。';

  @override
  String get gamesWhoJudgeYes => '算對';

  @override
  String get gamesWhoJudgeNo => '不算';

  @override
  String get gamesWhoJudgeVoted => '已投票';

  @override
  String gamesWhoRevealSays(String guess) {
    return '我是$guess';
  }

  @override
  String gamesWhoRevealRight(String name, int place) {
    return '$name 獲得第 $place 名';
  }

  @override
  String gamesWhoRevealRightMine(int place) {
    return '就是你。你是第 $place 名';
  }

  @override
  String gamesWhoRevealWrong(String name) {
    return '猜錯了，$name 得繼續找';
  }

  @override
  String get gamesWhoRevealWrongMine => '那不是你。換下一個人。';

  @override
  String gamesWhoRevealNo(String name) {
    return '$name 得到的答案是「否」';
  }

  @override
  String get gamesWhoRevealNoMine => '大家回答「否」。換下一個人。';

  @override
  String gamesWhoRevealGaveUp(String name) {
    return '$name 放棄了';
  }

  @override
  String get gamesWhoRevealGaveUpMine => '原來你是這個角色';

  @override
  String get gamesWhoNotebookTitle => '我的筆記本';

  @override
  String get gamesWhoNotebookOnly => '只有你看得到';

  @override
  String get gamesWhoNotebookNow => '你在問什麼？';

  @override
  String get gamesWhoNotebookUnnamed => '你問了什麼？';

  @override
  String gamesWhoNotebookNot(String guess) {
    return '不是$guess';
  }

  @override
  String get gamesWhoNotebookEmpty => '你的問題得到的答案會記在這裡。';

  @override
  String gamesWhoEndFirst(String name) {
    return '$name 最先猜中';
  }

  @override
  String get gamesWhoEndFirstMine => '你最先猜中';

  @override
  String get gamesWhoEndNobody => '沒有人猜中';

  @override
  String gamesWhoEndYou(String name) {
    return '你的紙條上寫著：$name。';
  }

  @override
  String get gamesWhoEndNotGuessed => '沒猜中';

  @override
  String gamesWhoSharingPick(String name) {
    return '你正在分享螢幕，$name 看得到你選了什麼。';
  }

  @override
  String gamesWhoQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個問題',
    );
    return '$_temp0';
  }

  @override
  String gamesWhoLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '還剩 $count 個問題。',
    );
    return '$_temp0';
  }

  @override
  String gamesWhoEndAfter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '用了 $count 個問題',
    );
    return '$_temp0';
  }

  @override
  String gamesWhoPickFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個結果',
    );
    return '$_temp0';
  }

  @override
  String get gamesLeaveTitle => '要離開遊戲嗎？';

  @override
  String get gamesLeaveMessage => '你無法再回到這一局。';

  @override
  String gamesRemoveTitle(String name) {
    return '要移除 $name 嗎？';
  }

  @override
  String get gamesRemoveMessage => '對方無法再回到這一局。';

  @override
  String get gamesRemoveAction => '移除';

  @override
  String gamesLobbyStanding(String names) {
    return '還沒入座：$names';
  }
}
