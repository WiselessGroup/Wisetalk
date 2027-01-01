import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('ja'),
    Locale('pt'),
    Locale('ru'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// Under the logo when the server set no tagline of its own.
  ///
  /// In en, this message translates to:
  /// **'Voice and video chat for your community'**
  String get brandingTagline;

  /// No description provided for @brandingSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get brandingSignIn;

  /// The account button when the server named its identity provider.
  ///
  /// In en, this message translates to:
  /// **'Sign In with {provider}'**
  String brandingSignInWith(String provider);

  /// No description provided for @brandingHostedBy.
  ///
  /// In en, this message translates to:
  /// **'Hosted by {community}.'**
  String brandingHostedBy(String community);

  /// Back to the list of servers.
  ///
  /// In en, this message translates to:
  /// **'Servers'**
  String get signInServers;

  /// No description provided for @signInUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server.'**
  String get signInUnreachable;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// While the browser is open for signing in with an account.
  ///
  /// In en, this message translates to:
  /// **'Continue in Your Browser…'**
  String get signInInBrowser;

  /// No description provided for @signInAccountHelp.
  ///
  /// In en, this message translates to:
  /// **'Your name, avatar and summons follow you everywhere.'**
  String get signInAccountHelp;

  /// Between signing in with an account and joining as a guest.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get signInOr;

  /// No description provided for @signInGuest.
  ///
  /// In en, this message translates to:
  /// **'Join as a guest'**
  String get signInGuest;

  /// No description provided for @signInGuestName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get signInGuestName;

  /// No description provided for @signInGuestHelp.
  ///
  /// In en, this message translates to:
  /// **'Guests can talk and listen. They share video only if their invite allows it, and can’t be summoned.'**
  String get signInGuestHelp;

  /// No description provided for @signInJoining.
  ///
  /// In en, this message translates to:
  /// **'Joining…'**
  String get signInJoining;

  /// No description provided for @signInAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as Guest'**
  String get signInAsGuest;

  /// No description provided for @signInNobody.
  ///
  /// In en, this message translates to:
  /// **'This server lets nobody in right now.'**
  String get signInNobody;

  /// No description provided for @signInGuestsClosed.
  ///
  /// In en, this message translates to:
  /// **'Guest sign-in is closed for now.'**
  String get signInGuestsClosed;

  /// No description provided for @signInEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Calls are end-to-end encrypted.'**
  String get signInEncrypted;

  /// No description provided for @signInNameLength.
  ///
  /// In en, this message translates to:
  /// **'A name is 1 to 32 characters.'**
  String get signInNameLength;

  /// No description provided for @callMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get callMute;

  /// No description provided for @callUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get callUnmute;

  /// Tooltip of the microphone button with Push to Talk.
  ///
  /// In en, this message translates to:
  /// **'Hold {key} to talk, click to mute'**
  String talkHold(String key);

  /// The same on a phone, where the button itself is held.
  ///
  /// In en, this message translates to:
  /// **'Hold to talk, tap to mute'**
  String get talkHoldHere;

  /// The same while the key is held and the others hear you.
  ///
  /// In en, this message translates to:
  /// **'Talking'**
  String get talkTalking;

  /// No description provided for @callCameraOn.
  ///
  /// In en, this message translates to:
  /// **'Turn Camera On'**
  String get callCameraOn;

  /// No description provided for @callCameraOff.
  ///
  /// In en, this message translates to:
  /// **'Turn Camera Off'**
  String get callCameraOff;

  /// No description provided for @callShareScreen.
  ///
  /// In en, this message translates to:
  /// **'Share Screen'**
  String get callShareScreen;

  /// No description provided for @callStopSharing.
  ///
  /// In en, this message translates to:
  /// **'Stop Sharing'**
  String get callStopSharing;

  /// No description provided for @callLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get callLeave;

  /// Android: the name of the ongoing call notification's channel in the system settings.
  ///
  /// In en, this message translates to:
  /// **'Calls'**
  String get callServiceChannel;

  /// Android: the ongoing call notification, under the channel name.
  ///
  /// In en, this message translates to:
  /// **'In a voice call'**
  String get callServiceInCall;

  /// Android: the ongoing call notification while sharing the screen.
  ///
  /// In en, this message translates to:
  /// **'Sharing your screen'**
  String get callServiceSharing;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsNicknames.
  ///
  /// In en, this message translates to:
  /// **'Nicknames Instead of Names'**
  String get settingsNicknames;

  /// No description provided for @settingsNicknamesDetail.
  ///
  /// In en, this message translates to:
  /// **'Only you see people this way'**
  String get settingsNicknamesDetail;

  /// No description provided for @settingsSystemDefault.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get settingsSystemDefault;

  /// No description provided for @settingsDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get settingsDone;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat of {channel}'**
  String chatTitle(String channel);

  /// Under the chat title while the chat is empty.
  ///
  /// In en, this message translates to:
  /// **'Messages vanish 4 h after the last one'**
  String get chatVanishes;

  /// Under the chat title: when the chat clears itself.
  ///
  /// In en, this message translates to:
  /// **'Clears in {hours} h {minutes} min unless someone writes'**
  String chatClearsInHours(int hours, int minutes);

  /// Under the chat title: when the chat clears itself.
  ///
  /// In en, this message translates to:
  /// **'Clears in {minutes} min unless someone writes'**
  String chatClearsInMinutes(int minutes);

  /// No description provided for @chatClose.
  ///
  /// In en, this message translates to:
  /// **'Close Chat'**
  String get chatClose;

  /// No description provided for @chatEmpty.
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Say hi!'**
  String get chatEmpty;

  /// While the chat history loads.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get chatLoading;

  /// No description provided for @chatGettingKey.
  ///
  /// In en, this message translates to:
  /// **'Getting the chat key…'**
  String get chatGettingKey;

  /// No description provided for @chatSendingPicture.
  ///
  /// In en, this message translates to:
  /// **'Sending the picture…'**
  String get chatSendingPicture;

  /// No description provided for @chatPreparingPicture.
  ///
  /// In en, this message translates to:
  /// **'Preparing the picture…'**
  String get chatPreparingPicture;

  /// No description provided for @chatAddPicture.
  ///
  /// In en, this message translates to:
  /// **'Add Picture'**
  String get chatAddPicture;

  /// Hint in the chat composer.
  ///
  /// In en, this message translates to:
  /// **'Message {channel}'**
  String chatMessageTo(String channel);

  /// No description provided for @chatSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// In place of a message this device cannot decrypt.
  ///
  /// In en, this message translates to:
  /// **'Encrypted with a key this device doesn\'t have: sent before it joined the chat.'**
  String get chatLocked;

  /// Next to the name of a guest who wrote a message.
  ///
  /// In en, this message translates to:
  /// **'guest'**
  String get chatGuest;

  /// No description provided for @chatDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete Message'**
  String get chatDeleteMessage;

  /// The button that opens the menu of a message; name is who wrote it.
  ///
  /// In en, this message translates to:
  /// **'Options for the message from {name}'**
  String chatMessageOptions(String name);

  /// No description provided for @chatReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get chatReply;

  /// No description provided for @chatCopyText.
  ///
  /// In en, this message translates to:
  /// **'Copy Text'**
  String get chatCopyText;

  /// No description provided for @chatOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Open Link'**
  String get chatOpenLink;

  /// No description provided for @chatCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy Link'**
  String get chatCopyLink;

  /// No description provided for @chatCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied.'**
  String get chatCopied;

  /// In a reply, in place of the words of a message that has only a picture.
  ///
  /// In en, this message translates to:
  /// **'a picture'**
  String get chatPictureQuoted;

  /// No description provided for @chatSavePicture.
  ///
  /// In en, this message translates to:
  /// **'Save Picture'**
  String get chatSavePicture;

  /// No description provided for @chatPictureSaved.
  ///
  /// In en, this message translates to:
  /// **'Picture saved.'**
  String get chatPictureSaved;

  /// No description provided for @chatPictureNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The picture could not be saved.'**
  String get chatPictureNotSaved;

  /// The file type filter in the dialog for picking a picture to send.
  ///
  /// In en, this message translates to:
  /// **'Pictures'**
  String get chatPictures;

  /// No description provided for @chatInvalidMessage.
  ///
  /// In en, this message translates to:
  /// **'A message is 1 to 2000 characters, without control characters.'**
  String get chatInvalidMessage;

  /// The reason is the server's message.
  ///
  /// In en, this message translates to:
  /// **'The picture didn\'t go out: {reason}'**
  String chatPictureNotSent(String reason);

  /// In place of a chat picture that did not load.
  ///
  /// In en, this message translates to:
  /// **'Picture didn\'t load'**
  String get pictureFailed;

  /// No description provided for @pictureTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This picture is too large.'**
  String get pictureTooLarge;

  /// No description provided for @pictureUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This picture can\'t be read.'**
  String get pictureUnreadable;

  /// Toast: someone I met before is in my call from a device I have not seen.
  ///
  /// In en, this message translates to:
  /// **'{name} joined from a new device.'**
  String trustNewDevice(String name);

  /// Toast: devices added to my own account since I last looked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{A new device signed in to your account.} other{{count} new devices signed in to your account.}}'**
  String trustMineAdded(int count);

  /// No description provided for @trustMineChanged.
  ///
  /// In en, this message translates to:
  /// **'Careful: a device of your account came with another key.'**
  String get trustMineChanged;

  /// Tooltip of the key mark next to someone in my call whose device key changed.
  ///
  /// In en, this message translates to:
  /// **'Careful: their device key has changed.'**
  String get personKeyChanged;

  /// Linux: the action of a system notification, which opens what it is about.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get notificationOpen;

  /// Android: the name of the notification channel in the system settings.
  ///
  /// In en, this message translates to:
  /// **'Messages and summons'**
  String get notificationChannel;

  /// System notification title: someone summons me into their channel.
  ///
  /// In en, this message translates to:
  /// **'{caller} is calling you'**
  String notificationSummonTitle(String caller);

  /// System notification text under notificationSummonTitle.
  ///
  /// In en, this message translates to:
  /// **'Join {channel}'**
  String notificationSummonBody(String channel);

  /// No description provided for @signInErrorRefused.
  ///
  /// In en, this message translates to:
  /// **'Sign-in was cancelled.'**
  String get signInErrorRefused;

  /// No description provided for @signInErrorExpired.
  ///
  /// In en, this message translates to:
  /// **'Sign-in took too long. Try again.'**
  String get signInErrorExpired;

  /// No description provided for @signInErrorBanned.
  ///
  /// In en, this message translates to:
  /// **'This account is banned on this server.'**
  String get signInErrorBanned;

  /// No description provided for @signInErrorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Account sign-in is not available right now.'**
  String get signInErrorUnavailable;

  /// No description provided for @signInErrorFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed. Try again.'**
  String get signInErrorFailed;

  /// No description provided for @signInErrorProviderGone.
  ///
  /// In en, this message translates to:
  /// **'This sign-in method was turned off on this server. Choose another one.'**
  String get signInErrorProviderGone;

  /// No description provided for @signInErrorLinkedElsewhere.
  ///
  /// In en, this message translates to:
  /// **'This sign-in already belongs to another account. Sign in with that account.'**
  String get signInErrorLinkedElsewhere;

  /// No description provided for @signInErrorLinkNeedsAccount.
  ///
  /// In en, this message translates to:
  /// **'Sign in first, then add another sign-in method in the web client.'**
  String get signInErrorLinkNeedsAccount;

  /// No description provided for @signInErrorDisabled.
  ///
  /// In en, this message translates to:
  /// **'Your account is turned off at its sign-in provider. Ask whoever runs it to turn it back on.'**
  String get signInErrorDisabled;

  /// No description provided for @signInNoBrowser.
  ///
  /// In en, this message translates to:
  /// **'Can\'t open the browser to sign in.'**
  String get signInNoBrowser;

  /// The page the browser shows after signing in for the app.
  ///
  /// In en, this message translates to:
  /// **'You\'re signed in. You can close this tab and go back to Wisetalk.'**
  String get signInBrowserDone;

  /// The page the browser shows when signing in for the app failed.
  ///
  /// In en, this message translates to:
  /// **'Signing in did not work. Go back to Wisetalk to try again.'**
  String get signInBrowserFailed;

  /// No description provided for @updatesNotSelfUpdating.
  ///
  /// In en, this message translates to:
  /// **'This build of Wisetalk doesn’t update itself.'**
  String get updatesNotSelfUpdating;

  /// No description provided for @updatesCannotCheck.
  ///
  /// In en, this message translates to:
  /// **'Cannot check for updates. Try again later.'**
  String get updatesCannotCheck;

  /// After Check for Updates: a new version is downloaded; Restart to Update is the button that applies it.
  ///
  /// In en, this message translates to:
  /// **'Wisetalk {version} is ready: Restart to Update.'**
  String updatesReady(String version);

  /// After Check for Updates: a newer version the browser downloads; Update to … is the button for it.
  ///
  /// In en, this message translates to:
  /// **'Wisetalk {version} is out: Update to {version}.'**
  String updatesAvailable(String version);

  /// After Check for Updates: nothing newer.
  ///
  /// In en, this message translates to:
  /// **'Wisetalk {version} is the latest.'**
  String updatesLatest(String version);

  /// No description provided for @voiceMutedByModerator.
  ///
  /// In en, this message translates to:
  /// **'A moderator muted you; only they can lift it.'**
  String get voiceMutedByModerator;

  /// No description provided for @voiceCameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera unavailable.'**
  String get voiceCameraUnavailable;

  /// No description provided for @voiceCannotSwitchCamera.
  ///
  /// In en, this message translates to:
  /// **'Cannot switch to that camera.'**
  String get voiceCannotSwitchCamera;

  /// No description provided for @voiceScreenUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Screen sharing unavailable.'**
  String get voiceScreenUnavailable;

  /// No description provided for @voiceServerMuted.
  ///
  /// In en, this message translates to:
  /// **'A moderator muted you.'**
  String get voiceServerMuted;

  /// No description provided for @voiceServerMutedBy.
  ///
  /// In en, this message translates to:
  /// **'{by} muted you.'**
  String voiceServerMutedBy(String by);

  /// No description provided for @voiceServerUnmuted.
  ///
  /// In en, this message translates to:
  /// **'A moderator lifted your mute. Unmute when you are ready.'**
  String get voiceServerUnmuted;

  /// No description provided for @voiceServerUnmutedBy.
  ///
  /// In en, this message translates to:
  /// **'{by} lifted your mute. Unmute when you are ready.'**
  String voiceServerUnmutedBy(String by);

  /// The reason is the server's message.
  ///
  /// In en, this message translates to:
  /// **'You left the channel: {reason}.'**
  String voiceKicked(String reason);

  /// No description provided for @voiceCannotConnect.
  ///
  /// In en, this message translates to:
  /// **'Cannot connect to voice.'**
  String get voiceCannotConnect;

  /// No description provided for @voiceMicrophoneUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Microphone unavailable: you can listen, but not speak.'**
  String get voiceMicrophoneUnavailable;

  /// No description provided for @voiceCleaningFailed.
  ///
  /// In en, this message translates to:
  /// **'Voice cleaning does not work on this computer. Simpler noise suppression is on instead.'**
  String get voiceCleaningFailed;

  /// No description provided for @voiceListenOnly.
  ///
  /// In en, this message translates to:
  /// **'You can only listen in this channel.'**
  String get voiceListenOnly;

  /// The name on my own video tile.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get videoYou;

  /// Ping or jitter in milliseconds.
  ///
  /// In en, this message translates to:
  /// **'{value} ms'**
  String connectionMilliseconds(int value);

  /// No description provided for @connectionSignedOut.
  ///
  /// In en, this message translates to:
  /// **'You were signed out.'**
  String get connectionSignedOut;

  /// No description provided for @apiUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server.'**
  String get apiUnreachable;

  /// No description provided for @apiUnreachableCheck.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Check the address and your connection.'**
  String get apiUnreachableCheck;

  /// No description provided for @apiNotWisetalk.
  ///
  /// In en, this message translates to:
  /// **'That doesn\'t look like a Wisetalk server.'**
  String get apiNotWisetalk;

  /// A refusal without a message of the server's own; status is the HTTP status code.
  ///
  /// In en, this message translates to:
  /// **'The server said no ({status}).'**
  String apiRefused(int status);

  /// Linux: the app menu entry's comment.
  ///
  /// In en, this message translates to:
  /// **'Voice and video chat for one community'**
  String get desktopComment;

  /// Menu header for yourself.
  ///
  /// In en, this message translates to:
  /// **'{name} (you)'**
  String personYou(String name);

  /// No description provided for @personAudioVideoSettings.
  ///
  /// In en, this message translates to:
  /// **'Audio and Video Settings…'**
  String get personAudioVideoSettings;

  /// How loud someone is for me, in their menu.
  ///
  /// In en, this message translates to:
  /// **'Volume {percent}%'**
  String personVolume(int percent);

  /// No description provided for @personMuteForMe.
  ///
  /// In en, this message translates to:
  /// **'Mute for Me'**
  String get personMuteForMe;

  /// No description provided for @personGuest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get personGuest;

  /// No description provided for @personUnmuteForMe.
  ///
  /// In en, this message translates to:
  /// **'Unmute for Me'**
  String get personUnmuteForMe;

  /// No description provided for @moderationServerMute.
  ///
  /// In en, this message translates to:
  /// **'Server Mute'**
  String get moderationServerMute;

  /// No description provided for @moderationLiftServerMute.
  ///
  /// In en, this message translates to:
  /// **'Lift Server Mute'**
  String get moderationLiftServerMute;

  /// No description provided for @moderationMove.
  ///
  /// In en, this message translates to:
  /// **'Move to…'**
  String get moderationMove;

  /// No description provided for @moderationMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Move {name} to'**
  String moderationMoveTitle(String name);

  /// No description provided for @moderationMovedYou.
  ///
  /// In en, this message translates to:
  /// **'{by} moved you to {channel}.'**
  String moderationMovedYou(String by, String channel);

  /// No description provided for @moderationKick.
  ///
  /// In en, this message translates to:
  /// **'Kick from Channel'**
  String get moderationKick;

  /// No description provided for @moderationKickGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Kick {name}?'**
  String moderationKickGuestTitle(String name);

  /// No description provided for @moderationKickGuestMessage.
  ///
  /// In en, this message translates to:
  /// **'Guests have no account, so for a day nobody from their address can come in as a guest. If others share that address, an office for example, they are kept out too. Only an admin can lift this early.'**
  String get moderationKickGuestMessage;

  /// No description provided for @personMakeServerAdmin.
  ///
  /// In en, this message translates to:
  /// **'Make Server Admin'**
  String get personMakeServerAdmin;

  /// No description provided for @personRemoveServerAdmin.
  ///
  /// In en, this message translates to:
  /// **'Remove Server Admin'**
  String get personRemoveServerAdmin;

  /// No description provided for @personNowAdmin.
  ///
  /// In en, this message translates to:
  /// **'{name} is now a server admin.'**
  String personNowAdmin(String name);

  /// No description provided for @personNowMember.
  ///
  /// In en, this message translates to:
  /// **'{name} is now a member.'**
  String personNowMember(String name);

  /// No description provided for @moderationBan.
  ///
  /// In en, this message translates to:
  /// **'Ban from Server…'**
  String get moderationBan;

  /// No description provided for @moderationBanTitle.
  ///
  /// In en, this message translates to:
  /// **'Ban {name}?'**
  String moderationBanTitle(String name);

  /// No description provided for @moderationBanConfirm.
  ///
  /// In en, this message translates to:
  /// **'Ban {name} from this server? Their sessions end right away.'**
  String moderationBanConfirm(String name);

  /// The button that confirms a ban.
  ///
  /// In en, this message translates to:
  /// **'Ban'**
  String get moderationBanAction;

  /// No description provided for @moderationBanned.
  ///
  /// In en, this message translates to:
  /// **'{name} is banned.'**
  String moderationBanned(String name);

  /// No description provided for @moderationBanGuest.
  ///
  /// In en, this message translates to:
  /// **'Ban Guest for a Day…'**
  String get moderationBanGuest;

  /// No description provided for @moderationBanGuestConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} and block guests from their address for a day?'**
  String moderationBanGuestConfirm(String name);

  /// No description provided for @moderationGuestBanned.
  ///
  /// In en, this message translates to:
  /// **'{name} is out; their address is blocked for a day.'**
  String moderationGuestBanned(String name);

  /// No description provided for @channelMakeOwner.
  ///
  /// In en, this message translates to:
  /// **'Make Owner of {channel}'**
  String channelMakeOwner(String channel);

  /// No description provided for @channelRemoveOwner.
  ///
  /// In en, this message translates to:
  /// **'Remove as Owner of {channel}'**
  String channelRemoveOwner(String channel);

  /// No description provided for @channelNewOwner.
  ///
  /// In en, this message translates to:
  /// **'{name} now owns {channel}.'**
  String channelNewOwner(String name, String channel);

  /// No description provided for @channelNoOwner.
  ///
  /// In en, this message translates to:
  /// **'{channel} has no owner now.'**
  String channelNoOwner(String channel);

  /// No description provided for @spaceMakeOwner.
  ///
  /// In en, this message translates to:
  /// **'Make Owner of {space}'**
  String spaceMakeOwner(String space);

  /// No description provided for @spaceRemoveOwner.
  ///
  /// In en, this message translates to:
  /// **'Remove as Owner of {space}'**
  String spaceRemoveOwner(String space);

  /// No description provided for @spaceNewOwner.
  ///
  /// In en, this message translates to:
  /// **'{name} now owns {space}.'**
  String spaceNewOwner(String name, String space);

  /// No description provided for @spaceNoOwner.
  ///
  /// In en, this message translates to:
  /// **'{space} has no owner now.'**
  String spaceNoOwner(String space);

  /// Under the channel name in its menu.
  ///
  /// In en, this message translates to:
  /// **'Audio up to {kbps} kbps, stereo'**
  String channelAudioStereo(int kbps);

  /// Under the channel name in its menu.
  ///
  /// In en, this message translates to:
  /// **'Audio up to {kbps} kbps, mono'**
  String channelAudioMono(int kbps);

  /// No description provided for @channelJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get channelJoin;

  /// No description provided for @channelOpenChat.
  ///
  /// In en, this message translates to:
  /// **'Open Chat'**
  String get channelOpenChat;

  /// No description provided for @channelOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Channel Settings…'**
  String get channelOpenSettings;

  /// No description provided for @channelCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy Channel Link'**
  String get channelCopyLink;

  /// No description provided for @channelLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link to {channel} copied.'**
  String channelLinkCopied(String channel);

  /// After following a link to a channel this person may not enter.
  ///
  /// In en, this message translates to:
  /// **'That channel is not open to you.'**
  String get channelNotOpen;

  /// No description provided for @linkLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave This Call?'**
  String get linkLeaveTitle;

  /// After following a link while in a call. {channel}: the channel of that call.
  ///
  /// In en, this message translates to:
  /// **'A link leads somewhere else. Following it takes you out of the call in {channel}.'**
  String linkLeaveMessage(String channel);

  /// No description provided for @inviteCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy Invite Link'**
  String get inviteCopyLink;

  /// No description provided for @inviteCopied.
  ///
  /// In en, this message translates to:
  /// **'Invite link to {channel} copied.'**
  String inviteCopied(String channel);

  /// No description provided for @inviteCopiedWithKey.
  ///
  /// In en, this message translates to:
  /// **'Invite to {channel} copied. Once someone uses it, it lets anyone in for 10 minutes; unused, it lasts a day.'**
  String inviteCopiedWithKey(String channel);

  /// No description provided for @inviteCopiedRestricted.
  ///
  /// In en, this message translates to:
  /// **'Invite link to {channel} copied. It only works for people the channel already lets in.'**
  String inviteCopiedRestricted(String channel);

  /// No description provided for @inviteCannotCreate.
  ///
  /// In en, this message translates to:
  /// **'Cannot create an invite.'**
  String get inviteCannotCreate;

  /// No description provided for @inviteWithOptions.
  ///
  /// In en, this message translates to:
  /// **'Invite with Options…'**
  String get inviteWithOptions;

  /// No description provided for @inviteOptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite to {channel}'**
  String inviteOptionsTitle(String channel);

  /// No description provided for @inviteWorks.
  ///
  /// In en, this message translates to:
  /// **'Works'**
  String get inviteWorks;

  /// No description provided for @inviteDay.
  ///
  /// In en, this message translates to:
  /// **'Until it’s used'**
  String get inviteDay;

  /// No description provided for @inviteDayHint.
  ///
  /// In en, this message translates to:
  /// **'The link works for a day. Once someone uses it, it lets anyone in for 10 minutes and then stops.'**
  String get inviteDayHint;

  /// No description provided for @inviteDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{For {count} day} other{For {count} days}}'**
  String inviteDays(int count);

  /// No description provided for @inviteOpenHint.
  ///
  /// In en, this message translates to:
  /// **'Anyone who has the link gets in until then, however many people use it. The web client lists a channel’s invites and revokes them.'**
  String get inviteOpenHint;

  /// No description provided for @inviteCustom.
  ///
  /// In en, this message translates to:
  /// **'Until a time you choose'**
  String get inviteCustom;

  /// No description provided for @inviteUntil.
  ///
  /// In en, this message translates to:
  /// **'Until'**
  String get inviteUntil;

  /// No description provided for @inviteVideo.
  ///
  /// In en, this message translates to:
  /// **'Camera and screen for guests'**
  String get inviteVideo;

  /// No description provided for @inviteOlderServer.
  ///
  /// In en, this message translates to:
  /// **'This server makes links for a day only: once someone uses one, it lets anyone in for 10 minutes.'**
  String get inviteOlderServer;

  /// No description provided for @inviteCopiedUntil.
  ///
  /// In en, this message translates to:
  /// **'Invite to {channel} copied. It lets anyone in until {when}.'**
  String inviteCopiedUntil(String channel, String when);

  /// No description provided for @inviteJoined.
  ///
  /// In en, this message translates to:
  /// **'You joined {channel} with your microphone off.'**
  String inviteJoined(String channel);

  /// No description provided for @spaceNewChannel.
  ///
  /// In en, this message translates to:
  /// **'New Channel in Space…'**
  String get spaceNewChannel;

  /// No description provided for @spaceOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Space Settings…'**
  String get spaceOpenSettings;

  /// No description provided for @spaceDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete Space…'**
  String get spaceDelete;

  /// No description provided for @spaceDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete the space {space}? Its channels move to the top level.'**
  String spaceDeleteConfirm(String space);

  /// No description provided for @workspaceMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move Up'**
  String get workspaceMoveUp;

  /// No description provided for @workspaceMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move Down'**
  String get workspaceMoveDown;

  /// No description provided for @workspaceCannotReorder.
  ///
  /// In en, this message translates to:
  /// **'Cannot reorder.'**
  String get workspaceCannotReorder;

  /// No description provided for @channelSettingsKbps.
  ///
  /// In en, this message translates to:
  /// **'{kbps} kbps'**
  String channelSettingsKbps(int kbps);

  /// No description provided for @channelSettingsKbpsSpeech.
  ///
  /// In en, this message translates to:
  /// **'{kbps} kbps (speech)'**
  String channelSettingsKbpsSpeech(int kbps);

  /// No description provided for @channelSettingsKbpsMusic.
  ///
  /// In en, this message translates to:
  /// **'{kbps} kbps (music)'**
  String channelSettingsKbpsMusic(int kbps);

  /// No description provided for @createNewChannel.
  ///
  /// In en, this message translates to:
  /// **'New Channel'**
  String get createNewChannel;

  /// No description provided for @createNewSpace.
  ///
  /// In en, this message translates to:
  /// **'New Space'**
  String get createNewSpace;

  /// No description provided for @createSubmit.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get createSubmit;

  /// A choice: create a channel.
  ///
  /// In en, this message translates to:
  /// **'Channel'**
  String get createChannel;

  /// A choice: create a space.
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get createSpace;

  /// No description provided for @createChannelHint.
  ///
  /// In en, this message translates to:
  /// **'A voice room people join, with its own chat.'**
  String get createChannelHint;

  /// No description provided for @createSpaceHint.
  ///
  /// In en, this message translates to:
  /// **'A folder that groups channels in the sidebar.'**
  String get createSpaceHint;

  /// An example name for a new channel.
  ///
  /// In en, this message translates to:
  /// **'Team Blue'**
  String get createChannelPlaceholder;

  /// No description provided for @channelSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Channel Settings'**
  String get channelSettingsTitle;

  /// No description provided for @channelSettingsOwnerHint.
  ///
  /// In en, this message translates to:
  /// **'The owner manages this channel. Only admins choose who owns it.'**
  String get channelSettingsOwnerHint;

  /// No description provided for @channelSettingsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}? Everyone inside is dropped.'**
  String channelSettingsDeleteConfirm(String name);

  /// No description provided for @channelSettingsPeopleAndSound.
  ///
  /// In en, this message translates to:
  /// **'People and Sound'**
  String get channelSettingsPeopleAndSound;

  /// No description provided for @channelSettingsMaxPeople.
  ///
  /// In en, this message translates to:
  /// **'Max People'**
  String get channelSettingsMaxPeople;

  /// No description provided for @channelSettingsNoLimit.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get channelSettingsNoLimit;

  /// No description provided for @channelSettingsAudioQuality.
  ///
  /// In en, this message translates to:
  /// **'Audio Quality'**
  String get channelSettingsAudioQuality;

  /// No description provided for @channelSettingsStereo.
  ///
  /// In en, this message translates to:
  /// **'Stereo'**
  String get channelSettingsStereo;

  /// No description provided for @channelSettingsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete Channel…'**
  String get channelSettingsDelete;

  /// Which space a channel is in.
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get manageSpace;

  /// Who owns a channel or a space.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get manageOwner;

  /// No description provided for @manageAccess.
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get manageAccess;

  /// No description provided for @spaceSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Space Settings'**
  String get spaceSettingsTitle;

  /// No description provided for @spaceSettingsOwnerHint.
  ///
  /// In en, this message translates to:
  /// **'The owner manages the space and every channel in it. Only admins choose who owns it.'**
  String get spaceSettingsOwnerHint;

  /// No description provided for @accessAccountsOnly.
  ///
  /// In en, this message translates to:
  /// **'Accounts Only'**
  String get accessAccountsOnly;

  /// No description provided for @accessAccountsOnlyDetail.
  ///
  /// In en, this message translates to:
  /// **'Everyone with an account, guests who have one too. To keep them out, use Whitelist Only.'**
  String get accessAccountsOnlyDetail;

  /// No description provided for @accessWhitelistOnly.
  ///
  /// In en, this message translates to:
  /// **'Whitelist Only'**
  String get accessWhitelistOnly;

  /// No description provided for @accessHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get accessHidden;

  /// No description provided for @accessHiddenDetail.
  ///
  /// In en, this message translates to:
  /// **'Invisible to those who may not enter'**
  String get accessHiddenDetail;

  /// No description provided for @accessFromSpace.
  ///
  /// In en, this message translates to:
  /// **'Set by the space'**
  String get accessFromSpace;

  /// No description provided for @summonsTitle.
  ///
  /// In en, this message translates to:
  /// **'Summon to {channel}'**
  String summonsTitle(String channel);

  /// No description provided for @summonsSummon.
  ///
  /// In en, this message translates to:
  /// **'Summon'**
  String get summonsSummon;

  /// No description provided for @summonsNickname.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get summonsNickname;

  /// No description provided for @summonsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Nobody matching who could come here.'**
  String get summonsNoMatch;

  /// No description provided for @summonsHint.
  ///
  /// In en, this message translates to:
  /// **'They get a notification that you are waiting. Once per 5 minutes per person.'**
  String get summonsHint;

  /// No description provided for @summonsSearchFailed.
  ///
  /// In en, this message translates to:
  /// **'Cannot search.'**
  String get summonsSearchFailed;

  /// Menu header over someone's device key fingerprint.
  ///
  /// In en, this message translates to:
  /// **'Device Key'**
  String get manageDeviceKey;

  /// Title of the dialog that confirms deleting a channel or a space.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String manageDeleteTitle(String name);

  /// The button that confirms deleting a channel or a space.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get manageDelete;

  /// No description provided for @manageSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get manageSave;

  /// The name of a channel or a space.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get manageName;

  /// A channel in no space, at the top level of the list.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get manageNone;

  /// A channel or a space owned by nobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody'**
  String get manageNobody;

  /// The owner picker: the current owner is not among the accounts listed.
  ///
  /// In en, this message translates to:
  /// **'Someone else'**
  String get manageSomeoneElse;

  /// The app cannot edit the whitelist of a channel yet.
  ///
  /// In en, this message translates to:
  /// **'Edit the whitelist in the web client for now.'**
  String get manageWhitelistInWeb;

  /// No description provided for @channelSettingsLimitHint.
  ///
  /// In en, this message translates to:
  /// **'When the channel is full, only people who manage it can still join. From 1 to 99 people, or no limit.'**
  String get channelSettingsLimitHint;

  /// No description provided for @spaceSettingsAccessHint.
  ///
  /// In en, this message translates to:
  /// **'These limits apply to every channel in the space; a channel can only add its own. Edit the whitelist in the web client for now.'**
  String get spaceSettingsAccessHint;

  /// Under Whitelist Only; the list itself is edited in the web client.
  ///
  /// In en, this message translates to:
  /// **'Only the people and roles on its list'**
  String get accessWhitelistOnlyListDetail;

  /// Hint in the empty nickname field of the summon dialog.
  ///
  /// In en, this message translates to:
  /// **'Who?'**
  String get summonsWho;

  /// The file type filter in the system dialog that picks a profile picture.
  ///
  /// In en, this message translates to:
  /// **'Pictures'**
  String get settingsPictures;

  /// No description provided for @profileAddPicture.
  ///
  /// In en, this message translates to:
  /// **'Add Picture…'**
  String get profileAddPicture;

  /// No description provided for @profileChangePicture.
  ///
  /// In en, this message translates to:
  /// **'Change Picture…'**
  String get profileChangePicture;

  /// Removes your profile picture.
  ///
  /// In en, this message translates to:
  /// **'Remove Picture'**
  String get profileRemovePicture;

  /// No description provided for @profileUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Cannot upload the picture.'**
  String get profileUploadFailed;

  /// No description provided for @profileRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Cannot remove the picture.'**
  String get profileRemoveFailed;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Cannot save.'**
  String get saveFailed;

  /// No description provided for @settingsAudioVideo.
  ///
  /// In en, this message translates to:
  /// **'Audio and Video'**
  String get settingsAudioVideo;

  /// No description provided for @settingsMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get settingsMicrophone;

  /// No description provided for @settingsCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get settingsCamera;

  /// Which speakers or headphones the sound goes to.
  ///
  /// In en, this message translates to:
  /// **'Output'**
  String get settingsOutput;

  /// On Android in place of the output list: a switch between the loudspeaker and the earpiece.
  ///
  /// In en, this message translates to:
  /// **'Speakerphone'**
  String get settingsSpeakerphone;

  /// Under settingsSpeakerphone.
  ///
  /// In en, this message translates to:
  /// **'When off, calls play in the earpiece. A connected headset always comes first.'**
  String get settingsSpeakerphoneDetail;

  /// Settings: whether the microphone is always open or opens with a key.
  ///
  /// In en, this message translates to:
  /// **'Microphone Mode'**
  String get microphoneMode;

  /// Microphone Mode: always open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get microphoneOpen;

  /// Microphone Mode: open while a key or the button is held.
  ///
  /// In en, this message translates to:
  /// **'Push to Talk'**
  String get microphonePush;

  /// No description provided for @microphonePushHint.
  ///
  /// In en, this message translates to:
  /// **'Hold the talk key while you speak. You choose it under Shortcuts.'**
  String get microphonePushHint;

  /// No description provided for @microphonePushHintTouch.
  ///
  /// In en, this message translates to:
  /// **'Hold the microphone button while you speak. A tap mutes you.'**
  String get microphonePushHintTouch;

  /// No description provided for @settingsVoiceProcessing.
  ///
  /// In en, this message translates to:
  /// **'Voice Processing'**
  String get settingsVoiceProcessing;

  /// Voice Processing is off
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsVoiceProcessingOff;

  /// Voice Processing takes away noise and echo
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get settingsVoiceProcessingStandard;

  /// Voice Processing also holds back the voices of people nearby; the name macOS gives the same thing
  ///
  /// In en, this message translates to:
  /// **'Voice Isolation'**
  String get settingsVoiceProcessingIsolation;

  /// No description provided for @settingsVoiceProcessingOffHint.
  ///
  /// In en, this message translates to:
  /// **'The best sound, but wear headphones: without echo cancellation others hear themselves through your speakers.'**
  String get settingsVoiceProcessingOffHint;

  /// No description provided for @settingsVoiceProcessingStandardHint.
  ///
  /// In en, this message translates to:
  /// **'Removes background noise and echo.'**
  String get settingsVoiceProcessingStandardHint;

  /// No description provided for @settingsVoiceProcessingIsolationHint.
  ///
  /// In en, this message translates to:
  /// **'Removes noise and echo, and holds back other people nearby while you are silent. While you speak, they may still be heard.'**
  String get settingsVoiceProcessingIsolationHint;

  /// No description provided for @settingsCues.
  ///
  /// In en, this message translates to:
  /// **'Owl Sounds'**
  String get settingsCues;

  /// Under Owl Sounds: keyboard shortcuts also make a short tick when they turn something on or off.
  ///
  /// In en, this message translates to:
  /// **'An owl hoots when someone comes or goes, and when something happens in a game. Shortcuts tick'**
  String get settingsCuesDetail;

  /// No description provided for @settingsHowly.
  ///
  /// In en, this message translates to:
  /// **'Howly’s Voice'**
  String get settingsHowly;

  /// No description provided for @settingsHowlyDetail.
  ///
  /// In en, this message translates to:
  /// **'The owl who hosts the games. Without her voice you only read what she says'**
  String get settingsHowlyDetail;

  /// No description provided for @settingsHowlyVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get settingsHowlyVolume;

  /// No description provided for @settingsHowlyLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsHowlyLanguage;

  /// Howly speaks Russian in the Russian interface, and English in the others.
  ///
  /// In en, this message translates to:
  /// **'As the interface'**
  String get settingsHowlyFollows;

  /// Under the licences in Settings.
  ///
  /// In en, this message translates to:
  /// **'Howly’s voice is synthetic, made with Qwen3-TTS (Apache-2.0). It is nobody’s real voice.'**
  String get aboutHowly;

  /// No description provided for @gamesHowlyName.
  ///
  /// In en, this message translates to:
  /// **'Howly'**
  String get gamesHowlyName;

  /// What a screen reader calls the owl at the table; a tap opens her menu.
  ///
  /// In en, this message translates to:
  /// **'Howly, your host'**
  String get gamesHowlyOpen;

  /// No description provided for @gamesHowlyRepeat.
  ///
  /// In en, this message translates to:
  /// **'Say It Again'**
  String get gamesHowlyRepeat;

  /// In her menu: whether she speaks aloud.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get gamesHowlyVoice;

  /// No description provided for @settingsPingAndLoss.
  ///
  /// In en, this message translates to:
  /// **'Show Ping and Loss'**
  String get settingsPingAndLoss;

  /// No description provided for @settingsPingAndLossDetail.
  ///
  /// In en, this message translates to:
  /// **'Next to the connection icon in a call'**
  String get settingsPingAndLossDetail;

  /// No description provided for @deviceTestMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Test Microphone'**
  String get deviceTestMicrophone;

  /// No description provided for @deviceTestMicrophoneDetail.
  ///
  /// In en, this message translates to:
  /// **'Say something, and the bar moves'**
  String get deviceTestMicrophoneDetail;

  /// No description provided for @deviceTestLevel.
  ///
  /// In en, this message translates to:
  /// **'Microphone level'**
  String get deviceTestLevel;

  /// No description provided for @deviceTestRecord.
  ///
  /// In en, this message translates to:
  /// **'Record 5 Seconds and Listen'**
  String get deviceTestRecord;

  /// No description provided for @deviceTestRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording, say something…'**
  String get deviceTestRecording;

  /// No description provided for @deviceTestPlaying.
  ///
  /// In en, this message translates to:
  /// **'Playing it back…'**
  String get deviceTestPlaying;

  /// No description provided for @deviceTestSound.
  ///
  /// In en, this message translates to:
  /// **'Play Test Sound'**
  String get deviceTestSound;

  /// No description provided for @deviceTestCamera.
  ///
  /// In en, this message translates to:
  /// **'Test Camera'**
  String get deviceTestCamera;

  /// No description provided for @deviceTestPreview.
  ///
  /// In en, this message translates to:
  /// **'Your camera'**
  String get deviceTestPreview;

  /// No description provided for @deviceTestHint.
  ///
  /// In en, this message translates to:
  /// **'Nothing you say or show here leaves this device, and the test ends when you close Settings.'**
  String get deviceTestHint;

  /// No description provided for @deviceTestInCall.
  ///
  /// In en, this message translates to:
  /// **'Leave the call to test your microphone, speakers and camera.'**
  String get deviceTestInCall;

  /// No description provided for @deviceTestMicrophoneFailed.
  ///
  /// In en, this message translates to:
  /// **'The microphone can’t be used. Check that it is plugged in and that the system lets Wisetalk use it.'**
  String get deviceTestMicrophoneFailed;

  /// No description provided for @deviceTestListenFailed.
  ///
  /// In en, this message translates to:
  /// **'The recording didn’t work. Try again or choose another output.'**
  String get deviceTestListenFailed;

  /// No description provided for @deviceTestSoundFailed.
  ///
  /// In en, this message translates to:
  /// **'The sound didn’t play. Choose another output.'**
  String get deviceTestSoundFailed;

  /// No description provided for @deviceTestCameraFailed.
  ///
  /// In en, this message translates to:
  /// **'The camera can’t be used. Check that it is plugged in, that no other app has it, and that the system lets Wisetalk use it.'**
  String get deviceTestCameraFailed;

  /// No description provided for @settingsSignInMethods.
  ///
  /// In en, this message translates to:
  /// **'Sign-in Methods'**
  String get settingsSignInMethods;

  /// No description provided for @settingsSignInMethodsHint.
  ///
  /// In en, this message translates to:
  /// **'Add or remove them in the web client.'**
  String get settingsSignInMethodsHint;

  /// Settings group: whether others may ask you by a notification to join their voice channel.
  ///
  /// In en, this message translates to:
  /// **'Summons'**
  String get summonsHeader;

  /// No description provided for @summonsAllow.
  ///
  /// In en, this message translates to:
  /// **'Others May Summon Me'**
  String get summonsAllow;

  /// No description provided for @settingsNotificationsHere.
  ///
  /// In en, this message translates to:
  /// **'Notifications on This Device'**
  String get settingsNotificationsHere;

  /// No description provided for @settingsNotificationsHint.
  ///
  /// In en, this message translates to:
  /// **'Shown while Wisetalk is in the background.'**
  String get settingsNotificationsHint;

  /// No description provided for @settingsNotifyMessages.
  ///
  /// In en, this message translates to:
  /// **'New Messages'**
  String get settingsNotifyMessages;

  /// No description provided for @settingsNotifyMessagesDetail.
  ///
  /// In en, this message translates to:
  /// **'In your call’s chat and chats you opened'**
  String get settingsNotifyMessagesDetail;

  /// Notification switch: a notification when someone summons you into their voice channel.
  ///
  /// In en, this message translates to:
  /// **'Summons'**
  String get settingsNotifySummons;

  /// No description provided for @settingsNotifySummonsDetail.
  ///
  /// In en, this message translates to:
  /// **'When someone calls you into a channel'**
  String get settingsNotifySummonsDetail;

  /// Settings switch, Android only: keep a connection to the server while Wisetalk is closed, so summons arrive.
  ///
  /// In en, this message translates to:
  /// **'Stay Connected'**
  String get settingsStayConnected;

  /// No description provided for @settingsStayConnectedDetail.
  ///
  /// In en, this message translates to:
  /// **'Summons arrive while Wisetalk is closed'**
  String get settingsStayConnectedDetail;

  /// Caption under Stay Connected. "Sleeping apps" is Samsung's battery setting, "Autostart" Xiaomi's; use the names those phones show in the language.
  ///
  /// In en, this message translates to:
  /// **'Wisetalk keeps one quiet connection and a notification of its own. Some phones put it to sleep anyway: on Samsung, keep it out of Sleeping apps; on Xiaomi, turn on Autostart.'**
  String get settingsStayConnectedHint;

  /// Button opening the steps that keep apps running in the background on this phone's make (dontkillmyapp.com).
  ///
  /// In en, this message translates to:
  /// **'Steps for This Phone'**
  String get settingsStayConnectedSteps;

  /// Switch, on the desktop.
  ///
  /// In en, this message translates to:
  /// **'Keep Running When Closed'**
  String get settingsKeepRunning;

  /// No description provided for @settingsKeepRunningHint.
  ///
  /// In en, this message translates to:
  /// **'Closing the window then only hides it: calls and notifications go on. Open Wisetalk again from the tray or from your list of apps.'**
  String get settingsKeepRunningHint;

  /// In the tray menu: shows the window again.
  ///
  /// In en, this message translates to:
  /// **'Open Wisetalk'**
  String get trayOpen;

  /// In the tray menu and in Settings, on the desktop.
  ///
  /// In en, this message translates to:
  /// **'Quit Wisetalk'**
  String get trayQuit;

  /// Title of the ongoing Android notification while Stay Connected keeps the connection.
  ///
  /// In en, this message translates to:
  /// **'Wisetalk is connected'**
  String get stayConnectedTitle;

  /// Text of the ongoing Stay Connected notification.
  ///
  /// In en, this message translates to:
  /// **'Waiting for summons from {server}'**
  String stayConnectedBody(String server);

  /// Name of the Android notification channel of the ongoing Stay Connected notification, shown in the system's settings.
  ///
  /// In en, this message translates to:
  /// **'Staying connected'**
  String get stayConnectedChannel;

  /// Dialog asked once on Android before the system's question about battery optimization.
  ///
  /// In en, this message translates to:
  /// **'Let Wisetalk Stay Connected?'**
  String get batteryTitle;

  /// No description provided for @batteryBody.
  ///
  /// In en, this message translates to:
  /// **'Android puts apps to sleep to save battery, and a summons would wait until you open Wisetalk. Let it stay out of battery optimization: it keeps one quiet connection, a few kilobytes an hour.'**
  String get batteryBody;

  /// No description provided for @batteryLater.
  ///
  /// In en, this message translates to:
  /// **'Not Now'**
  String get batteryLater;

  /// No description provided for @batteryContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get batteryContinue;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// No description provided for @settingsCrashReports.
  ///
  /// In en, this message translates to:
  /// **'Send Crash Reports'**
  String get settingsCrashReports;

  /// No description provided for @settingsCrashReportsHint.
  ///
  /// In en, this message translates to:
  /// **'When something in Wisetalk breaks, tell its developers what broke and where in the code. Never your messages, names, keys or servers.'**
  String get settingsCrashReportsHint;

  /// Heading of the last group in Settings, about the app itself: its licences.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// Keyboard shortcuts, desktop only.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts'**
  String get settingsShortcuts;

  /// While recording a new keyboard shortcut. Backspace and Esc are key names.
  ///
  /// In en, this message translates to:
  /// **'Press the new keys. Backspace removes the shortcut, Esc keeps it.'**
  String get settingsShortcutsRecording;

  /// No description provided for @settingsShortcutsGlobal.
  ///
  /// In en, this message translates to:
  /// **'In a call they work whatever app is in front, otherwise in Wisetalk’s window. Click one to change it.'**
  String get settingsShortcutsGlobal;

  /// No description provided for @settingsShortcutsWayland.
  ///
  /// In en, this message translates to:
  /// **'On Wayland they work only while Wisetalk’s window is in front. Click one to change it.'**
  String get settingsShortcutsWayland;

  /// In place of a shortcut while waiting for the new keys.
  ///
  /// In en, this message translates to:
  /// **'Press keys…'**
  String get settingsShortcutPressKeys;

  /// A shortcut bound to no keys.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get settingsShortcutNone;

  /// The keys just pressed are bound to another action.
  ///
  /// In en, this message translates to:
  /// **'{keys} is already {action}.'**
  String settingsShortcutTaken(String keys, String action);

  /// Header, Linux on Wayland: shortcuts the desktop delivers whatever app is in front.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts in Any App'**
  String get settingsSystemShortcuts;

  /// No description provided for @settingsSystemShortcutsHint.
  ///
  /// In en, this message translates to:
  /// **'In a call they work whatever app is in front. Your system assigns the keys and keeps them in its own settings.'**
  String get settingsSystemShortcutsHint;

  /// Follows settingsSystemShortcutsHint on GNOME while Push to Talk is chosen.
  ///
  /// In en, this message translates to:
  /// **'On GNOME, any other key you press while holding the talk key closes the microphone.'**
  String get settingsSystemShortcutsTalk;

  /// Opens the desktop's own dialog that binds keys to the call's actions.
  ///
  /// In en, this message translates to:
  /// **'Set Up…'**
  String get settingsSystemShortcutsSetUp;

  /// No description provided for @settingsSystemShortcutsChange.
  ///
  /// In en, this message translates to:
  /// **'Change in System Settings…'**
  String get settingsSystemShortcutsChange;

  /// No description provided for @shortcutTalk.
  ///
  /// In en, this message translates to:
  /// **'Talk Key'**
  String get shortcutTalk;

  /// A keyboard shortcut action.
  ///
  /// In en, this message translates to:
  /// **'Microphone On or Off'**
  String get shortcutToggleMute;

  /// A keyboard shortcut action: step away from the call, or come back.
  ///
  /// In en, this message translates to:
  /// **'Away or Back'**
  String get shortcutToggleAway;

  /// A keyboard shortcut action.
  ///
  /// In en, this message translates to:
  /// **'Microphone Off'**
  String get shortcutMute;

  /// A keyboard shortcut action.
  ///
  /// In en, this message translates to:
  /// **'Microphone On'**
  String get shortcutUnmute;

  /// No description provided for @shortcutUnusableKey.
  ///
  /// In en, this message translates to:
  /// **'That key can’t be used for a shortcut.'**
  String get shortcutUnusableKey;

  /// A key that types text was pressed alone. The placeholders are modifier keys: Ctrl and Alt, or ⌘ and ⌃ on a Mac.
  ///
  /// In en, this message translates to:
  /// **'Add {first} or {second}, or use F1 to F24.'**
  String shortcutTyping(String first, String second);

  /// No description provided for @shortcutReserved.
  ///
  /// In en, this message translates to:
  /// **'{keys} belongs to the system or to every app.'**
  String shortcutReserved(String keys);

  /// No description provided for @sheetDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard Changes?'**
  String get sheetDiscardTitle;

  /// No description provided for @sheetDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'What you changed here is not saved yet.'**
  String get sheetDiscardMessage;

  /// No description provided for @sheetDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get sheetDiscard;

  /// No description provided for @sheetKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep Editing'**
  String get sheetKeepEditing;

  /// No description provided for @serversRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {server}?'**
  String serversRemoveTitle(String server);

  /// No description provided for @serversRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'This device signs out of it and forgets it. You can add it again with its address.'**
  String get serversRemoveMessage;

  /// No description provided for @serversRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get serversRemove;

  /// No description provided for @serversAddressHelp.
  ///
  /// In en, this message translates to:
  /// **'Ask whoever runs your community for its address.'**
  String get serversAddressHelp;

  /// No description provided for @serversConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get serversConnecting;

  /// No description provided for @serversConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get serversConnect;

  /// No description provided for @serversWhich.
  ///
  /// In en, this message translates to:
  /// **'Which server is your community on?'**
  String get serversWhich;

  /// No description provided for @serversYours.
  ///
  /// In en, this message translates to:
  /// **'Your Servers'**
  String get serversYours;

  /// No description provided for @serversAddMenu.
  ///
  /// In en, this message translates to:
  /// **'Add a Server…'**
  String get serversAddMenu;

  /// No description provided for @serversAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a Server'**
  String get serversAddTitle;

  /// No description provided for @serversBadAddress.
  ///
  /// In en, this message translates to:
  /// **'Type the address of a server, like talk.example.com.'**
  String get serversBadAddress;

  /// No description provided for @serversTooNew.
  ///
  /// In en, this message translates to:
  /// **'This server is newer than this app. Update Wisetalk to join it.'**
  String get serversTooNew;

  /// No description provided for @serversTooOld.
  ///
  /// In en, this message translates to:
  /// **'This server runs an older Wisetalk. Ask its admins to update it.'**
  String get serversTooOld;

  /// No description provided for @serversTooOldVersion.
  ///
  /// In en, this message translates to:
  /// **'This server runs an older Wisetalk ({version}). Ask its admins to update it.'**
  String serversTooOldVersion(String version);

  /// The server address field.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get serversAddress;

  /// Tooltip of the ⋯ button next to a saved server.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get serversMore;

  /// No description provided for @serversRemoveServer.
  ///
  /// In en, this message translates to:
  /// **'Remove Server'**
  String get serversRemoveServer;

  /// Stands in for a channel name we cannot see, inside sentences.
  ///
  /// In en, this message translates to:
  /// **'a channel'**
  String get channelSomeChannel;

  /// System notification title for a new chat message: who wrote, in which channel.
  ///
  /// In en, this message translates to:
  /// **'{name} in {channel}'**
  String workspaceMessageTitle(String name, String channel);

  /// System notification body for a chat message this device cannot read; the title names the author.
  ///
  /// In en, this message translates to:
  /// **'Wrote an encrypted message.'**
  String get workspaceMessageEncrypted;

  /// System notification body for a chat message with only a picture; the title names the author.
  ///
  /// In en, this message translates to:
  /// **'Sent a picture.'**
  String get workspaceMessagePicture;

  /// After summoning someone whose device got a push notification.
  ///
  /// In en, this message translates to:
  /// **'{name} got a notification.'**
  String summonPushed(String name);

  /// As summonPushed, when the name is unknown.
  ///
  /// In en, this message translates to:
  /// **'They got a notification.'**
  String get summonPushedSomeone;

  /// After summoning someone who gets no push notifications: only a running Wisetalk (app or tab) shows the summons.
  ///
  /// In en, this message translates to:
  /// **'Summoned {name}. They have notifications off, so only an open Wisetalk shows it.'**
  String summonNotPushed(String name);

  /// As summonNotPushed, when the name is unknown.
  ///
  /// In en, this message translates to:
  /// **'Summoned. They have notifications off, so only an open Wisetalk shows it.'**
  String get summonNotPushedSomeone;

  /// No description provided for @summonReceived.
  ///
  /// In en, this message translates to:
  /// **'{from} summons you to {channel}.'**
  String summonReceived(String from, String channel);

  /// No description provided for @workspaceRoleChangedOwner.
  ///
  /// In en, this message translates to:
  /// **'Your server role is now owner.'**
  String get workspaceRoleChangedOwner;

  /// No description provided for @workspaceRoleChangedAdmin.
  ///
  /// In en, this message translates to:
  /// **'Your server role is now admin.'**
  String get workspaceRoleChangedAdmin;

  /// No description provided for @workspaceRoleChangedModerator.
  ///
  /// In en, this message translates to:
  /// **'Your server role is now moderator.'**
  String get workspaceRoleChangedModerator;

  /// No description provided for @workspaceRoleChangedMember.
  ///
  /// In en, this message translates to:
  /// **'Your server role is now member.'**
  String get workspaceRoleChangedMember;

  /// No description provided for @workspaceRoleChangedGuest.
  ///
  /// In en, this message translates to:
  /// **'Your server role is now guest.'**
  String get workspaceRoleChangedGuest;

  /// No description provided for @takeOverTitle.
  ///
  /// In en, this message translates to:
  /// **'Join from This Device?'**
  String get takeOverTitle;

  /// No description provided for @takeOverSameChannel.
  ///
  /// In en, this message translates to:
  /// **'You’re already in {channel} on another device or tab. Joining {channel} here takes you out of the call there.'**
  String takeOverSameChannel(String channel);

  /// {there}: the channel my account is in elsewhere; {here}: the one I am joining.
  ///
  /// In en, this message translates to:
  /// **'You’re in {there} on another device or tab. Joining {here} here takes you out of the call there.'**
  String takeOverOtherChannel(String there, String here);

  /// As takeOverOtherChannel, when a channel name is unknown.
  ///
  /// In en, this message translates to:
  /// **'You’re in a call on another device or tab. Joining here takes you out of the call there.'**
  String get takeOverElsewhere;

  /// No description provided for @takeOverJoinHere.
  ///
  /// In en, this message translates to:
  /// **'Join Here'**
  String get takeOverJoinHere;

  /// Screen reader: phones in a call, the row that unfolds the channel list.
  ///
  /// In en, this message translates to:
  /// **'Show channels'**
  String get workspaceShowChannels;

  /// Screen reader: phones in a call, the row that folds the channel list.
  ///
  /// In en, this message translates to:
  /// **'Hide channels'**
  String get workspaceHideChannels;

  /// How many people are in a voice channel, or in all channels of a folded space.
  ///
  /// In en, this message translates to:
  /// **'{count} in voice'**
  String workspaceInVoice(int count);

  /// No description provided for @workspaceCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'New Channel or Space'**
  String get workspaceCreateTitle;

  /// No description provided for @workspaceStatusConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get workspaceStatusConnecting;

  /// Under the server name while the connection is down and being retried.
  ///
  /// In en, this message translates to:
  /// **'Offline…'**
  String get workspaceStatusOffline;

  /// No description provided for @workspaceEmptyAdmin.
  ///
  /// In en, this message translates to:
  /// **'No channels yet. Create one with the + button.'**
  String get workspaceEmptyAdmin;

  /// No description provided for @workspaceEmpty.
  ///
  /// In en, this message translates to:
  /// **'No channels yet. An admin can add some.'**
  String get workspaceEmpty;

  /// Tooltip of the ⋯ menu next to my name.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get workspaceMore;

  /// No description provided for @workspaceCheckForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for Updates'**
  String get workspaceCheckForUpdates;

  /// No description provided for @workspaceChangeServer.
  ///
  /// In en, this message translates to:
  /// **'Change Server'**
  String get workspaceChangeServer;

  /// No description provided for @workspaceSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get workspaceSignOut;

  /// No description provided for @personMutedForYou.
  ///
  /// In en, this message translates to:
  /// **'Muted for you'**
  String get personMutedForYou;

  /// Status and button: microphone and sound off, stepped away.
  ///
  /// In en, this message translates to:
  /// **'Away'**
  String get awayTitle;

  /// Screen reader label of the Away button.
  ///
  /// In en, this message translates to:
  /// **'Away: microphone and sound off'**
  String get awayDescription;

  /// Button in a call and menu item: asks to speak.
  ///
  /// In en, this message translates to:
  /// **'Raise Hand'**
  String get handRaise;

  /// Lowers one’s own hand; also a moderator’s menu item for somebody else’s.
  ///
  /// In en, this message translates to:
  /// **'Lower Hand'**
  String get handLower;

  /// Label of the hand next to someone’s name.
  ///
  /// In en, this message translates to:
  /// **'Hand raised'**
  String get handRaised;

  /// No description provided for @callMutedByModerator.
  ///
  /// In en, this message translates to:
  /// **'Muted by a moderator'**
  String get callMutedByModerator;

  /// Tooltip of the handle that moves a channel or space; {name} is its name.
  ///
  /// In en, this message translates to:
  /// **'Drag {name}'**
  String workspaceDrag(String name);

  /// No description provided for @workspaceDropEndHint.
  ///
  /// In en, this message translates to:
  /// **'Drop here for the end of the list'**
  String get workspaceDropEndHint;

  /// No description provided for @workspaceUpdateDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Wisetalk {version} is downloaded'**
  String workspaceUpdateDownloaded(String version);

  /// No description provided for @workspaceUpdateOut.
  ///
  /// In en, this message translates to:
  /// **'Wisetalk {version} is out'**
  String workspaceUpdateOut(String version);

  /// No description provided for @workspaceRestartToUpdate.
  ///
  /// In en, this message translates to:
  /// **'Restart to Update'**
  String get workspaceRestartToUpdate;

  /// Opens the download of the new version, where the app cannot update itself.
  ///
  /// In en, this message translates to:
  /// **'Update to {version}'**
  String workspaceUpdateTo(String version);

  /// No description provided for @workspaceWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a Voice Channel'**
  String get workspaceWelcomeTitle;

  /// Under workspaceWelcomeTitle while in no call.
  ///
  /// In en, this message translates to:
  /// **'Click a channel to join.'**
  String get workspaceWelcomeHint;

  /// Above the stage while joining a voice channel.
  ///
  /// In en, this message translates to:
  /// **'Joining…'**
  String get callJoining;

  /// No description provided for @callWaitingForKey.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the call key…'**
  String get callWaitingForKey;

  /// No description provided for @callEncrypted.
  ///
  /// In en, this message translates to:
  /// **'End-to-end encrypted'**
  String get callEncrypted;

  /// Name on a shared screen tile.
  ///
  /// In en, this message translates to:
  /// **'{name} · screen'**
  String videoScreen(String name);

  /// On the tile of my own shared screen, in place of the picture, which shows when the tile is clicked.
  ///
  /// In en, this message translates to:
  /// **'You’re sharing your screen'**
  String get videoSharing;

  /// Under the videos of a call too large to show everybody at once.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {pages}'**
  String videoPage(int page, int pages);

  /// No description provided for @videoPagePrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous Page'**
  String get videoPagePrevious;

  /// No description provided for @videoPageNext.
  ///
  /// In en, this message translates to:
  /// **'Next Page'**
  String get videoPageNext;

  /// Tooltip on a video's button that shows it over the whole screen.
  ///
  /// In en, this message translates to:
  /// **'Full Screen'**
  String get videoFullScreen;

  /// Tooltip on the button that leaves a full-screen video.
  ///
  /// In en, this message translates to:
  /// **'Exit Full Screen'**
  String get videoExitFullScreen;

  /// The button on someone's screen share, on the desktop.
  ///
  /// In en, this message translates to:
  /// **'Show Over Other Apps'**
  String get videoFloat;

  /// The button in the small window: the whole window again.
  ///
  /// In en, this message translates to:
  /// **'Back to Wisetalk'**
  String get videoDock;

  /// Linux on Wayland, in the small window: an app can't put itself on top, the window's menu can.
  ///
  /// In en, this message translates to:
  /// **'To keep it above other windows, right-click the title bar and turn on Always on Top.'**
  String get videoFloatByHand;

  /// Connection quality, alone in the details and inside connectionStatus.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get connectionExcellent;

  /// Connection quality, alone in the details and inside connectionStatus.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get connectionGood;

  /// Connection quality, alone in the details and inside connectionStatus.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get connectionPoor;

  /// Connection quality, alone in the details and inside connectionStatus.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get connectionLost;

  /// Connection quality, alone in the details and inside connectionStatus.
  ///
  /// In en, this message translates to:
  /// **'Checking'**
  String get connectionChecking;

  /// {quality} is one of connectionExcellent, connectionGood, connectionPoor, connectionLost, connectionChecking.
  ///
  /// In en, this message translates to:
  /// **'Connection: {quality}'**
  String connectionStatus(String quality);

  /// Connection details: the row with the quality word.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get connectionLabel;

  /// Next to the signal bars: {ping} like "42 ms", {loss} like "0.5%".
  ///
  /// In en, this message translates to:
  /// **'{ping} · {loss} loss'**
  String connectionShort(String ping, String loss);

  /// Screen reader version of connectionShort.
  ///
  /// In en, this message translates to:
  /// **'Ping {ping}, loss {loss}'**
  String connectionPingLoss(String ping, String loss);

  /// No description provided for @connectionPing.
  ///
  /// In en, this message translates to:
  /// **'Ping'**
  String get connectionPing;

  /// No description provided for @connectionOutgoingLoss.
  ///
  /// In en, this message translates to:
  /// **'Outgoing Loss'**
  String get connectionOutgoingLoss;

  /// No description provided for @connectionIncomingLoss.
  ///
  /// In en, this message translates to:
  /// **'Incoming Loss'**
  String get connectionIncomingLoss;

  /// No description provided for @connectionJitter.
  ///
  /// In en, this message translates to:
  /// **'Jitter'**
  String get connectionJitter;

  /// No description provided for @connectionMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get connectionMicrophone;

  /// Connection details, Microphone row: no audio goes out.
  ///
  /// In en, this message translates to:
  /// **'Not sending'**
  String get connectionNotSending;

  /// Microphone bitrate in the connection details.
  ///
  /// In en, this message translates to:
  /// **'{value} kbps'**
  String connectionKilobits(int value);

  /// No description provided for @screenShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share Your Screen'**
  String get screenShareTitle;

  /// Button that starts sharing the screen.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get screenShareAction;

  /// Header over the choice between text and motion.
  ///
  /// In en, this message translates to:
  /// **'Best For'**
  String get screenShareBestFor;

  /// No description provided for @screenShareAndroidHint.
  ///
  /// In en, this message translates to:
  /// **'Android asks next whether to share the entire screen or one app.'**
  String get screenShareAndroidHint;

  /// Linux on Wayland, where the system picks the screen.
  ///
  /// In en, this message translates to:
  /// **'Your system asks which screen or window to share.'**
  String get screenShareWaylandHint;

  /// No description provided for @screenShareText.
  ///
  /// In en, this message translates to:
  /// **'Text and Slides'**
  String get screenShareText;

  /// No description provided for @screenShareTextDetail.
  ///
  /// In en, this message translates to:
  /// **'Sharp and light: a few frames a second.'**
  String get screenShareTextDetail;

  /// No description provided for @screenShareMotion.
  ///
  /// In en, this message translates to:
  /// **'Video and Games'**
  String get screenShareMotion;

  /// No description provided for @screenShareMotionDetail.
  ///
  /// In en, this message translates to:
  /// **'Smooth: 30 frames a second, heavier on both ends.'**
  String get screenShareMotionDetail;

  /// No description provided for @screenShareSource.
  ///
  /// In en, this message translates to:
  /// **'Screen or Window'**
  String get screenShareSource;

  /// Switch: send the shared window or screen's sound too (Windows, Android).
  ///
  /// In en, this message translates to:
  /// **'Share Sound'**
  String get screenShareSound;

  /// Under Share Sound with a window picked: whose sound goes.
  ///
  /// In en, this message translates to:
  /// **'Only this window\'s app.'**
  String get screenShareSoundWindow;

  /// Under Share Sound with a screen picked.
  ///
  /// In en, this message translates to:
  /// **'Everything you hear, without the call.'**
  String get screenShareSoundScreen;

  /// Under Share Sound before anything is picked.
  ///
  /// In en, this message translates to:
  /// **'A window\'s app, or for a screen everything you hear, without the call.'**
  String get screenShareSoundAny;

  /// Under Share Sound on Android, which records all the phone plays.
  ///
  /// In en, this message translates to:
  /// **'Everything the phone plays, without the call. Some apps don\'t allow it.'**
  String get screenShareSoundPhone;

  /// No description provided for @screenShareListFailed.
  ///
  /// In en, this message translates to:
  /// **'Can\'t list screens and windows.'**
  String get screenShareListFailed;

  /// Linux on Wayland: waiting while the system asks which screen to share.
  ///
  /// In en, this message translates to:
  /// **'Choose a Screen'**
  String get screenShareChooseTitle;

  /// No description provided for @screenShareChooseHint.
  ///
  /// In en, this message translates to:
  /// **'Pick the screen to share in your system\'s window. Wisetalk will keep using it until it restarts. To be asked every time and to share single windows, install the PipeWire plugin for GStreamer.'**
  String get screenShareChooseHint;

  /// In the menu of the channel I am in: play the sound of a program into the call.
  ///
  /// In en, this message translates to:
  /// **'Stream Sound…'**
  String get soundStream;

  /// No description provided for @soundStop.
  ///
  /// In en, this message translates to:
  /// **'Stop Streaming Sound'**
  String get soundStop;

  /// Button next to my own sound stream; ends it.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get soundEnd;

  /// Why I cannot stream sound now: one stream at a time.
  ///
  /// In en, this message translates to:
  /// **'{name} is streaming sound already.'**
  String soundTaken(String name);

  /// Title of the dialog that asks what to stream.
  ///
  /// In en, this message translates to:
  /// **'Stream Sound'**
  String get soundTitle;

  /// Button of that dialog; starts the stream.
  ///
  /// In en, this message translates to:
  /// **'Stream'**
  String get soundStart;

  /// Header over the programs that play sound now.
  ///
  /// In en, this message translates to:
  /// **'Playing Now'**
  String get soundPrograms;

  /// The same header on macOS, which doesn’t tell who plays: the programs that are open.
  ///
  /// In en, this message translates to:
  /// **'Open Programs'**
  String get soundOpenPrograms;

  /// A choice next to those programs: all the computer plays, without the call.
  ///
  /// In en, this message translates to:
  /// **'Everything but Wisetalk'**
  String get soundEverything;

  /// No description provided for @soundNothing.
  ///
  /// In en, this message translates to:
  /// **'No program is playing. Start one and it will show up here.'**
  String get soundNothing;

  /// No description provided for @soundHint.
  ///
  /// In en, this message translates to:
  /// **'Wear headphones, or your microphone will pick the sound up again. Others hear the program as loud as its own volume is set.'**
  String get soundHint;

  /// On macOS, after soundHint.
  ///
  /// In en, this message translates to:
  /// **'On a Mac the sound goes out in mono. While your microphone is on, it is mixed into your voice, and others can’t turn it down separately. macOS must allow Wisetalk to record the screen.'**
  String get soundHintMac;

  /// Field for what the others see as the title of the stream.
  ///
  /// In en, this message translates to:
  /// **'What’s playing'**
  String get soundName;

  /// In that field while it is empty.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get soundOptional;

  /// No description provided for @soundScreenFirst.
  ///
  /// In en, this message translates to:
  /// **'Your screen already goes out with its sound. Stop sharing it first.'**
  String get soundScreenFirst;

  /// No description provided for @soundFailed.
  ///
  /// In en, this message translates to:
  /// **'Cannot stream the sound.'**
  String get soundFailed;

  /// No description provided for @soundQuit.
  ///
  /// In en, this message translates to:
  /// **'The program has quit, so your sound stream has ended.'**
  String get soundQuit;

  /// No description provided for @soundEnded.
  ///
  /// In en, this message translates to:
  /// **'Your sound stream has ended.'**
  String get soundEnded;

  /// No description provided for @soundStrip.
  ///
  /// In en, this message translates to:
  /// **'Sound stream'**
  String get soundStrip;

  /// Under the title of someone’s stream, over the call.
  ///
  /// In en, this message translates to:
  /// **'{name} is streaming sound'**
  String soundStreams(String name);

  /// No description provided for @soundYours.
  ///
  /// In en, this message translates to:
  /// **'You are streaming sound'**
  String get soundYours;

  /// Label of the note next to someone’s name.
  ///
  /// In en, this message translates to:
  /// **'Streaming sound'**
  String get soundMark;

  /// No description provided for @soundVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume of the stream'**
  String get soundVolume;

  /// No description provided for @soundMute.
  ///
  /// In en, this message translates to:
  /// **'Mute the Stream for Me'**
  String get soundMute;

  /// No description provided for @soundUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute the Stream for Me'**
  String get soundUnmute;

  /// No description provided for @problemOnlyManagersStreamSound.
  ///
  /// In en, this message translates to:
  /// **'Only people who manage the channel stream sound into it.'**
  String get problemOnlyManagersStreamSound;

  /// No description provided for @problemSoundTitleLength.
  ///
  /// In en, this message translates to:
  /// **'A title is at most 60 characters.'**
  String get problemSoundTitleLength;

  /// No description provided for @problemNotSignedIn.
  ///
  /// In en, this message translates to:
  /// **'You’re not signed in.'**
  String get problemNotSignedIn;

  /// No description provided for @problemAccountRequired.
  ///
  /// In en, this message translates to:
  /// **'Sign in with an account first.'**
  String get problemAccountRequired;

  /// No description provided for @problemAccountBanned.
  ///
  /// In en, this message translates to:
  /// **'This account is banned.'**
  String get problemAccountBanned;

  /// No description provided for @problemSignedOutByProvider.
  ///
  /// In en, this message translates to:
  /// **'Your sign-in provider signed you out. Sign in again.'**
  String get problemSignedOutByProvider;

  /// No description provided for @problemServiceAccount.
  ///
  /// In en, this message translates to:
  /// **'This token belongs to a service, not a person. Sign in with your own account.'**
  String get problemServiceAccount;

  /// No description provided for @problemSignInUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The sign-in provider isn’t answering. Try again in a minute.'**
  String get problemSignInUnavailable;

  /// No description provided for @problemLastIdentity.
  ///
  /// In en, this message translates to:
  /// **'This is your only way to sign in. Add another one in the web client before removing it.'**
  String get problemLastIdentity;

  /// No description provided for @problemSignInCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'This sign-in code is no longer valid. Sign in again.'**
  String get problemSignInCodeInvalid;

  /// No description provided for @problemBrowserCheckMissing.
  ///
  /// In en, this message translates to:
  /// **'The browser check is missing. Reload and try again.'**
  String get problemBrowserCheckMissing;

  /// No description provided for @problemBrowserCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'The browser check failed. Reload and try again.'**
  String get problemBrowserCheckFailed;

  /// No description provided for @problemBrowserCheckExpired.
  ///
  /// In en, this message translates to:
  /// **'The browser check expired. Try again.'**
  String get problemBrowserCheckExpired;

  /// No description provided for @problemGuestSignInClosed.
  ///
  /// In en, this message translates to:
  /// **'Guest sign-in is closed right now. Sign in with an account.'**
  String get problemGuestSignInClosed;

  /// No description provided for @problemGuestAddressBlocked.
  ///
  /// In en, this message translates to:
  /// **'Guests from this address are blocked for a while.'**
  String get problemGuestAddressBlocked;

  /// No description provided for @problemTooManyGuests.
  ///
  /// In en, this message translates to:
  /// **'Too many guests right now. Try again later or sign in with an account.'**
  String get problemTooManyGuests;

  /// No description provided for @problemTooManyGuestSignIns.
  ///
  /// In en, this message translates to:
  /// **'Too many guest sign-ins from this address. Try again later.'**
  String get problemTooManyGuestSignIns;

  /// No description provided for @problemNameBelongsToAccount.
  ///
  /// In en, this message translates to:
  /// **'This name belongs to an account.'**
  String get problemNameBelongsToAccount;

  /// No description provided for @problemAccountsCantBeGuests.
  ///
  /// In en, this message translates to:
  /// **'Accounts can’t be guests.'**
  String get problemAccountsCantBeGuests;

  /// No description provided for @problemNoSuchAccount.
  ///
  /// In en, this message translates to:
  /// **'This account doesn’t exist.'**
  String get problemNoSuchAccount;

  /// No description provided for @problemNoSuchChannel.
  ///
  /// In en, this message translates to:
  /// **'This channel doesn’t exist any more.'**
  String get problemNoSuchChannel;

  /// No description provided for @problemNoSuchSpace.
  ///
  /// In en, this message translates to:
  /// **'This space doesn’t exist any more.'**
  String get problemNoSuchSpace;

  /// No description provided for @problemNoSuchEmoji.
  ///
  /// In en, this message translates to:
  /// **'This emoji doesn’t exist.'**
  String get problemNoSuchEmoji;

  /// No description provided for @problemNoSuchGuest.
  ///
  /// In en, this message translates to:
  /// **'This guest isn’t online any more.'**
  String get problemNoSuchGuest;

  /// No description provided for @problemNoSuchPicture.
  ///
  /// In en, this message translates to:
  /// **'This picture is gone.'**
  String get problemNoSuchPicture;

  /// No description provided for @problemNoSuchMessage.
  ///
  /// In en, this message translates to:
  /// **'This message is gone.'**
  String get problemNoSuchMessage;

  /// No description provided for @problemNoAvatar.
  ///
  /// In en, this message translates to:
  /// **'There’s no avatar.'**
  String get problemNoAvatar;

  /// No description provided for @problemNotBanned.
  ///
  /// In en, this message translates to:
  /// **'This account isn’t banned.'**
  String get problemNotBanned;

  /// No description provided for @problemDisplayNameLength.
  ///
  /// In en, this message translates to:
  /// **'A name is 1 to 32 characters.'**
  String get problemDisplayNameLength;

  /// No description provided for @problemChannelNameLength.
  ///
  /// In en, this message translates to:
  /// **'A channel name is 1 to 64 characters.'**
  String get problemChannelNameLength;

  /// No description provided for @problemSpaceNameLength.
  ///
  /// In en, this message translates to:
  /// **'A space name is 1 to 64 characters.'**
  String get problemSpaceNameLength;

  /// No description provided for @problemEmojiNameInvalid.
  ///
  /// In en, this message translates to:
  /// **'An emoji name is 2 to 32 of a–z, 0–9 and _.'**
  String get problemEmojiNameInvalid;

  /// No description provided for @problemIconInvalid.
  ///
  /// In en, this message translates to:
  /// **'An icon is one emoji or a :custom_emoji:.'**
  String get problemIconInvalid;

  /// No description provided for @problemBrandingInvalid.
  ///
  /// In en, this message translates to:
  /// **'Names are up to 40 characters, the tagline up to 120, without control characters.'**
  String get problemBrandingInvalid;

  /// No description provided for @problemChannelLimitInvalid.
  ///
  /// In en, this message translates to:
  /// **'A channel holds 1 to 99 people, or has no limit.'**
  String get problemChannelLimitInvalid;

  /// No description provided for @problemBitrateInvalid.
  ///
  /// In en, this message translates to:
  /// **'The audio bitrate must be 6 to 510 kbit/s.'**
  String get problemBitrateInvalid;

  /// No description provided for @problemPictureType.
  ///
  /// In en, this message translates to:
  /// **'The picture must be PNG, JPEG or WebP.'**
  String get problemPictureType;

  /// No description provided for @problemAvatarTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The picture is larger than 256 KB.'**
  String get problemAvatarTooLarge;

  /// No description provided for @problemEmojiTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The picture is larger than 128 KB.'**
  String get problemEmojiTooLarge;

  /// No description provided for @problemChatPictureTooLarge.
  ///
  /// In en, this message translates to:
  /// **'A picture can be up to 20 MB.'**
  String get problemChatPictureTooLarge;

  /// No description provided for @problemPictureIdTaken.
  ///
  /// In en, this message translates to:
  /// **'This picture is already there.'**
  String get problemPictureIdTaken;

  /// No description provided for @problemChatFullOfPictures.
  ///
  /// In en, this message translates to:
  /// **'This chat holds too many pictures until it clears.'**
  String get problemChatFullOfPictures;

  /// No description provided for @problemTooManyPictures.
  ///
  /// In en, this message translates to:
  /// **'That’s a lot of pictures. Wait a little.'**
  String get problemTooManyPictures;

  /// No description provided for @problemManageNotPerRole.
  ///
  /// In en, this message translates to:
  /// **'Managing can’t be given per role.'**
  String get problemManageNotPerRole;

  /// No description provided for @problemOwnersHaveEveryPermission.
  ///
  /// In en, this message translates to:
  /// **'Owners and admins always have every permission.'**
  String get problemOwnersHaveEveryPermission;

  /// No description provided for @problemOneOverridePerRole.
  ///
  /// In en, this message translates to:
  /// **'Only one rule per role.'**
  String get problemOneOverridePerRole;

  /// No description provided for @problemWhitelistUnknownAccount.
  ///
  /// In en, this message translates to:
  /// **'The whitelist names an account that doesn’t exist.'**
  String get problemWhitelistUnknownAccount;

  /// No description provided for @problemGuestsNeverWhitelisted.
  ///
  /// In en, this message translates to:
  /// **'Guests can never pass a whitelist.'**
  String get problemGuestsNeverWhitelisted;

  /// No description provided for @problemPushSubscriptionInvalid.
  ///
  /// In en, this message translates to:
  /// **'The browser sent a broken notification subscription.'**
  String get problemPushSubscriptionInvalid;

  /// No description provided for @problemPushEndpointNotPublic.
  ///
  /// In en, this message translates to:
  /// **'The notification address must be a public HTTPS address.'**
  String get problemPushEndpointNotPublic;

  /// No description provided for @problemNotAllowedInChannel.
  ///
  /// In en, this message translates to:
  /// **'You may not do this in this channel.'**
  String get problemNotAllowedInChannel;

  /// No description provided for @problemMayNotEnter.
  ///
  /// In en, this message translates to:
  /// **'You may not enter this channel.'**
  String get problemMayNotEnter;

  /// No description provided for @problemTheyMayNotEnter.
  ///
  /// In en, this message translates to:
  /// **'They may not enter this channel.'**
  String get problemTheyMayNotEnter;

  /// No description provided for @problemMayNotModerate.
  ///
  /// In en, this message translates to:
  /// **'You may not moderate this channel.'**
  String get problemMayNotModerate;

  /// No description provided for @problemCantModerateYourself.
  ///
  /// In en, this message translates to:
  /// **'You can’t moderate yourself.'**
  String get problemCantModerateYourself;

  /// No description provided for @problemModerateRank.
  ///
  /// In en, this message translates to:
  /// **'You may not moderate someone of your rank or above.'**
  String get problemModerateRank;

  /// No description provided for @problemBanRank.
  ///
  /// In en, this message translates to:
  /// **'You may not ban someone of your rank or above.'**
  String get problemBanRank;

  /// No description provided for @problemRoleRank.
  ///
  /// In en, this message translates to:
  /// **'You may only give roles below yours to people below you.'**
  String get problemRoleRank;

  /// No description provided for @problemOnlyAdminsManageServer.
  ///
  /// In en, this message translates to:
  /// **'Only server owners and admins manage the server.'**
  String get problemOnlyAdminsManageServer;

  /// No description provided for @problemOnlyAdminsManageBans.
  ///
  /// In en, this message translates to:
  /// **'Only server owners and admins manage bans.'**
  String get problemOnlyAdminsManageBans;

  /// No description provided for @problemOnlyAdminsManageEmoji.
  ///
  /// In en, this message translates to:
  /// **'Only server owners and admins manage custom emoji.'**
  String get problemOnlyAdminsManageEmoji;

  /// No description provided for @problemOnlyAdminsManageSpaces.
  ///
  /// In en, this message translates to:
  /// **'Only server owners and admins manage spaces.'**
  String get problemOnlyAdminsManageSpaces;

  /// No description provided for @problemOnlyAdminsChooseChannelOwners.
  ///
  /// In en, this message translates to:
  /// **'Only server owners and admins choose channel owners.'**
  String get problemOnlyAdminsChooseChannelOwners;

  /// No description provided for @problemOnlyAdminsChooseSpaceOwners.
  ///
  /// In en, this message translates to:
  /// **'Only server owners and admins choose space owners.'**
  String get problemOnlyAdminsChooseSpaceOwners;

  /// No description provided for @problemOnlySpaceManagersManageSpace.
  ///
  /// In en, this message translates to:
  /// **'Only admins and the space’s owner manage it.'**
  String get problemOnlySpaceManagersManageSpace;

  /// No description provided for @problemOnlySpaceManagersCreateChannels.
  ///
  /// In en, this message translates to:
  /// **'Only admins, and space owners in their space, may create channels.'**
  String get problemOnlySpaceManagersCreateChannels;

  /// No description provided for @problemMoveIntoOwnSpace.
  ///
  /// In en, this message translates to:
  /// **'You may only move channels into a space you manage.'**
  String get problemMoveIntoOwnSpace;

  /// No description provided for @problemOnlyModeratorsInvite.
  ///
  /// In en, this message translates to:
  /// **'Only people who may moderate the channel hand out invites.'**
  String get problemOnlyModeratorsInvite;

  /// No description provided for @problemGuestsCantCreateChannels.
  ///
  /// In en, this message translates to:
  /// **'Guests may not create channels.'**
  String get problemGuestsCantCreateChannels;

  /// No description provided for @problemGuestsCantInvite.
  ///
  /// In en, this message translates to:
  /// **'Guests can’t invite.'**
  String get problemGuestsCantInvite;

  /// No description provided for @problemGuestsCantBan.
  ///
  /// In en, this message translates to:
  /// **'Guests can’t ban.'**
  String get problemGuestsCantBan;

  /// No description provided for @problemGuestsCantGetNotifications.
  ///
  /// In en, this message translates to:
  /// **'Guests can’t get notifications.'**
  String get problemGuestsCantGetNotifications;

  /// No description provided for @problemGuestsHaveNoAvatar.
  ///
  /// In en, this message translates to:
  /// **'Guests have no avatar.'**
  String get problemGuestsHaveNoAvatar;

  /// No description provided for @problemNotYourDevice.
  ///
  /// In en, this message translates to:
  /// **'That isn’t your device.'**
  String get problemNotYourDevice;

  /// No description provided for @problemDeviceOfAnotherAccount.
  ///
  /// In en, this message translates to:
  /// **'This device belongs to another account.'**
  String get problemDeviceOfAnotherAccount;

  /// No description provided for @problemOwnMessagesOnly.
  ///
  /// In en, this message translates to:
  /// **'You may only delete your own messages.'**
  String get problemOwnMessagesOnly;

  /// No description provided for @problemChannelFull.
  ///
  /// In en, this message translates to:
  /// **'This channel is full.'**
  String get problemChannelFull;

  /// No description provided for @problemInviteUsed.
  ///
  /// In en, this message translates to:
  /// **'This invite no longer works. Ask for a new one.'**
  String get problemInviteUsed;

  /// No description provided for @problemTooManyInvites.
  ///
  /// In en, this message translates to:
  /// **'Too many open invites. Revoke some, or wait until they expire.'**
  String get problemTooManyInvites;

  /// No description provided for @problemInviteUntilInvalid.
  ///
  /// In en, this message translates to:
  /// **'An invite works until a time within the next 30 days.'**
  String get problemInviteUntilInvalid;

  /// No description provided for @problemNoSuchInvite.
  ///
  /// In en, this message translates to:
  /// **'This invite is already gone.'**
  String get problemNoSuchInvite;

  /// No description provided for @problemInviteRevoked.
  ///
  /// In en, this message translates to:
  /// **'The invite you came in with was revoked.'**
  String get problemInviteRevoked;

  /// No description provided for @problemJoinChannelFirst.
  ///
  /// In en, this message translates to:
  /// **'Join the channel first.'**
  String get problemJoinChannelFirst;

  /// No description provided for @problemNotInVoice.
  ///
  /// In en, this message translates to:
  /// **'You’re not in a voice channel.'**
  String get problemNotInVoice;

  /// No description provided for @problemNotInThatChannel.
  ///
  /// In en, this message translates to:
  /// **'You’re not in that channel.'**
  String get problemNotInThatChannel;

  /// No description provided for @problemPersonNotInYourChannel.
  ///
  /// In en, this message translates to:
  /// **'That person isn’t in your channel.'**
  String get problemPersonNotInYourChannel;

  /// No description provided for @problemPersonNotInCall.
  ///
  /// In en, this message translates to:
  /// **'That person isn’t in this channel’s call.'**
  String get problemPersonNotInCall;

  /// No description provided for @problemMoveUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Their app can’t be moved, it needs an update first.'**
  String get problemMoveUnsupported;

  /// No description provided for @problemDeviceNotInChannel.
  ///
  /// In en, this message translates to:
  /// **'That device isn’t in the channel.'**
  String get problemDeviceNotInChannel;

  /// No description provided for @problemDeviceNotOnline.
  ///
  /// In en, this message translates to:
  /// **'That device isn’t online or may not enter.'**
  String get problemDeviceNotOnline;

  /// No description provided for @problemVoiceNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Voice isn’t set up on this server.'**
  String get problemVoiceNotConfigured;

  /// No description provided for @problemSummonNeedsAccount.
  ///
  /// In en, this message translates to:
  /// **'Sign in with an account to summon.'**
  String get problemSummonNeedsAccount;

  /// No description provided for @problemCantSummonYourself.
  ///
  /// In en, this message translates to:
  /// **'You can’t summon yourself.'**
  String get problemCantSummonYourself;

  /// No description provided for @problemAlreadyHere.
  ///
  /// In en, this message translates to:
  /// **'They’re already here.'**
  String get problemAlreadyHere;

  /// No description provided for @problemSummonsOff.
  ///
  /// In en, this message translates to:
  /// **'They turned summons off.'**
  String get problemSummonsOff;

  /// No description provided for @problemSummonedRecently.
  ///
  /// In en, this message translates to:
  /// **'You summoned them less than 5 minutes ago.'**
  String get problemSummonedRecently;

  /// No description provided for @problemMessageLength.
  ///
  /// In en, this message translates to:
  /// **'A message is 1 to 2000 characters.'**
  String get problemMessageLength;

  /// No description provided for @problemUploadPictureFirst.
  ///
  /// In en, this message translates to:
  /// **'The picture didn’t upload.'**
  String get problemUploadPictureFirst;

  /// No description provided for @problemPictureNotAccepted.
  ///
  /// In en, this message translates to:
  /// **'This chat doesn’t take this picture.'**
  String get problemPictureNotAccepted;

  /// No description provided for @problemChatHasNoKey.
  ///
  /// In en, this message translates to:
  /// **'This chat has no key yet.'**
  String get problemChatHasNoKey;

  /// No description provided for @problemNobodyHasChatKey.
  ///
  /// In en, this message translates to:
  /// **'Nobody online has this chat’s key.'**
  String get problemNobodyHasChatKey;

  /// No description provided for @problemNotCurrentChatKey.
  ///
  /// In en, this message translates to:
  /// **'That isn’t the chat’s current key.'**
  String get problemNotCurrentChatKey;

  /// No description provided for @problemChatKeyChanged.
  ///
  /// In en, this message translates to:
  /// **'The chat’s key changed. Try again.'**
  String get problemChatKeyChanged;

  /// No description provided for @problemEnvelopesForAnotherKey.
  ///
  /// In en, this message translates to:
  /// **'The keys were sealed for another chat key.'**
  String get problemEnvelopesForAnotherKey;

  /// No description provided for @problemSealForYourself.
  ///
  /// In en, this message translates to:
  /// **'Seal the key for yourself too.'**
  String get problemSealForYourself;

  /// No description provided for @problemSealDeviceCount.
  ///
  /// In en, this message translates to:
  /// **'A key is sealed for 1 to 1000 devices.'**
  String get problemSealDeviceCount;

  /// No description provided for @problemNoLongerAllowed.
  ///
  /// In en, this message translates to:
  /// **'You no longer have access to this channel.'**
  String get problemNoLongerAllowed;

  /// No description provided for @problemJoinedElsewhere.
  ///
  /// In en, this message translates to:
  /// **'You joined from another device.'**
  String get problemJoinedElsewhere;

  /// No description provided for @problemKickedBy.
  ///
  /// In en, this message translates to:
  /// **'{by} removed you from the channel.'**
  String problemKickedBy(String by);

  /// No description provided for @problemGuestRemovedBy.
  ///
  /// In en, this message translates to:
  /// **'{by} removed you. Guests from your address are blocked for a day.'**
  String problemGuestRemovedBy(String by);

  /// No description provided for @problemBannedFromServer.
  ///
  /// In en, this message translates to:
  /// **'You’re banned from this server.'**
  String get problemBannedFromServer;

  /// No description provided for @problemGuestSignInClosedByAdmin.
  ///
  /// In en, this message translates to:
  /// **'An admin closed guest sign-in.'**
  String get problemGuestSignInClosedByAdmin;

  /// No description provided for @problemHelloFirst.
  ///
  /// In en, this message translates to:
  /// **'The connection wasn’t ready. Reload the page.'**
  String get problemHelloFirst;

  /// No description provided for @problemUnreadableCommand.
  ///
  /// In en, this message translates to:
  /// **'The server couldn’t read that. Reload the page.'**
  String get problemUnreadableCommand;

  /// No description provided for @problemUnsupportedProtocol.
  ///
  /// In en, this message translates to:
  /// **'This version of Wisetalk is too old for the server. Reload the page.'**
  String get problemUnsupportedProtocol;

  /// No description provided for @problemSlowDown.
  ///
  /// In en, this message translates to:
  /// **'Slow down a little.'**
  String get problemSlowDown;

  /// No description provided for @problemTooManyCommands.
  ///
  /// In en, this message translates to:
  /// **'Too many actions at once. Slow down a little.'**
  String get problemTooManyCommands;

  /// No description provided for @problemGone.
  ///
  /// In en, this message translates to:
  /// **'That’s gone.'**
  String get problemGone;

  /// No description provided for @problemInternal.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on the server.'**
  String get problemInternal;

  /// No description provided for @problemTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That’s too big to send.'**
  String get problemTooLarge;

  /// No description provided for @problemUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The server isn’t answering. Try again in a minute.'**
  String get problemUnavailable;

  /// Instead of the app, or in a message, when the system's key store (GNOME Keyring, Keychain, Keystore) doesn't answer.
  ///
  /// In en, this message translates to:
  /// **'Wisetalk can’t open your system’s password storage, where it keeps your servers and keys. Unlock it or restart your device, then try again.'**
  String get secretsUnavailable;

  /// In a message with a Try Again button, when signing out neither reached the server nor removed the session from this device.
  ///
  /// In en, this message translates to:
  /// **'You’re still signed in here. Wisetalk can’t reach the server or open your system’s password storage. Check your connection or unlock the storage, then try again.'**
  String get signOutFailed;

  /// No description provided for @gamesSpy.
  ///
  /// In en, this message translates to:
  /// **'Spy'**
  String get gamesSpy;

  /// No description provided for @gamesSpyAbout.
  ///
  /// In en, this message translates to:
  /// **'Everybody has the same word except the spy, who bluffs and wants somebody innocent convicted.'**
  String get gamesSpyAbout;

  /// No description provided for @gamesMafia.
  ///
  /// In en, this message translates to:
  /// **'Mafia'**
  String get gamesMafia;

  /// No description provided for @gamesMafiaAbout.
  ///
  /// In en, this message translates to:
  /// **'By night the mafia picks a victim. By day everybody talks and votes on who the mafia is.'**
  String get gamesMafiaAbout;

  /// No description provided for @gamesWhoAmI.
  ///
  /// In en, this message translates to:
  /// **'Who Am I'**
  String get gamesWhoAmI;

  /// No description provided for @gamesWhoAmIAbout.
  ///
  /// In en, this message translates to:
  /// **'You see everybody’s character but your own, and find out who you are with yes-or-no questions.'**
  String get gamesWhoAmIAbout;

  /// No description provided for @gamesStart.
  ///
  /// In en, this message translates to:
  /// **'Start a Game…'**
  String get gamesStart;

  /// No description provided for @gamesEnd.
  ///
  /// In en, this message translates to:
  /// **'End the Game'**
  String get gamesEnd;

  /// No description provided for @gamesEndTitle.
  ///
  /// In en, this message translates to:
  /// **'End the Game?'**
  String get gamesEndTitle;

  /// No description provided for @gamesEndMessage.
  ///
  /// In en, this message translates to:
  /// **'The round stops here for everybody, and nobody wins it.'**
  String get gamesEndMessage;

  /// No description provided for @gamesPlayedHere.
  ///
  /// In en, this message translates to:
  /// **'Game on: {game}'**
  String gamesPlayedHere(String game);

  /// No description provided for @gamesHushed.
  ///
  /// In en, this message translates to:
  /// **'The game keeps your microphone off for now'**
  String get gamesHushed;

  /// No description provided for @gamesTable.
  ///
  /// In en, this message translates to:
  /// **'Table: {game}'**
  String gamesTable(String game);

  /// No description provided for @gamesRound.
  ///
  /// In en, this message translates to:
  /// **'Round {count}'**
  String gamesRound(int count);

  /// No description provided for @gamesWatching.
  ///
  /// In en, this message translates to:
  /// **'You are watching. The cards stay secret until the round is over, and then you can sit down for the next one.'**
  String get gamesWatching;

  /// No description provided for @gamesTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'Time left: {time}'**
  String gamesTimeLeft(String time);

  /// No description provided for @gamesTenSeconds.
  ///
  /// In en, this message translates to:
  /// **'Ten seconds left'**
  String get gamesTenSeconds;

  /// No description provided for @gamesVotedBy.
  ///
  /// In en, this message translates to:
  /// **'Votes from {names}'**
  String gamesVotedBy(String names);

  /// No description provided for @gamesCardYours.
  ///
  /// In en, this message translates to:
  /// **'Your card'**
  String get gamesCardYours;

  /// No description provided for @gamesCardPeek.
  ///
  /// In en, this message translates to:
  /// **'Hold to peek, tap to turn over'**
  String get gamesCardPeek;

  /// No description provided for @gamesCardCover.
  ///
  /// In en, this message translates to:
  /// **'Tap to cover it again'**
  String get gamesCardCover;

  /// No description provided for @gamesCardSharing.
  ///
  /// In en, this message translates to:
  /// **'You are sharing your screen: others may see your card'**
  String get gamesCardSharing;

  /// No description provided for @gamesSeatYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get gamesSeatYou;

  /// No description provided for @gamesSeatSeated.
  ///
  /// In en, this message translates to:
  /// **'At the table'**
  String get gamesSeatSeated;

  /// No description provided for @gamesSeatWatching.
  ///
  /// In en, this message translates to:
  /// **'Watching'**
  String get gamesSeatWatching;

  /// No description provided for @gamesSeatDropped.
  ///
  /// In en, this message translates to:
  /// **'Lost the connection, the seat is kept for a minute'**
  String get gamesSeatDropped;

  /// No description provided for @gamesSeatGone.
  ///
  /// In en, this message translates to:
  /// **'Left the game'**
  String get gamesSeatGone;

  /// No description provided for @gamesLobbyReady.
  ///
  /// In en, this message translates to:
  /// **'Enough players. Start when you like.'**
  String get gamesLobbyReady;

  /// No description provided for @gamesLobbyWait.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the start.'**
  String get gamesLobbyWait;

  /// No description provided for @gamesLobbyStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get gamesLobbyStart;

  /// No description provided for @gamesLobbySitDown.
  ///
  /// In en, this message translates to:
  /// **'Sit Down'**
  String get gamesLobbySitDown;

  /// No description provided for @gamesLobbyGetUp.
  ///
  /// In en, this message translates to:
  /// **'Get Up'**
  String get gamesLobbyGetUp;

  /// No description provided for @gamesLobbySitHere.
  ///
  /// In en, this message translates to:
  /// **'Sit here'**
  String get gamesLobbySitHere;

  /// No description provided for @gamesLobbyFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get gamesLobbyFree;

  /// No description provided for @gamesLobbyFull.
  ///
  /// In en, this message translates to:
  /// **'The table is full.'**
  String get gamesLobbyFull;

  /// No description provided for @gamesLobbyChange.
  ///
  /// In en, this message translates to:
  /// **'Change…'**
  String get gamesLobbyChange;

  /// No description provided for @gamesFactsCommissioner.
  ///
  /// In en, this message translates to:
  /// **'With a commissioner'**
  String get gamesFactsCommissioner;

  /// No description provided for @gamesFactsDoctor.
  ///
  /// In en, this message translates to:
  /// **'With a doctor'**
  String get gamesFactsDoctor;

  /// No description provided for @gamesFactsNight.
  ///
  /// In en, this message translates to:
  /// **'A night lasts {time}'**
  String gamesFactsNight(String time);

  /// No description provided for @gamesFactsHush.
  ///
  /// In en, this message translates to:
  /// **'Microphones are off at night'**
  String get gamesFactsHush;

  /// No description provided for @gamesFactsDealPlayers.
  ///
  /// In en, this message translates to:
  /// **'Everybody picks a character for somebody else'**
  String get gamesFactsDealPlayers;

  /// No description provided for @gamesFactsDealRandom.
  ///
  /// In en, this message translates to:
  /// **'Characters are drawn at random'**
  String get gamesFactsDealRandom;

  /// No description provided for @gamesFactsTurn.
  ///
  /// In en, this message translates to:
  /// **'{time} for a question'**
  String gamesFactsTurn(String time);

  /// No description provided for @gamesFactsNoLimit.
  ///
  /// In en, this message translates to:
  /// **'Questions take as long as they take'**
  String get gamesFactsNoLimit;

  /// No description provided for @gamesPresetEverywhere.
  ///
  /// In en, this message translates to:
  /// **'All languages'**
  String get gamesPresetEverywhere;

  /// No description provided for @gamesLaunchTitle.
  ///
  /// In en, this message translates to:
  /// **'Start a Game'**
  String get gamesLaunchTitle;

  /// No description provided for @gamesLaunchChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change the Game'**
  String get gamesLaunchChangeTitle;

  /// No description provided for @gamesLaunchWhich.
  ///
  /// In en, this message translates to:
  /// **'Game'**
  String get gamesLaunchWhich;

  /// No description provided for @gamesLaunchPlayers.
  ///
  /// In en, this message translates to:
  /// **'{min} to {max} players'**
  String gamesLaunchPlayers(int min, int max);

  /// No description provided for @gamesLaunchMinutes.
  ///
  /// In en, this message translates to:
  /// **'{min} to {max} minutes'**
  String gamesLaunchMinutes(int min, int max);

  /// No description provided for @gamesLaunchPreset.
  ///
  /// In en, this message translates to:
  /// **'Preset'**
  String get gamesLaunchPreset;

  /// No description provided for @gamesLaunchSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get gamesLaunchSearch;

  /// No description provided for @gamesLaunchNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches.'**
  String get gamesLaunchNoMatch;

  /// No description provided for @gamesLaunchNoPresets.
  ///
  /// In en, this message translates to:
  /// **'No presets for this game are switched on. An admin can add some.'**
  String get gamesLaunchNoPresets;

  /// No description provided for @gamesLaunchLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Cannot load the presets.'**
  String get gamesLaunchLoadFailed;

  /// No description provided for @gamesLaunchSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get gamesLaunchSettings;

  /// No description provided for @gamesLaunchOpen.
  ///
  /// In en, this message translates to:
  /// **'Open the Table'**
  String get gamesLaunchOpen;

  /// No description provided for @gamesLaunchChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get gamesLaunchChange;

  /// No description provided for @gamesSetupByPlayers.
  ///
  /// In en, this message translates to:
  /// **'By number of players'**
  String get gamesSetupByPlayers;

  /// No description provided for @gamesSetupMinutes.
  ///
  /// In en, this message translates to:
  /// **'Time for all hints'**
  String get gamesSetupMinutes;

  /// No description provided for @gamesSetupSpies.
  ///
  /// In en, this message translates to:
  /// **'Spies'**
  String get gamesSetupSpies;

  /// No description provided for @gamesSetupSpiesDetail.
  ///
  /// In en, this message translates to:
  /// **'Two only from 7 players on'**
  String get gamesSetupSpiesDetail;

  /// No description provided for @gamesSetupMafia.
  ///
  /// In en, this message translates to:
  /// **'Mafiosi'**
  String get gamesSetupMafia;

  /// No description provided for @gamesSetupCommissioner.
  ///
  /// In en, this message translates to:
  /// **'Commissioner'**
  String get gamesSetupCommissioner;

  /// No description provided for @gamesSetupCommissionerDetail.
  ///
  /// In en, this message translates to:
  /// **'Checks one person every night'**
  String get gamesSetupCommissionerDetail;

  /// No description provided for @gamesSetupDoctor.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get gamesSetupDoctor;

  /// No description provided for @gamesSetupDoctorDetail.
  ///
  /// In en, this message translates to:
  /// **'Protects one person every night'**
  String get gamesSetupDoctorDetail;

  /// No description provided for @gamesSetupWith.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get gamesSetupWith;

  /// No description provided for @gamesSetupWithout.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get gamesSetupWithout;

  /// No description provided for @gamesSetupNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get gamesSetupNight;

  /// No description provided for @gamesSetupDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get gamesSetupDay;

  /// No description provided for @gamesSetupVote.
  ///
  /// In en, this message translates to:
  /// **'Vote'**
  String get gamesSetupVote;

  /// No description provided for @gamesSetupHush.
  ///
  /// In en, this message translates to:
  /// **'Turn microphones off'**
  String get gamesSetupHush;

  /// No description provided for @gamesSetupHushDetail.
  ///
  /// In en, this message translates to:
  /// **'At night for everybody, and for the fallen until the end'**
  String get gamesSetupHushDetail;

  /// No description provided for @gamesSetupDeal.
  ///
  /// In en, this message translates to:
  /// **'Who picks the characters'**
  String get gamesSetupDeal;

  /// No description provided for @gamesSetupDealPlayers.
  ///
  /// In en, this message translates to:
  /// **'Players, for each other'**
  String get gamesSetupDealPlayers;

  /// No description provided for @gamesSetupDealRandom.
  ///
  /// In en, this message translates to:
  /// **'Chance'**
  String get gamesSetupDealRandom;

  /// No description provided for @gamesSetupOwnWords.
  ///
  /// In en, this message translates to:
  /// **'Own characters'**
  String get gamesSetupOwnWords;

  /// No description provided for @gamesSetupOwnWordsDetail.
  ///
  /// In en, this message translates to:
  /// **'Write anybody, also from outside the preset'**
  String get gamesSetupOwnWordsDetail;

  /// No description provided for @gamesSetupTurn.
  ///
  /// In en, this message translates to:
  /// **'Time for a question'**
  String get gamesSetupTurn;

  /// No description provided for @gamesSetupNoLimit.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get gamesSetupNoLimit;

  /// No description provided for @gamesMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Game options'**
  String get gamesMenuTitle;

  /// No description provided for @gamesMenuChange.
  ///
  /// In en, this message translates to:
  /// **'Change the Game…'**
  String get gamesMenuChange;

  /// No description provided for @gamesMenuLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave the Game'**
  String get gamesMenuLeave;

  /// No description provided for @gamesMenuRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove a Player'**
  String get gamesMenuRemove;

  /// No description provided for @gamesResultsWinners.
  ///
  /// In en, this message translates to:
  /// **'Winners'**
  String get gamesResultsWinners;

  /// No description provided for @gamesResultsAgain.
  ///
  /// In en, this message translates to:
  /// **'Play Again'**
  String get gamesResultsAgain;

  /// No description provided for @gamesResultsWait.
  ///
  /// In en, this message translates to:
  /// **'Whoever runs the game can start another round.'**
  String get gamesResultsWait;

  /// No description provided for @gamesRulesOpen.
  ///
  /// In en, this message translates to:
  /// **'How to Play'**
  String get gamesRulesOpen;

  /// No description provided for @gamesRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'How to Play {game}'**
  String gamesRulesTitle(String game);

  /// No description provided for @gamesRulesSpy1.
  ///
  /// In en, this message translates to:
  /// **'Vote for a theme. Everybody then gets a card with the same word of that theme, and only the spy’s card has none. In a big company there are two spies, who do not know each other.'**
  String get gamesRulesSpy1;

  /// No description provided for @gamesRulesSpy2.
  ///
  /// In en, this message translates to:
  /// **'Take turns to hint at the word aloud without naming it. Too vague a hint makes you look like the spy, too clear a one tells the spy the word.'**
  String get gamesRulesSpy2;

  /// No description provided for @gamesRulesSpy3.
  ///
  /// In en, this message translates to:
  /// **'When everybody has given a hint, you may accuse somebody, once a round. The clock stops and the others vote. They all have to agree; against two spies one may disagree. If you convict somebody innocent, the spy wins.'**
  String get gamesRulesSpy3;

  /// No description provided for @gamesRulesSpy4.
  ///
  /// In en, this message translates to:
  /// **'The spy can also name the word at any time: right wins, wrong loses. When the time is up there is one last vote. If it does not catch a spy, the spy wins.'**
  String get gamesRulesSpy4;

  /// No description provided for @gamesRulesMafia1.
  ///
  /// In en, this message translates to:
  /// **'Everybody gets a secret role. The mafia know each other. The civilians know only themselves.'**
  String get gamesRulesMafia1;

  /// No description provided for @gamesRulesMafia2.
  ///
  /// In en, this message translates to:
  /// **'At night the mafia choose a victim, the commissioner checks somebody and the doctor protects somebody. The civilians tap a suspect too, so that nobody gives themselves away. In the first night nobody dies.'**
  String get gamesRulesMafia2;

  /// No description provided for @gamesRulesMafia3.
  ///
  /// In en, this message translates to:
  /// **'By day everybody talks and then votes on who has to go. After a tie there is one more vote. If that is a tie too, nobody goes. Whoever goes decides whether to show their card.'**
  String get gamesRulesMafia3;

  /// No description provided for @gamesRulesMafia4.
  ///
  /// In en, this message translates to:
  /// **'The town wins when no mafioso is left. The mafia win once they are as many as all the others.'**
  String get gamesRulesMafia4;

  /// No description provided for @gamesRulesWhoAmI1.
  ///
  /// In en, this message translates to:
  /// **'Everybody wears a note with a character on it. You see all the notes but your own.'**
  String get gamesRulesWhoAmI1;

  /// No description provided for @gamesRulesWhoAmI2.
  ///
  /// In en, this message translates to:
  /// **'On your turn, ask aloud something the others can answer with yes or no. They tap their answers. Unless most say no, you ask on.'**
  String get gamesRulesWhoAmI2;

  /// No description provided for @gamesRulesWhoAmI3.
  ///
  /// In en, this message translates to:
  /// **'When you think you know, guess. If you are right, you see your note and take your place. If you are wrong, the turn passes.'**
  String get gamesRulesWhoAmI3;

  /// No description provided for @gamesRulesWhoAmI4.
  ///
  /// In en, this message translates to:
  /// **'The first to guess wins the round. The last one left gets three more questions before all the notes come off.'**
  String get gamesRulesWhoAmI4;

  /// No description provided for @gamesCharacters.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} character} other{{count} characters}}'**
  String gamesCharacters(int count);

  /// No description provided for @gamesLobbyMissing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{One more player is needed.} other{{count} more players are needed.}}'**
  String gamesLobbyMissing(int count);

  /// No description provided for @gamesLobbySeated.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} at the table} other{{count} at the table}}'**
  String gamesLobbySeated(int count);

  /// No description provided for @gamesFactsSpies.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{One spy} other{{count} spies}}'**
  String gamesFactsSpies(int count);

  /// No description provided for @gamesFactsMafia.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{One mafioso} other{{count} mafiosi}}'**
  String gamesFactsMafia(int count);

  /// No description provided for @gamesSeatWins.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Won {count} round} other{Won {count} rounds}}'**
  String gamesSeatWins(int count);

  /// No description provided for @problemGameTextInvalid.
  ///
  /// In en, this message translates to:
  /// **'Write one line of at most 60 characters.'**
  String get problemGameTextInvalid;

  /// No description provided for @gamesNewer.
  ///
  /// In en, this message translates to:
  /// **'This game is newer than your app. Update the app to play it.'**
  String get gamesNewer;

  /// No description provided for @problemNoSuchPreset.
  ///
  /// In en, this message translates to:
  /// **'This preset is not on the server any more.'**
  String get problemNoSuchPreset;

  /// No description provided for @problemPresetBuiltIn.
  ///
  /// In en, this message translates to:
  /// **'This preset came with the server. It can only be turned off.'**
  String get problemPresetBuiltIn;

  /// No description provided for @problemPresetInvalid.
  ///
  /// In en, this message translates to:
  /// **'The preset does not fit: {path} {detail}'**
  String problemPresetInvalid(String path, String detail);

  /// No description provided for @problemTooManyPresets.
  ///
  /// In en, this message translates to:
  /// **'This server has as many presets as it can. Delete one first.'**
  String get problemTooManyPresets;

  /// No description provided for @problemOnlyManagersRunGames.
  ///
  /// In en, this message translates to:
  /// **'Only people who manage the channel can run games in it.'**
  String get problemOnlyManagersRunGames;

  /// No description provided for @problemGameOff.
  ///
  /// In en, this message translates to:
  /// **'This game is switched off on this server.'**
  String get problemGameOff;

  /// No description provided for @problemNoGame.
  ///
  /// In en, this message translates to:
  /// **'There is no game in this channel.'**
  String get problemNoGame;

  /// No description provided for @problemGameAlreadyOpen.
  ///
  /// In en, this message translates to:
  /// **'A game is already on in this channel.'**
  String get problemGameAlreadyOpen;

  /// No description provided for @problemGameSetupInvalid.
  ///
  /// In en, this message translates to:
  /// **'These settings don’t fit the game.'**
  String get problemGameSetupInvalid;

  /// No description provided for @problemGameNeedsPlayers.
  ///
  /// In en, this message translates to:
  /// **'Not enough players yet. This game needs at least {min}.'**
  String problemGameNeedsPlayers(int min);

  /// No description provided for @problemGameFull.
  ///
  /// In en, this message translates to:
  /// **'The table is full. This game takes at most {max} players.'**
  String problemGameFull(int max);

  /// No description provided for @problemNotAPlayer.
  ///
  /// In en, this message translates to:
  /// **'You are watching this game, not playing it.'**
  String get problemNotAPlayer;

  /// No description provided for @problemNotNow.
  ///
  /// In en, this message translates to:
  /// **'That can’t be done at this moment of the game.'**
  String get problemNotNow;

  /// No description provided for @gamesMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} minute} other{{count} minutes}}'**
  String gamesMinutes(int count);

  /// No description provided for @gamesSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} second} other{{count} seconds}}'**
  String gamesSeconds(int count);

  /// No description provided for @gamesFactsHints.
  ///
  /// In en, this message translates to:
  /// **'Hints for {time}'**
  String gamesFactsHints(String time);

  /// No description provided for @gamesFactsHint.
  ///
  /// In en, this message translates to:
  /// **'{time} for a hint'**
  String gamesFactsHint(String time);

  /// No description provided for @gamesFactsWords.
  ///
  /// In en, this message translates to:
  /// **'Everybody sees all the words'**
  String get gamesFactsWords;

  /// No description provided for @gamesLaunchThemeVote.
  ///
  /// In en, this message translates to:
  /// **'Players vote for the theme at the table.'**
  String get gamesLaunchThemeVote;

  /// No description provided for @gamesSetupHint.
  ///
  /// In en, this message translates to:
  /// **'Time for one hint'**
  String get gamesSetupHint;

  /// No description provided for @gamesSetupWords.
  ///
  /// In en, this message translates to:
  /// **'Show all the words'**
  String get gamesSetupWords;

  /// No description provided for @gamesSetupWordsDetail.
  ///
  /// In en, this message translates to:
  /// **'Everybody sees the list of the theme. Easier for the spy'**
  String get gamesSetupWordsDetail;

  /// No description provided for @gamesSpyDossier.
  ///
  /// In en, this message translates to:
  /// **'Your file'**
  String get gamesSpyDossier;

  /// No description provided for @gamesSpyTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme: {theme}'**
  String gamesSpyTheme(String theme);

  /// No description provided for @gamesSpyCardSpy.
  ///
  /// In en, this message translates to:
  /// **'You are the spy'**
  String get gamesSpyCardSpy;

  /// No description provided for @gamesSpyCardSpyHint.
  ///
  /// In en, this message translates to:
  /// **'On your turn, say something vague that could fit the theme. Get somebody innocent convicted, or guess the word.'**
  String get gamesSpyCardSpyHint;

  /// No description provided for @gamesSpyCardSaid.
  ///
  /// In en, this message translates to:
  /// **'Your word: {word}.'**
  String gamesSpyCardSaid(String word);

  /// No description provided for @gamesSpyTurnYours.
  ///
  /// In en, this message translates to:
  /// **'Your turn: give a hint'**
  String get gamesSpyTurnYours;

  /// No description provided for @gamesSpyTurnHow.
  ///
  /// In en, this message translates to:
  /// **'Give a hint aloud without naming the word. No word? Bluff.'**
  String get gamesSpyTurnHow;

  /// No description provided for @gamesSpyTurnOther.
  ///
  /// In en, this message translates to:
  /// **'{name} gives a hint'**
  String gamesSpyTurnOther(String name);

  /// No description provided for @gamesSpyTurnNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {name}'**
  String gamesSpyTurnNext(String name);

  /// No description provided for @gamesSpyTurnYouNext.
  ///
  /// In en, this message translates to:
  /// **'You are next. Think of a hint.'**
  String get gamesSpyTurnYouNext;

  /// No description provided for @gamesSpyTurnSaid.
  ///
  /// In en, this message translates to:
  /// **'Said It'**
  String get gamesSpyTurnSaid;

  /// No description provided for @gamesSpyTurnPass.
  ///
  /// In en, this message translates to:
  /// **'Pass the Turn On'**
  String get gamesSpyTurnPass;

  /// No description provided for @gamesSpyNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Who said what'**
  String get gamesSpyNotesTitle;

  /// No description provided for @gamesSpyNotesPrivate.
  ///
  /// In en, this message translates to:
  /// **'Only you see your notes.'**
  String get gamesSpyNotesPrivate;

  /// No description provided for @gamesSpyNotesOf.
  ///
  /// In en, this message translates to:
  /// **'Your note on {name}'**
  String gamesSpyNotesOf(String name);

  /// No description provided for @gamesSpyNotesPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'What is the hint?'**
  String get gamesSpyNotesPlaceholder;

  /// No description provided for @gamesSpyWordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Words of the theme'**
  String get gamesSpyWordsTitle;

  /// No description provided for @gamesSpyWordsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a word to cross it off. Only you see the marks.'**
  String get gamesSpyWordsHint;

  /// No description provided for @gamesSpyThemesTitle.
  ///
  /// In en, this message translates to:
  /// **'Vote for a theme'**
  String get gamesSpyThemesTitle;

  /// No description provided for @gamesSpyThemesHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the one you want. You can change your mind until the start.'**
  String get gamesSpyThemesHint;

  /// No description provided for @gamesSpyThemesSit.
  ///
  /// In en, this message translates to:
  /// **'Those who sit at the table vote.'**
  String get gamesSpyThemesSit;

  /// No description provided for @gamesSpyThemesDefault.
  ///
  /// In en, this message translates to:
  /// **'default'**
  String get gamesSpyThemesDefault;

  /// No description provided for @gamesSpyThemesNone.
  ///
  /// In en, this message translates to:
  /// **'Played if nobody votes'**
  String get gamesSpyThemesNone;

  /// No description provided for @gamesSpyThemesLeads.
  ///
  /// In en, this message translates to:
  /// **'Leads the vote'**
  String get gamesSpyThemesLeads;

  /// No description provided for @gamesSpyThemesLeader.
  ///
  /// In en, this message translates to:
  /// **'{theme} leads the vote.'**
  String gamesSpyThemesLeader(String theme);

  /// No description provided for @gamesSpyThemesTie.
  ///
  /// In en, this message translates to:
  /// **'A tie: chance decides'**
  String get gamesSpyThemesTie;

  /// No description provided for @gamesSpyAccuseOpen.
  ///
  /// In en, this message translates to:
  /// **'Accuse…'**
  String get gamesSpyAccuseOpen;

  /// No description provided for @gamesSpyAccuseEarly.
  ///
  /// In en, this message translates to:
  /// **'You may accuse somebody once everybody has given a hint.'**
  String get gamesSpyAccuseEarly;

  /// No description provided for @gamesSpyAccuseOnce.
  ///
  /// In en, this message translates to:
  /// **'You may accuse somebody once a round.'**
  String get gamesSpyAccuseOnce;

  /// No description provided for @gamesSpyAccuseUsed.
  ///
  /// In en, this message translates to:
  /// **'You have made your accusation for this round.'**
  String get gamesSpyAccuseUsed;

  /// No description provided for @gamesSpyAccuseTitle.
  ///
  /// In en, this message translates to:
  /// **'Whom do you accuse?'**
  String get gamesSpyAccuseTitle;

  /// No description provided for @gamesSpyAccuseDetail.
  ///
  /// In en, this message translates to:
  /// **'Tap a person. The clock stops and the others vote.'**
  String get gamesSpyAccuseDetail;

  /// No description provided for @gamesSpyAccusationTitle.
  ///
  /// In en, this message translates to:
  /// **'Is {suspect} a spy?'**
  String gamesSpyAccusationTitle(String suspect);

  /// No description provided for @gamesSpyAccusationBy.
  ///
  /// In en, this message translates to:
  /// **'{by} thinks so.'**
  String gamesSpyAccusationBy(String by);

  /// No description provided for @gamesSpyAccusationAll.
  ///
  /// In en, this message translates to:
  /// **'Everybody has to agree.'**
  String get gamesSpyAccusationAll;

  /// No description provided for @gamesSpyAccusationButOne.
  ///
  /// In en, this message translates to:
  /// **'One of you may disagree.'**
  String get gamesSpyAccusationButOne;

  /// No description provided for @gamesSpyAccusationYou.
  ///
  /// In en, this message translates to:
  /// **'{by} accuses you'**
  String gamesSpyAccusationYou(String by);

  /// No description provided for @gamesSpyAccusationDefend.
  ///
  /// In en, this message translates to:
  /// **'Defend yourself aloud while the others vote.'**
  String get gamesSpyAccusationDefend;

  /// No description provided for @gamesSpyAccusationYours.
  ///
  /// In en, this message translates to:
  /// **'You accuse {suspect}'**
  String gamesSpyAccusationYours(String suspect);

  /// No description provided for @gamesSpyAccusationConvince.
  ///
  /// In en, this message translates to:
  /// **'Your vote is in. Convince the others.'**
  String get gamesSpyAccusationConvince;

  /// No description provided for @gamesSpyAccusationStopped.
  ///
  /// In en, this message translates to:
  /// **'The clock has stopped with {time} left'**
  String gamesSpyAccusationStopped(String time);

  /// No description provided for @gamesSpyAccusationChoice.
  ///
  /// In en, this message translates to:
  /// **'Your vote'**
  String get gamesSpyAccusationChoice;

  /// No description provided for @gamesSpyAccusationYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, a spy'**
  String get gamesSpyAccusationYes;

  /// No description provided for @gamesSpyAccusationNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get gamesSpyAccusationNo;

  /// No description provided for @gamesSpyAccusationFailed.
  ///
  /// In en, this message translates to:
  /// **'Not enough votes against {suspect}. The hints go on.'**
  String gamesSpyAccusationFailed(String suspect);

  /// No description provided for @gamesSpyGuessOpen.
  ///
  /// In en, this message translates to:
  /// **'Name the Word…'**
  String get gamesSpyGuessOpen;

  /// No description provided for @gamesSpyVotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Who has voted'**
  String get gamesSpyVotesTitle;

  /// No description provided for @gamesSpyVotesIn.
  ///
  /// In en, this message translates to:
  /// **'Has voted'**
  String get gamesSpyVotesIn;

  /// No description provided for @gamesSpyVotesWaiting.
  ///
  /// In en, this message translates to:
  /// **'Has not voted yet'**
  String get gamesSpyVotesWaiting;

  /// No description provided for @gamesSpyLastTap.
  ///
  /// In en, this message translates to:
  /// **'Tap a photo. The most votes convict, and after a tie the spy gets away.'**
  String get gamesSpyLastTap;

  /// No description provided for @gamesSpyLastVoted.
  ///
  /// In en, this message translates to:
  /// **'Your vote is in. You can change it until everybody has voted.'**
  String get gamesSpyLastVoted;

  /// No description provided for @gamesSpyLastWatch.
  ///
  /// In en, this message translates to:
  /// **'Everybody names a suspect. The most votes convict, and after a tie the spy gets away.'**
  String get gamesSpyLastWatch;

  /// No description provided for @gamesSpyGuessTitle.
  ///
  /// In en, this message translates to:
  /// **'Name the Word'**
  String get gamesSpyGuessTitle;

  /// No description provided for @gamesSpyGuessLabel.
  ///
  /// In en, this message translates to:
  /// **'The word'**
  String get gamesSpyGuessLabel;

  /// No description provided for @gamesSpyGuessSpy.
  ///
  /// In en, this message translates to:
  /// **'The round ends with this. If you are right, the spy wins; if not, everybody else does.'**
  String get gamesSpyGuessSpy;

  /// No description provided for @gamesSpyGuessOthers.
  ///
  /// In en, this message translates to:
  /// **'Only the spy can do this. Nothing happens if you do. The button is there for everybody so that no screen gives the spy away.'**
  String get gamesSpyGuessOthers;

  /// No description provided for @gamesSpyGuessAction.
  ///
  /// In en, this message translates to:
  /// **'Name It'**
  String get gamesSpyGuessAction;

  /// No description provided for @gamesSpyJudgeTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} is the spy. Does it count?'**
  String gamesSpyJudgeTitle(String name);

  /// No description provided for @gamesSpyJudgeDetail.
  ///
  /// In en, this message translates to:
  /// **'Compare the answer with the word on your card. Only those who have the word are counted.'**
  String get gamesSpyJudgeDetail;

  /// No description provided for @gamesSpyJudgeWatch.
  ///
  /// In en, this message translates to:
  /// **'The players compare the answer with the word.'**
  String get gamesSpyJudgeWatch;

  /// No description provided for @gamesSpyJudgeMine.
  ///
  /// In en, this message translates to:
  /// **'The others decide'**
  String get gamesSpyJudgeMine;

  /// No description provided for @gamesSpyJudgeMineDetail.
  ///
  /// In en, this message translates to:
  /// **'They are voting on whether you named the word.'**
  String get gamesSpyJudgeMineDetail;

  /// No description provided for @gamesSpyJudgeYes.
  ///
  /// In en, this message translates to:
  /// **'It Counts'**
  String get gamesSpyJudgeYes;

  /// No description provided for @gamesSpyJudgeNo.
  ///
  /// In en, this message translates to:
  /// **'It Doesn’t'**
  String get gamesSpyJudgeNo;

  /// No description provided for @gamesSpyTagAccuse.
  ///
  /// In en, this message translates to:
  /// **'Accuse'**
  String get gamesSpyTagAccuse;

  /// No description provided for @gamesSpyTagVote.
  ///
  /// In en, this message translates to:
  /// **'Vote'**
  String get gamesSpyTagVote;

  /// No description provided for @gamesSpyTagSuspect.
  ///
  /// In en, this message translates to:
  /// **'Accused'**
  String get gamesSpyTagSuspect;

  /// No description provided for @gamesSpyTagSpy.
  ///
  /// In en, this message translates to:
  /// **'Spy'**
  String get gamesSpyTagSpy;

  /// No description provided for @gamesSpyEndCaught.
  ///
  /// In en, this message translates to:
  /// **'The spy is caught'**
  String get gamesSpyEndCaught;

  /// No description provided for @gamesSpyEndCalledOff.
  ///
  /// In en, this message translates to:
  /// **'The round is called off'**
  String get gamesSpyEndCalledOff;

  /// No description provided for @gamesSpyEndConvicted.
  ///
  /// In en, this message translates to:
  /// **'The votes were right about {player}.'**
  String gamesSpyEndConvicted(String player);

  /// No description provided for @gamesSpyEndInnocent.
  ///
  /// In en, this message translates to:
  /// **'The votes went against {player}, who was no spy.'**
  String gamesSpyEndInnocent(String player);

  /// No description provided for @gamesSpyEndGuessed.
  ///
  /// In en, this message translates to:
  /// **'{player} named the word: {guess}.'**
  String gamesSpyEndGuessed(String player, String guess);

  /// No description provided for @gamesSpyEndWrong.
  ///
  /// In en, this message translates to:
  /// **'{player} named the wrong word: {guess}.'**
  String gamesSpyEndWrong(String player, String guess);

  /// No description provided for @gamesSpyEndNoVerdict.
  ///
  /// In en, this message translates to:
  /// **'The last vote did not settle on anybody.'**
  String get gamesSpyEndNoVerdict;

  /// No description provided for @gamesSpyEndTooFew.
  ///
  /// In en, this message translates to:
  /// **'The spy left, or too few players stayed. Nobody wins.'**
  String get gamesSpyEndTooFew;

  /// No description provided for @gamesSpyEndWord.
  ///
  /// In en, this message translates to:
  /// **'The word'**
  String get gamesSpyEndWord;

  /// No description provided for @gamesSpyStampSolved.
  ///
  /// In en, this message translates to:
  /// **'Solved'**
  String get gamesSpyStampSolved;

  /// No description provided for @gamesSpyStampUnsolved.
  ///
  /// In en, this message translates to:
  /// **'Unsolved'**
  String get gamesSpyStampUnsolved;

  /// No description provided for @gamesSpyStampCalledOff.
  ///
  /// In en, this message translates to:
  /// **'Called off'**
  String get gamesSpyStampCalledOff;

  /// No description provided for @gamesSpySealed.
  ///
  /// In en, this message translates to:
  /// **'Sealed file'**
  String get gamesSpySealed;

  /// No description provided for @gamesSkipVote.
  ///
  /// In en, this message translates to:
  /// **'Go to the Vote'**
  String get gamesSkipVote;

  /// No description provided for @gamesSkipNight.
  ///
  /// In en, this message translates to:
  /// **'Start the Night'**
  String get gamesSkipNight;

  /// No description provided for @gamesSkipWord.
  ///
  /// In en, this message translates to:
  /// **'End the Last Word'**
  String get gamesSkipWord;

  /// No description provided for @gamesSkipQuestions.
  ///
  /// In en, this message translates to:
  /// **'Start the Questions'**
  String get gamesSkipQuestions;

  /// No description provided for @gamesSkipQuestion.
  ///
  /// In en, this message translates to:
  /// **'End This Question'**
  String get gamesSkipQuestion;

  /// No description provided for @gamesSkipTitle.
  ///
  /// In en, this message translates to:
  /// **'Go On Now?'**
  String get gamesSkipTitle;

  /// No description provided for @gamesSkipMessage.
  ///
  /// In en, this message translates to:
  /// **'This ends at once for everybody, however much time is left.'**
  String get gamesSkipMessage;

  /// No description provided for @gamesSetupTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme if nobody votes'**
  String get gamesSetupTheme;

  /// No description provided for @gamesSpyUntilVote.
  ///
  /// In en, this message translates to:
  /// **'until the last vote'**
  String get gamesSpyUntilVote;

  /// No description provided for @gamesWords.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} word} other{{count} words}}'**
  String gamesWords(int count);

  /// No description provided for @gamesSpyAmong.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{One spy among you} other{{count} spies among you}}'**
  String gamesSpyAmong(int count);

  /// No description provided for @gamesSpyLastTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Time is up. Who is the spy?} other{Time is up. Who is a spy?}}'**
  String gamesSpyLastTitle(int count);

  /// No description provided for @gamesSpyEndAway.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{The spy wins} other{The spies win}}'**
  String gamesSpyEndAway(int count);

  /// No description provided for @gamesSpyEndSpies.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{The spy} other{The spies}}'**
  String gamesSpyEndSpies(int count);

  /// No description provided for @gamesMafiaRoleCivilian.
  ///
  /// In en, this message translates to:
  /// **'Civilian'**
  String get gamesMafiaRoleCivilian;

  /// No description provided for @gamesMafiaRoleMafia.
  ///
  /// In en, this message translates to:
  /// **'Mafia'**
  String get gamesMafiaRoleMafia;

  /// No description provided for @gamesMafiaRoleCommissioner.
  ///
  /// In en, this message translates to:
  /// **'Commissioner'**
  String get gamesMafiaRoleCommissioner;

  /// No description provided for @gamesMafiaRoleDoctor.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get gamesMafiaRoleDoctor;

  /// No description provided for @gamesMafiaRoleIs.
  ///
  /// In en, this message translates to:
  /// **'Role: {role}'**
  String gamesMafiaRoleIs(String role);

  /// No description provided for @gamesMafiaRoleSecret.
  ///
  /// In en, this message translates to:
  /// **'The role stays a secret until the end.'**
  String get gamesMafiaRoleSecret;

  /// No description provided for @gamesMafiaAboutCivilian.
  ///
  /// In en, this message translates to:
  /// **'Work out by day who the mafia is, and vote them out.'**
  String get gamesMafiaAboutCivilian;

  /// No description provided for @gamesMafiaAboutMafia.
  ///
  /// In en, this message translates to:
  /// **'Choose who falls at night. By day, pass for a civilian.'**
  String get gamesMafiaAboutMafia;

  /// No description provided for @gamesMafiaAboutCommissioner.
  ///
  /// In en, this message translates to:
  /// **'Check one person every night. The answers are in your notebook.'**
  String get gamesMafiaAboutCommissioner;

  /// No description provided for @gamesMafiaAboutDoctor.
  ///
  /// In en, this message translates to:
  /// **'Protect one person every night, or yourself. Never the same one twice running.'**
  String get gamesMafiaAboutDoctor;

  /// No description provided for @gamesMafiaCardsTitle.
  ///
  /// In en, this message translates to:
  /// **'The cards are dealt'**
  String get gamesMafiaCardsTitle;

  /// No description provided for @gamesMafiaCardsDetail.
  ///
  /// In en, this message translates to:
  /// **'Look at yours so that nobody else sees it. Night falls when everybody is ready.'**
  String get gamesMafiaCardsDetail;

  /// No description provided for @gamesMafiaCardsWatch.
  ///
  /// In en, this message translates to:
  /// **'Everybody is looking at their card. Night falls when they are ready.'**
  String get gamesMafiaCardsWatch;

  /// No description provided for @gamesMafiaCardsReady.
  ///
  /// In en, this message translates to:
  /// **'I Am Ready'**
  String get gamesMafiaCardsReady;

  /// No description provided for @gamesMafiaCardsDeck.
  ///
  /// In en, this message translates to:
  /// **'In this round'**
  String get gamesMafiaCardsDeck;

  /// No description provided for @gamesMafiaReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get gamesMafiaReady;

  /// No description provided for @gamesMafiaWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the others.'**
  String get gamesMafiaWaiting;

  /// No description provided for @gamesMafiaNightTitle.
  ///
  /// In en, this message translates to:
  /// **'Night {day}'**
  String gamesMafiaNightTitle(int day);

  /// No description provided for @gamesMafiaNightAsleep.
  ///
  /// In en, this message translates to:
  /// **'The town is asleep. Morning comes when the candle has burned down.'**
  String get gamesMafiaNightAsleep;

  /// No description provided for @gamesMafiaNightMafia.
  ///
  /// In en, this message translates to:
  /// **'Whom does the town lose tonight?'**
  String get gamesMafiaNightMafia;

  /// No description provided for @gamesMafiaNightMafiaTeam.
  ///
  /// In en, this message translates to:
  /// **'Whom does the town lose tonight? You see each other’s marks, and most marks decide.'**
  String get gamesMafiaNightMafiaTeam;

  /// No description provided for @gamesMafiaNightCommissioner.
  ///
  /// In en, this message translates to:
  /// **'Whom do you check tonight? In the morning the answer is in your notebook.'**
  String get gamesMafiaNightCommissioner;

  /// No description provided for @gamesMafiaNightDoctor.
  ///
  /// In en, this message translates to:
  /// **'Whom do you protect tonight?'**
  String get gamesMafiaNightDoctor;

  /// No description provided for @gamesMafiaNightCivilian.
  ///
  /// In en, this message translates to:
  /// **'Whom do you suspect? It changes nothing, but it covers those who have work to do.'**
  String get gamesMafiaNightCivilian;

  /// No description provided for @gamesMafiaNightMeetTeam.
  ///
  /// In en, this message translates to:
  /// **'You are in this together: {names}. Nobody falls on the first night. Mark somebody to agree on a plan.'**
  String gamesMafiaNightMeetTeam(String names);

  /// No description provided for @gamesMafiaNightMeetAlone.
  ///
  /// In en, this message translates to:
  /// **'You are the only mafioso. Nobody falls on the first night. Mark anybody.'**
  String get gamesMafiaNightMeetAlone;

  /// No description provided for @gamesMafiaNightMeetDoctor.
  ///
  /// In en, this message translates to:
  /// **'Nobody is in danger on the first night. Tap anybody, so that nobody can tell who you are.'**
  String get gamesMafiaNightMeetDoctor;

  /// No description provided for @gamesMafiaNightPrivate.
  ///
  /// In en, this message translates to:
  /// **'You are sharing your screen, so what you do tonight is written on your card. Turn it over only when nobody watches.'**
  String get gamesMafiaNightPrivate;

  /// No description provided for @gamesMafiaChange.
  ///
  /// In en, this message translates to:
  /// **'You can change your choice until the time is up.'**
  String get gamesMafiaChange;

  /// No description provided for @gamesMafiaTagTeam.
  ///
  /// In en, this message translates to:
  /// **'With you'**
  String get gamesMafiaTagTeam;

  /// No description provided for @gamesMafiaTagLastNight.
  ///
  /// In en, this message translates to:
  /// **'Last night'**
  String get gamesMafiaTagLastNight;

  /// No description provided for @gamesMafiaDayWaking.
  ///
  /// In en, this message translates to:
  /// **'The town wakes up'**
  String get gamesMafiaDayWaking;

  /// No description provided for @gamesMafiaDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String gamesMafiaDayTitle(int day);

  /// No description provided for @gamesMafiaDayTalk.
  ///
  /// In en, this message translates to:
  /// **'Talk it over. The vote begins once enough people are ready.'**
  String get gamesMafiaDayTalk;

  /// No description provided for @gamesMafiaDayCheck.
  ///
  /// In en, this message translates to:
  /// **'Your checks are in your notebook. Turn your card over to read them.'**
  String get gamesMafiaDayCheck;

  /// No description provided for @gamesMafiaDayReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to Vote'**
  String get gamesMafiaDayReady;

  /// No description provided for @gamesMafiaDayCount.
  ///
  /// In en, this message translates to:
  /// **'Ready: {count} of {needed} needed'**
  String gamesMafiaDayCount(int count, int needed);

  /// No description provided for @gamesMafiaPaperName.
  ///
  /// In en, this message translates to:
  /// **'The Morning Paper'**
  String get gamesMafiaPaperName;

  /// No description provided for @gamesMafiaPaperKilled.
  ///
  /// In en, this message translates to:
  /// **'{name} did not wake up'**
  String gamesMafiaPaperKilled(String name);

  /// No description provided for @gamesMafiaPaperYou.
  ///
  /// In en, this message translates to:
  /// **'You did not wake up'**
  String get gamesMafiaPaperYou;

  /// No description provided for @gamesMafiaPaperQuiet.
  ///
  /// In en, this message translates to:
  /// **'Everybody woke up'**
  String get gamesMafiaPaperQuiet;

  /// No description provided for @gamesMafiaPaperQuietWhy.
  ///
  /// In en, this message translates to:
  /// **'Nobody was killed. Why, the paper does not say.'**
  String get gamesMafiaPaperQuietWhy;

  /// No description provided for @gamesMafiaPaperFirst.
  ///
  /// In en, this message translates to:
  /// **'The mafia have met. From the next night on, nobody is safe.'**
  String get gamesMafiaPaperFirst;

  /// No description provided for @gamesMafiaVoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Who leaves the town?'**
  String get gamesMafiaVoteTitle;

  /// No description provided for @gamesMafiaVoteDetail.
  ///
  /// In en, this message translates to:
  /// **'The votes stay face down until the count.'**
  String get gamesMafiaVoteDetail;

  /// No description provided for @gamesMafiaVoteAgain.
  ///
  /// In en, this message translates to:
  /// **'A tie. Vote once more'**
  String get gamesMafiaVoteAgain;

  /// No description provided for @gamesMafiaVoteAmong.
  ///
  /// In en, this message translates to:
  /// **'Only between {names}. If it is a tie again, nobody leaves.'**
  String gamesMafiaVoteAmong(String names);

  /// No description provided for @gamesMafiaVoteNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody'**
  String get gamesMafiaVoteNobody;

  /// No description provided for @gamesMafiaVoteVoted.
  ///
  /// In en, this message translates to:
  /// **'Voted'**
  String get gamesMafiaVoteVoted;

  /// No description provided for @gamesMafiaVoteCount.
  ///
  /// In en, this message translates to:
  /// **'Voted: {count} of {all}'**
  String gamesMafiaVoteCount(int count, int all);

  /// No description provided for @gamesMafiaVerdictCounting.
  ///
  /// In en, this message translates to:
  /// **'Counting the votes'**
  String get gamesMafiaVerdictCounting;

  /// No description provided for @gamesMafiaVerdictOpen.
  ///
  /// In en, this message translates to:
  /// **'One ballot after another.'**
  String get gamesMafiaVerdictOpen;

  /// No description provided for @gamesMafiaVerdictOut.
  ///
  /// In en, this message translates to:
  /// **'{name} leaves the town'**
  String gamesMafiaVerdictOut(String name);

  /// No description provided for @gamesMafiaVerdictYou.
  ///
  /// In en, this message translates to:
  /// **'You leave the town'**
  String get gamesMafiaVerdictYou;

  /// No description provided for @gamesMafiaVerdictWord.
  ///
  /// In en, this message translates to:
  /// **'The last word is theirs. Let them speak.'**
  String get gamesMafiaVerdictWord;

  /// No description provided for @gamesMafiaVerdictYourWord.
  ///
  /// In en, this message translates to:
  /// **'The last word is yours. Say it before the candle burns down.'**
  String get gamesMafiaVerdictYourWord;

  /// No description provided for @gamesMafiaVerdictNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody leaves the town'**
  String get gamesMafiaVerdictNobody;

  /// No description provided for @gamesMafiaVerdictTie.
  ///
  /// In en, this message translates to:
  /// **'The votes are tied.'**
  String get gamesMafiaVerdictTie;

  /// No description provided for @gamesMafiaVerdictMost.
  ///
  /// In en, this message translates to:
  /// **'Most votes were for nobody to leave.'**
  String get gamesMafiaVerdictMost;

  /// No description provided for @gamesMafiaVerdictNone.
  ///
  /// In en, this message translates to:
  /// **'Nobody voted.'**
  String get gamesMafiaVerdictNone;

  /// No description provided for @gamesMafiaFallKilled.
  ///
  /// In en, this message translates to:
  /// **'Killed at night'**
  String get gamesMafiaFallKilled;

  /// No description provided for @gamesMafiaFallVotedOut.
  ///
  /// In en, this message translates to:
  /// **'Voted out'**
  String get gamesMafiaFallVotedOut;

  /// No description provided for @gamesMafiaFallLeft.
  ///
  /// In en, this message translates to:
  /// **'Left the game'**
  String get gamesMafiaFallLeft;

  /// No description provided for @gamesMafiaFallenYou.
  ///
  /// In en, this message translates to:
  /// **'You are out of the round. Watch and listen: the roles of the living stay secret until the end.'**
  String get gamesMafiaFallenYou;

  /// No description provided for @gamesMafiaHushNight.
  ///
  /// In en, this message translates to:
  /// **'Your microphone is off until morning.'**
  String get gamesMafiaHushNight;

  /// No description provided for @gamesMafiaHushFallen.
  ///
  /// In en, this message translates to:
  /// **'Your microphone stays off until the round is over.'**
  String get gamesMafiaHushFallen;

  /// No description provided for @gamesMafiaNotesWith.
  ///
  /// In en, this message translates to:
  /// **'With you: {names}'**
  String gamesMafiaNotesWith(String names);

  /// No description provided for @gamesMafiaNotesAlone.
  ///
  /// In en, this message translates to:
  /// **'You work alone.'**
  String get gamesMafiaNotesAlone;

  /// No description provided for @gamesMafiaNotesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No checks yet.'**
  String get gamesMafiaNotesEmpty;

  /// No description provided for @gamesMafiaNotesNotMafia.
  ///
  /// In en, this message translates to:
  /// **'Not mafia'**
  String get gamesMafiaNotesNotMafia;

  /// No description provided for @gamesMafiaNotesLastNight.
  ///
  /// In en, this message translates to:
  /// **'Last night: {name}. Tonight it has to be somebody else.'**
  String gamesMafiaNotesLastNight(String name);

  /// No description provided for @gamesMafiaEndTown.
  ///
  /// In en, this message translates to:
  /// **'The town wins'**
  String get gamesMafiaEndTown;

  /// No description provided for @gamesMafiaEndTownWhy.
  ///
  /// In en, this message translates to:
  /// **'No mafioso is left.'**
  String get gamesMafiaEndTownWhy;

  /// No description provided for @gamesMafiaEndHidden.
  ///
  /// In en, this message translates to:
  /// **'The mafia wins'**
  String get gamesMafiaEndHidden;

  /// No description provided for @gamesMafiaEndHiddenWhy.
  ///
  /// In en, this message translates to:
  /// **'They are as many as everybody else, and the town is theirs.'**
  String get gamesMafiaEndHiddenWhy;

  /// No description provided for @gamesMafiaEndNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody wins'**
  String get gamesMafiaEndNobody;

  /// No description provided for @gamesMafiaEndNobodyWhy.
  ///
  /// In en, this message translates to:
  /// **'Three nights and days in a row went by without a loss.'**
  String get gamesMafiaEndNobodyWhy;

  /// No description provided for @gamesMafiaEndRoles.
  ///
  /// In en, this message translates to:
  /// **'Who was who'**
  String get gamesMafiaEndRoles;

  /// No description provided for @gamesMafiaEndStory.
  ///
  /// In en, this message translates to:
  /// **'How it went'**
  String get gamesMafiaEndStory;

  /// No description provided for @gamesMafiaEndChecks.
  ///
  /// In en, this message translates to:
  /// **'Your notebook'**
  String get gamesMafiaEndChecks;

  /// No description provided for @gamesMafiaStoryMet.
  ///
  /// In en, this message translates to:
  /// **'The mafia met. Everybody woke up.'**
  String get gamesMafiaStoryMet;

  /// No description provided for @gamesMafiaStoryQuietNight.
  ///
  /// In en, this message translates to:
  /// **'Everybody woke up.'**
  String get gamesMafiaStoryQuietNight;

  /// No description provided for @gamesMafiaStoryQuietDay.
  ///
  /// In en, this message translates to:
  /// **'The town let everybody stay.'**
  String get gamesMafiaStoryQuietDay;

  /// No description provided for @gamesMafiaStoryKilled.
  ///
  /// In en, this message translates to:
  /// **'{name} did not wake up.'**
  String gamesMafiaStoryKilled(String name);

  /// No description provided for @gamesMafiaStoryVotedOut.
  ///
  /// In en, this message translates to:
  /// **'The town voted {name} out.'**
  String gamesMafiaStoryVotedOut(String name);

  /// No description provided for @gamesMafiaStoryLeft.
  ///
  /// In en, this message translates to:
  /// **'{name} left the game.'**
  String gamesMafiaStoryLeft(String name);

  /// No description provided for @gamesMafiaRevealCard.
  ///
  /// In en, this message translates to:
  /// **'Card of {name}'**
  String gamesMafiaRevealCard(String name);

  /// No description provided for @gamesMafiaRevealAsk.
  ///
  /// In en, this message translates to:
  /// **'Do you show your card?'**
  String get gamesMafiaRevealAsk;

  /// No description provided for @gamesMafiaRevealShow.
  ///
  /// In en, this message translates to:
  /// **'Show My Card'**
  String get gamesMafiaRevealShow;

  /// No description provided for @gamesMafiaRevealHide.
  ///
  /// In en, this message translates to:
  /// **'Keep It Hidden'**
  String get gamesMafiaRevealHide;

  /// No description provided for @gamesMafiaRevealSilence.
  ///
  /// In en, this message translates to:
  /// **'If you do not choose, it stays hidden.'**
  String get gamesMafiaRevealSilence;

  /// No description provided for @gamesMafiaRevealChoosing.
  ///
  /// In en, this message translates to:
  /// **'{name} decides whether to show the card.'**
  String gamesMafiaRevealChoosing(String name);

  /// No description provided for @gamesMafiaHushLeft.
  ///
  /// In en, this message translates to:
  /// **'You left the round. Your microphone stays off until it is over.'**
  String get gamesMafiaHushLeft;

  /// No description provided for @gamesWhoAnswerYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get gamesWhoAnswerYes;

  /// No description provided for @gamesWhoAnswerNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get gamesWhoAnswerNo;

  /// No description provided for @gamesWhoAnswerUnsure.
  ///
  /// In en, this message translates to:
  /// **'Can’t Say'**
  String get gamesWhoAnswerUnsure;

  /// No description provided for @gamesWhoAnswerYours.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get gamesWhoAnswerYours;

  /// No description provided for @gamesWhoReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get gamesWhoReady;

  /// No description provided for @gamesWhoReadyCount.
  ///
  /// In en, this message translates to:
  /// **'Ready: {count} of {all}'**
  String gamesWhoReadyCount(int count, int all);

  /// No description provided for @gamesWhoOthers.
  ///
  /// In en, this message translates to:
  /// **'The others'**
  String get gamesWhoOthers;

  /// No description provided for @gamesWhoRoster.
  ///
  /// In en, this message translates to:
  /// **'Who Is Who'**
  String get gamesWhoRoster;

  /// No description provided for @gamesWhoPlace.
  ///
  /// In en, this message translates to:
  /// **'Place {place}'**
  String gamesWhoPlace(int place);

  /// No description provided for @gamesWhoStreak.
  ///
  /// In en, this message translates to:
  /// **'{count} in a row'**
  String gamesWhoStreak(int count);

  /// No description provided for @gamesWhoGaveUp.
  ///
  /// In en, this message translates to:
  /// **'Gave up'**
  String get gamesWhoGaveUp;

  /// No description provided for @gamesWhoGiveUp.
  ///
  /// In en, this message translates to:
  /// **'Give Up'**
  String get gamesWhoGiveUp;

  /// No description provided for @gamesWhoGiveUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Give Up?'**
  String get gamesWhoGiveUpTitle;

  /// No description provided for @gamesWhoGiveUpMessage.
  ///
  /// In en, this message translates to:
  /// **'You will see your note and go on answering the others, but you get no place this round.'**
  String get gamesWhoGiveUpMessage;

  /// No description provided for @gamesWhoPass.
  ///
  /// In en, this message translates to:
  /// **'Pass'**
  String get gamesWhoPass;

  /// No description provided for @gamesWhoSharing.
  ///
  /// In en, this message translates to:
  /// **'You are sharing your screen, so the notes are folded. If you unfold one, everybody will see it.'**
  String get gamesWhoSharing;

  /// No description provided for @gamesWhoNoteOf.
  ///
  /// In en, this message translates to:
  /// **'Note of {name}'**
  String gamesWhoNoteOf(String name);

  /// No description provided for @gamesWhoNoteMine.
  ///
  /// In en, this message translates to:
  /// **'hidden from you'**
  String get gamesWhoNoteMine;

  /// No description provided for @gamesWhoNoteFolded.
  ///
  /// In en, this message translates to:
  /// **'folded'**
  String get gamesWhoNoteFolded;

  /// No description provided for @gamesWhoNoteMineWhy.
  ///
  /// In en, this message translates to:
  /// **'Everybody but you can read this note. Ask them about it.'**
  String get gamesWhoNoteMineWhy;

  /// No description provided for @gamesWhoNoteCovered.
  ///
  /// In en, this message translates to:
  /// **'You are watching, so the notes stay folded until the round is over. That way nobody gets a hint by accident.'**
  String get gamesWhoNoteCovered;

  /// No description provided for @gamesWhoPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Who is {name}?'**
  String gamesWhoPickTitle(String name);

  /// No description provided for @gamesWhoPickDetail.
  ///
  /// In en, this message translates to:
  /// **'Pick a character and stick the note on. Everybody will read it but {name}.'**
  String gamesWhoPickDetail(String name);

  /// No description provided for @gamesWhoPickSearch.
  ///
  /// In en, this message translates to:
  /// **'Find a character'**
  String get gamesWhoPickSearch;

  /// No description provided for @gamesWhoPickSurprise.
  ///
  /// In en, this message translates to:
  /// **'Surprise Me'**
  String get gamesWhoPickSurprise;

  /// No description provided for @gamesWhoPickIdeas.
  ///
  /// In en, this message translates to:
  /// **'Three ideas'**
  String get gamesWhoPickIdeas;

  /// No description provided for @gamesWhoPickNone.
  ///
  /// In en, this message translates to:
  /// **'No character by that name here.'**
  String get gamesWhoPickNone;

  /// No description provided for @gamesWhoPickWords.
  ///
  /// In en, this message translates to:
  /// **'Write “{text}”'**
  String gamesWhoPickWords(String text);

  /// No description provided for @gamesWhoPickWordsDetail.
  ///
  /// In en, this message translates to:
  /// **'Not on the list, in your own words'**
  String get gamesWhoPickWordsDetail;

  /// No description provided for @gamesWhoPickStick.
  ///
  /// In en, this message translates to:
  /// **'Stick It On'**
  String get gamesWhoPickStick;

  /// No description provided for @gamesWhoPickLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Cannot load the characters.'**
  String get gamesWhoPickLoadFailed;

  /// No description provided for @gamesWhoPickedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your note is on {name}'**
  String gamesWhoPickedTitle(String name);

  /// No description provided for @gamesWhoPickedDetail.
  ///
  /// In en, this message translates to:
  /// **'You can change it until everybody is ready. Somebody here is picking for you too.'**
  String get gamesWhoPickedDetail;

  /// No description provided for @gamesWhoPickedChange.
  ///
  /// In en, this message translates to:
  /// **'Pick Another'**
  String get gamesWhoPickedChange;

  /// No description provided for @gamesWhoWaitTitle.
  ///
  /// In en, this message translates to:
  /// **'The notes are being written'**
  String get gamesWhoWaitTitle;

  /// No description provided for @gamesWhoWaitDetail.
  ///
  /// In en, this message translates to:
  /// **'Every player picks a character for somebody else. The questions start when all the notes are on.'**
  String get gamesWhoWaitDetail;

  /// No description provided for @gamesWhoTurnMine.
  ///
  /// In en, this message translates to:
  /// **'Your turn: ask aloud'**
  String get gamesWhoTurnMine;

  /// No description provided for @gamesWhoTurnMineDetail.
  ///
  /// In en, this message translates to:
  /// **'Ask something they can answer with yes or no.'**
  String get gamesWhoTurnMineDetail;

  /// No description provided for @gamesWhoTurnYes.
  ///
  /// In en, this message translates to:
  /// **'They said yes. Ask on.'**
  String get gamesWhoTurnYes;

  /// No description provided for @gamesWhoTurnUnsure.
  ///
  /// In en, this message translates to:
  /// **'They cannot say. Ask something else.'**
  String get gamesWhoTurnUnsure;

  /// No description provided for @gamesWhoTurnOther.
  ///
  /// In en, this message translates to:
  /// **'{name} asks'**
  String gamesWhoTurnOther(String name);

  /// No description provided for @gamesWhoTurnListen.
  ///
  /// In en, this message translates to:
  /// **'Listen to the question, then answer.'**
  String get gamesWhoTurnListen;

  /// No description provided for @gamesWhoTurnAnswered.
  ///
  /// In en, this message translates to:
  /// **'You can change your answer until everybody has answered.'**
  String get gamesWhoTurnAnswered;

  /// No description provided for @gamesWhoTurnWatch.
  ///
  /// In en, this message translates to:
  /// **'The players answer.'**
  String get gamesWhoTurnWatch;

  /// No description provided for @gamesWhoGuessOpen.
  ///
  /// In en, this message translates to:
  /// **'I Know Who I Am'**
  String get gamesWhoGuessOpen;

  /// No description provided for @gamesWhoGuessTitle.
  ///
  /// In en, this message translates to:
  /// **'Who are you?'**
  String get gamesWhoGuessTitle;

  /// No description provided for @gamesWhoGuessDetail.
  ///
  /// In en, this message translates to:
  /// **'If you are wrong, the turn passes.'**
  String get gamesWhoGuessDetail;

  /// No description provided for @gamesWhoGuessSearch.
  ///
  /// In en, this message translates to:
  /// **'Your guess'**
  String get gamesWhoGuessSearch;

  /// No description provided for @gamesWhoGuessWords.
  ///
  /// In en, this message translates to:
  /// **'Say “{text}”'**
  String gamesWhoGuessWords(String text);

  /// No description provided for @gamesWhoGuessWordsDetail.
  ///
  /// In en, this message translates to:
  /// **'Not on the list, so the others will decide whether it counts.'**
  String get gamesWhoGuessWordsDetail;

  /// No description provided for @gamesWhoGuessKnown.
  ///
  /// In en, this message translates to:
  /// **'You will know at once whether it is right.'**
  String get gamesWhoGuessKnown;

  /// No description provided for @gamesWhoGuessSay.
  ///
  /// In en, this message translates to:
  /// **'That’s Me'**
  String get gamesWhoGuessSay;

  /// No description provided for @gamesWhoJudgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Does it count?'**
  String get gamesWhoJudgeTitle;

  /// No description provided for @gamesWhoJudgeDetail.
  ///
  /// In en, this message translates to:
  /// **'{name} put it in other words. Compare them with the note.'**
  String gamesWhoJudgeDetail(String name);

  /// No description provided for @gamesWhoJudgeWatch.
  ///
  /// In en, this message translates to:
  /// **'The players compare it with the note.'**
  String get gamesWhoJudgeWatch;

  /// No description provided for @gamesWhoJudgeMine.
  ///
  /// In en, this message translates to:
  /// **'The others decide'**
  String get gamesWhoJudgeMine;

  /// No description provided for @gamesWhoJudgeMineDetail.
  ///
  /// In en, this message translates to:
  /// **'They are voting on whether your words fit the note.'**
  String get gamesWhoJudgeMineDetail;

  /// No description provided for @gamesWhoJudgeYes.
  ///
  /// In en, this message translates to:
  /// **'It Counts'**
  String get gamesWhoJudgeYes;

  /// No description provided for @gamesWhoJudgeNo.
  ///
  /// In en, this message translates to:
  /// **'It Doesn’t'**
  String get gamesWhoJudgeNo;

  /// No description provided for @gamesWhoJudgeVoted.
  ///
  /// In en, this message translates to:
  /// **'Voted'**
  String get gamesWhoJudgeVoted;

  /// No description provided for @gamesWhoRevealSays.
  ///
  /// In en, this message translates to:
  /// **'I am {guess}'**
  String gamesWhoRevealSays(String guess);

  /// No description provided for @gamesWhoRevealRight.
  ///
  /// In en, this message translates to:
  /// **'{name} takes place {place}'**
  String gamesWhoRevealRight(String name, int place);

  /// No description provided for @gamesWhoRevealRightMine.
  ///
  /// In en, this message translates to:
  /// **'That is you. Your place: {place}'**
  String gamesWhoRevealRightMine(int place);

  /// No description provided for @gamesWhoRevealWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong guess: {name} goes on looking'**
  String gamesWhoRevealWrong(String name);

  /// No description provided for @gamesWhoRevealWrongMine.
  ///
  /// In en, this message translates to:
  /// **'That is not you. The turn passes.'**
  String get gamesWhoRevealWrongMine;

  /// No description provided for @gamesWhoRevealNo.
  ///
  /// In en, this message translates to:
  /// **'The answer to {name} is no'**
  String gamesWhoRevealNo(String name);

  /// No description provided for @gamesWhoRevealNoMine.
  ///
  /// In en, this message translates to:
  /// **'They said no. The turn passes.'**
  String get gamesWhoRevealNoMine;

  /// No description provided for @gamesWhoRevealGaveUp.
  ///
  /// In en, this message translates to:
  /// **'{name} gives up'**
  String gamesWhoRevealGaveUp(String name);

  /// No description provided for @gamesWhoRevealGaveUpMine.
  ///
  /// In en, this message translates to:
  /// **'So this is who you were'**
  String get gamesWhoRevealGaveUpMine;

  /// No description provided for @gamesWhoNotebookTitle.
  ///
  /// In en, this message translates to:
  /// **'My Notebook'**
  String get gamesWhoNotebookTitle;

  /// No description provided for @gamesWhoNotebookOnly.
  ///
  /// In en, this message translates to:
  /// **'Only you see it'**
  String get gamesWhoNotebookOnly;

  /// No description provided for @gamesWhoNotebookNow.
  ///
  /// In en, this message translates to:
  /// **'What are you asking?'**
  String get gamesWhoNotebookNow;

  /// No description provided for @gamesWhoNotebookUnnamed.
  ///
  /// In en, this message translates to:
  /// **'What did you ask?'**
  String get gamesWhoNotebookUnnamed;

  /// No description provided for @gamesWhoNotebookNot.
  ///
  /// In en, this message translates to:
  /// **'Not {guess}'**
  String gamesWhoNotebookNot(String guess);

  /// No description provided for @gamesWhoNotebookEmpty.
  ///
  /// In en, this message translates to:
  /// **'The answers to your questions will be kept here.'**
  String get gamesWhoNotebookEmpty;

  /// No description provided for @gamesWhoEndFirst.
  ///
  /// In en, this message translates to:
  /// **'{name} guessed first'**
  String gamesWhoEndFirst(String name);

  /// No description provided for @gamesWhoEndFirstMine.
  ///
  /// In en, this message translates to:
  /// **'You guessed first'**
  String get gamesWhoEndFirstMine;

  /// No description provided for @gamesWhoEndNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody guessed'**
  String get gamesWhoEndNobody;

  /// No description provided for @gamesWhoEndYou.
  ///
  /// In en, this message translates to:
  /// **'Your note said: {name}.'**
  String gamesWhoEndYou(String name);

  /// No description provided for @gamesWhoEndNotGuessed.
  ///
  /// In en, this message translates to:
  /// **'Did not guess'**
  String get gamesWhoEndNotGuessed;

  /// No description provided for @gamesWhoSharingPick.
  ///
  /// In en, this message translates to:
  /// **'You are sharing your screen, so {name} can see what you pick.'**
  String gamesWhoSharingPick(String name);

  /// No description provided for @gamesWhoQuestions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} question} other{{count} questions}}'**
  String gamesWhoQuestions(int count);

  /// No description provided for @gamesWhoLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} question left.} other{{count} questions left.}}'**
  String gamesWhoLeft(int count);

  /// No description provided for @gamesWhoEndAfter.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{After {count} question} other{After {count} questions}}'**
  String gamesWhoEndAfter(int count);

  /// No description provided for @gamesWhoPickFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} match} other{{count} matches}}'**
  String gamesWhoPickFound(int count);

  /// No description provided for @gamesLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave the Game?'**
  String get gamesLeaveTitle;

  /// No description provided for @gamesLeaveMessage.
  ///
  /// In en, this message translates to:
  /// **'You cannot come back into this round.'**
  String get gamesLeaveMessage;

  /// No description provided for @gamesRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String gamesRemoveTitle(String name);

  /// No description provided for @gamesRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'They cannot come back into this round.'**
  String get gamesRemoveMessage;

  /// No description provided for @gamesRemoveAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get gamesRemoveAction;

  /// No description provided for @gamesLobbyStanding.
  ///
  /// In en, this message translates to:
  /// **'Not at the table yet: {names}'**
  String gamesLobbyStanding(String names);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'ja',
    'pt',
    'ru',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'ja':
      return AppLocalizationsJa();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
