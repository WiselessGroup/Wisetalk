# Changelog

The native app. Each release section becomes the notes of its release on
GitHub.

## 2.3.0

- A call with more people than the stage can show has pages now, instead of
  tiles too small to tell who is who. Whoever speaks, raises a hand or shares a
  screen comes to the first page, and the videos on other pages are not
  received.
- Linux and Windows: several videos at once share one beat of 30 frames a second,
  where each of them used to have the whole window drawn again. Two cameras
  already cost the processor noticeably less.
- Your own shared screen is a card that says so. Click it to see the picture. An
  app that is hidden no longer draws your camera and your screen for nobody.
- A screen shared for “Video and Games” goes out in 1080p at most, also from a
  1440p or 4K monitor. That is easier on your computer and on everybody who
  watches. “Text” keeps every pixel, as before.
- Wisetalk starts right into your channels. With the server out of reach it says
  that you are offline and keeps trying, where it used to show the sign-in
  screen after a while.
- Chats open at their newest messages and load older ones as you scroll up. With
  a server older than 2.3.0 they come all at once, as before.
- Selected text in a chat stays selected when a new message comes.
- A chat picture that did not load is tried again after a lost connection, or
  when you tap it. So is a chat that did not load.
- The unread count of a chat that was erased while you were offline goes away as
  soon as you are back.
- The first message in a chat that has been quiet for hours, and a large
  picture, no longer freeze the window for a moment.
- The menu of a person opens at once for moderators too.
- Volume sliders move smoothly, and the last setting is saved even if you quit
  right after.
- When the server for calls restarts during a call, what you turn off at that
  moment stays off. Before, a microphone or a camera turned off while Wisetalk
  was reconnecting could come back on by itself, and your own camera could show
  twice. Leaving the call at that moment now closes them too.
- A microphone that is gone, because the right to speak was taken away or it did
  not come back after a reconnect, shows as off. Before, the button said that it
  was on.
- Linux: after a long call Wisetalk gives its memory back to the system. On
  every system it does less between calls.
- Avatars are fetched once and kept, also between starts.
- Games: searching for a character in Who Am I keeps up with your typing, and the
  candle and Howly cost less battery.
- Windows: when another program holds the file with your keys, or Windows cannot
  open it yet, Wisetalk says so and lets you try again. It used to make new keys
  over the old.
- Android: the download is smaller, because it is for ARM processors alone.
  Nearly every phone has one. A device with only x86_64, mostly an emulator,
  cannot install this version and stays on 2.2.0, which goes on offering the
  update.
- Linux and Windows: smaller downloads too.

## 2.2.0

- The window is no longer drawn anew each time somebody starts or stops
  talking, so a call takes less of the processor.
- Messages that were deleted or cleared while you were offline no longer stay on
  your screen, and neither do their pictures.
- While a chat was loading, a deleted message could come back and a new one
  could show twice. Now neither happens.

## 2.1.0

- Nicknames Instead of Names in Settings shows you people by their login name
  everywhere: in the channel list, calls, chats and games. Only you see it, and
  it follows you to every device. This needs a server newer than 2.0.0.
- In Spy nobody can be accused before everybody has given a hint, so the spy has
  time to listen. The spy can still name the word at any time.

## 2.0.0

- Games in a call: Spy, Mafia and Who Am I. Howly the owl hosts them, so
  everybody can play. Whoever manages a channel starts one from the channel's
  menu; people who come in later watch and see no secrets. This needs a server
  from version 2.0.0 on, where an admin has switched the games on. On a Mac or
  a phone without headphones, others may hear Howly through your microphone.
- Stream Sound in the channel's menu plays the sound of one program, or of
  everything but Wisetalk, into the call without a picture. On Linux and
  Windows it goes out in stereo. On a Mac it is mono and travels with your
  microphone. Everybody has a volume of their own for it. It is for those who
  manage the channel.
- Push to Talk: choose a key in Settings and speak while you hold it, also over
  other windows. On a phone, hold the microphone button. On GNOME with Wayland,
  pressing another key while you talk closes the microphone.
- Voice Processing on Linux and Windows takes away the sound of a keyboard and
  of a noisy room, on your own computer. Voice Isolation, a new choice next to
  it, also holds back people nearby while you are silent. It cannot remove
  somebody who talks right next to you as loudly as you do.
- Windows: a call no longer makes games and other programs quieter. “System
  default” is now the default device of Windows, for the output and for the
  microphone, and a call follows it when it changes. If you use a separate
  device for communication, choose it in Settings.
- Windows: a newer echo canceller, the one other systems already had.
- Sharing a screen with its sound no longer turns off the echo cancellation of
  your microphone.
- New icons everywhere, from our own set, and a redrawn logo.
- Android, and copies that do not update themselves: whoever tries a
  prerelease is offered the finished version once it is out.
- When the system's password storage is locked or not running, Wisetalk says
  so and lets you try again. It used to take it for an empty one and make new
  device keys over the old, which others saw as a changed key.
- When everybody in a call lost the connection at once, as during an update of
  the server, the call could stay on “Waiting for the call key…”, for newcomers
  too. Now it recovers by itself within seconds.
- Signing out with the server out of reach and the password storage locked only
  looked done, and the next start signed you in again. Now Wisetalk says that
  you are still signed in and lets you try again.
- Android: Speakerphone in Settings, in place of a list of outputs that was
  always empty. When it is off, calls play in the earpiece. A connected headset
  keeps the sound either way.
- Settings › About has the licences of the libraries Wisetalk is made of. The
  AppImage, the Windows folder and the disk image have the same in
  `LICENCES.txt`. The libraries inside the updater are not listed yet.
- Calls run on newer LiveKit and WebRTC libraries, with fixes for reconnecting
  after the network drops.

## 1.0.0

- Every message in a chat has a menu: reply with a quote, copy the text, open
  or copy a link, save the picture, delete. It opens with the right button,
  a long press, Shift+F10 or the menu key, and from the ⋯ next to the
  message. On a phone this is also how you delete your own messages, which
  had no way to do it before.
- People and videos in the call have the same menu as in the channel list.
- Copy Channel Link in a channel's menu: an address that keeps working after
  the channel is renamed or moved (needs a server newer than 1.12.1).
- Open in Client on a server's page brings you into the channel you were in
  there, with the microphone off (needs a server newer than 1.12.1).
- A link that leads to another channel or another server asks before it takes
  you out of the call you are in.
- Invite with Options in a channel's menu, for moderators: a link that works
  until a time you choose, up to 30 days ahead, and may let guests use the
  camera and share their screen. The web client lists a channel's invites and
  revokes them (needs a server newer than 1.12.1).
- Linux on Wayland: the system asks what to share every time, and a single
  window can be shared as well as a whole screen, with sound if you want it.
  This needs GStreamer's PipeWire plugin (`pipewire-gstreamer` on Fedora,
  `gstreamer1.0-pipewire` on Debian and Ubuntu), which most desktops have
  already. Without it Wisetalk shares one whole screen, as before.
- Linux: stopping a share from the desktop's own button, or closing the
  shared window, ends it in the call too.
- macOS 13 and newer: a screen share can carry its sound, without the call in
  it. A shared window brings its own app's sound, a screen everything you
  hear.
- Closing the window on the desktop no longer hangs up: Wisetalk stays in
  the tray (the menu bar on a Mac) with the call and notifications going on.
  Quit from the icon's menu or from Settings, where this can be turned off.
  GNOME shows no tray icons without an extension; there, open Wisetalk again
  from the app grid.
- Someone's screen share fits in a small window over your other apps: the
  button next to full screen on the share. The button in the window, a
  double click or Esc bring the whole of Wisetalk back. On Wayland no app may
  put itself on top: right-click the title bar and choose Always on Top.
- While one video fills the screen or the small window, the others are no
  longer received.
- A minimized or hidden window no longer receives other people's video.
- Linux on Wayland: shortcuts for the microphone and Away can work from any
  app during a call. Set them up in Settings, Shortcuts in Any App; your
  desktop asks which keys to give them. Needs GNOME 48 or KDE Plasma 5.27,
  or newer.
- Settings can test your devices before a call: how loud your microphone is,
  five seconds recorded and played back on the output you chose, a test
  sound and a preview of your camera. Nothing of it leaves your device.
- Raise your hand in a call: the button next to Away, or the menu on your own
  name. Raised hands show next to names and on videos, the first to go up on
  top, and one soft hoot tells the others. Those who may moderate the channel
  lower anyone's hand from that person's menu (needs a server newer than
  1.12.1).
- Moderators can move someone to another channel: Move to… in that person's
  menu. You see who moved you, and your microphone stays as it was; the
  camera and a shared screen stop. It takes the right to moderate both
  channels (needs a server newer than 1.12.1).
- Accounts Only now says whom it lets in: everyone with an account, guests
  from your sign-in provider too. It used to say "No guests". To keep them
  out of a channel, use Whitelist Only.
- Kicking a guest without an account asks first and says what comes with it:
  for a day nobody from their address can come in as a guest, and only an
  admin can lift that early.
- When a moderator mutes or unmutes you, Wisetalk says who it was (needs a
  server newer than 1.12.1). In a channel where you may only listen it says
  that, and no longer that your microphone is unavailable.
- The heading of a chat names its channel.
- A notification of a message goes away once the message is deleted or its
  chat is read.
- Linux: calls work without NetworkManager, with systemd-networkd for
  example. Before, joining ended in "Cannot connect to voice".
- A microphone you turned off stays off when you go to another channel, until
  you turn it on yourself, and Away goes along to the next channel too.
  Before, the microphone came back on in the new channel. After a restart of
  the app it starts on, as before.
- Several people can use the same server from one computer or phone, each
  with their own account. Before, whoever signed in second stayed at
  "Connecting…" for good.
- When you are in a call on another device, the question before joining here
  names the two channels the right way round.
- The Tab key goes through the channel list, the call and the chat one after
  another, brings a message out of sight into view and marks the video it is
  on. Menus, dialogs and messages have the colors of the rest of the app, and
  orange words in the light theme are easier to read. So are the red buttons
  in questions and the call buttons that are on or off.

## 0.10.0

- Sharing a screen as Video and Games now really sends 30 frames a second
  at up to 5 Mbit/s. Before, every share was held to 15 frames and
  2.5 Mbit/s whatever you chose, and a game looked like a slideshow. When
  the connection or the processor can't keep up, the picture gets less
  sharp and stays smooth.
- The share dialog opens on what you chose last time.
- A server with several ways to sign in shows a button for each. Settings
  list the sign-in methods of your account; they are managed in the web
  client.
- When your sign-in provider signs you out, Wisetalk says so and opens the
  sign-in screen. Before, it said you were banned.
- A server's address can carry a path, such as example.com/talk.

## 0.9.0

- A VPN switched on or off, or a new network, no longer leaves Wisetalk
  stuck: it notices a dead connection in under a minute, or at once
  when the system reports the change, and reconnects by itself. A call
  cut off this way picks up again in the same channel, with the
  microphone as it was.
- Full screen for a camera or a screen share: the button on the video, or
  a double click. Esc, a double click or the button come back. On phones
  a screen share turns sideways.
- Android: leaving Wisetalk while someone shares a screen in the call
  keeps that screen in a small window over other apps.
- Android: a call goes on in the background for those who only listen,
  without the microphone permission. A camera turns off while Wisetalk is
  out of sight and back on when you return.

## 0.8.0

- Linux: a screen share can carry its sound again, without the call in
  it. Wisetalk mixes what every other app plays and shares that, so the
  people watching no longer hear themselves. Works with PipeWire and
  PulseAudio; what you hear yourself doesn't change.
- macOS: the icon follows the theme, a dark tile in dark mode and a light
  one in light mode. On macOS 26 everywhere; on earlier versions in the
  Dock while Wisetalk runs.
- Icons follow the system on other platforms too: a macOS-style tile on
  Linux that icon themes can replace, and on Android a dark background in
  the dark theme and a one-colour owl for themed icons.
- Builds of the app take less time on GitHub, so releases come out
  sooner.

## 0.7.0

- Releases now come from [GitHub](https://github.com/WiselessGroup/Wisetalk/releases),
  all platforms at once, and the app updates itself from there. Versions
  before 0.7.0 looked elsewhere and don't see it: install 0.7.0 once from
  the release page, and updates come by themselves after that.
- Windows: updates can now be downloaded. Earlier releases announced a new
  version without publishing its update package, so the app could never
  fetch it.
- Linux under Wayland: watching video costs much less. For every frame GTK
  filled and uploaded a window-sized picture only to have the frame cover
  it, which took a third of a core at 1440p; the window's main thread now
  takes about a tenth. Decoding is still done by the processor, so a full
  screen share at 1080p is not free yet.
- Linux: Gear Lever finds new versions of the AppImage on its own. The
  app's own "Restart to Update" works as before, and the two get along.

## 0.6.0

- Channels and spaces show their icons, as on the web: an emoji, or a
  picture the admins uploaded, in the sidebar, in the call row on
  phones and in the call title on the desktop. Icons are still set in
  the web client.
- Guests get a passport: after the first guest sign-in on a server the
  app keeps a token for it and shows it next time, so a guest the
  server has seen and never kicked is not held back by the sign-in
  limits of a shared address. The passport outlives signing out and
  goes when the server is forgotten (needs a 1.9 server).
- Linux under Wayland: a minimized Wisetalk window no longer keeps
  drawing video and animations. GNOME does not tell the window it is
  minimized, so the app now notices that the compositor stopped
  showing its frames and pauses drawing until the window is back.
- Android: summons arrive while Wisetalk is closed, with nothing else to
  install. Stay Connected (on for accounts, in Settings) keeps one quiet
  connection to the server with a silent notification, even after the
  app is swiped away or the phone restarts. In the background the
  connection carries only summons, and the server pings it every three
  minutes so the radio can sleep; opening Wisetalk brings everything
  back at once. Wisetalk asks once to be left out of battery
  optimization, and Settings links to the steps for phones that put
  apps to sleep anyway (needs a 1.9 server; older ones keep the full
  connection).
- UnifiedPush and ntfy are gone: the push app from 0.5.0 is no longer
  needed and can be uninstalled. Wisetalk takes its old push address
  back from the server on the first start.
- Summons show as a notification while you are not looking at Wisetalk
  on every system, named after the channel even when the app was
  started in the background.

## 0.5.0

- Keyboard shortcuts work while another app is in front, as long as
  you are in a call: Windows, macOS and X11. Under Wayland they work
  in Wisetalk's window only, and Settings says so.
- The shortcut tick sounds the moment you press, not after the
  microphone has switched.
- Devices that filter their own input (Macs, Android phones with
  hardware echo cancellation and noise suppression) are left to it:
  Voice Processing disappears from their Settings, and their
  microphone stays mono. Everywhere else your choice stands.
- Wisetalk remembers the device keys of the people in your calls.
  Someone you know joining from a new device is a toast; a known device
  with another key gets a quiet key mark next to the person for the
  rest of the call. Nothing to confirm. Devices not seen for 4 hours (a
  week on servers with guests) are forgotten. A new device on your own
  account gets a toast of its own.
- Less work in a call: the media library no longer polls statistics
  for every track every two seconds.
- Wisetalk speaks eight languages: English, Russian, Traditional Chinese,
  Japanese, Brazilian Portuguese, German, French and Spanish. It follows
  the system, and Settings › Language picks another one, which then
  stays and switches the app at once. Notifications, the call
  notification on Android and the page after signing in in the browser
  speak it too.
- What the server says when something doesn't work, and why you left a
  channel, show in your language too (with a server from 1.8).
- Linux: when an AppImage manager such as Gear Lever made Wisetalk's menu
  entry before the app updated itself, Wisetalk now mends that entry
  instead of adding a hidden one of its own. GNOME can pin the window to
  the dock again, and wisetalk: links open through the same entry.
- When someone in your call steps away, a sleepy owl hoots twice, low and
  slow; when they come back, one short bright hoot. Only the others hear
  it, and Join and Leave Sounds turns it off with the rest.
- Linux, Windows and macOS: the owl and the shortcut ticks play on the
  output picked in Settings, with the voices, not on the system's default
  one.
- Android: summons reach your phone even when Wisetalk is closed, without
  Google. Install the ntfy app and set your community's ntfy server as its
  default; Settings › While Wisetalk Is Closed shows whether it works.
- Android: a screen share carries the phone's sound too, games, videos
  and music, everything it plays but Wisetalk, so nobody hears the call
  twice. Share Sound turns it off before sharing. With your microphone
  off the sound still goes, alone, and the others see the microphone
  off. Android still shows the microphone in use then: Wisetalk keeps
  it open and drops your voice before anything leaves the phone. Apps
  that forbid recording, some streaming ones, stay silent.

## 0.4.0

- Away, next to the microphone in a call: one press turns your microphone
  and everyone's sound off, and the owl stays quiet. Press it again to hear
  everyone, with the microphone back as it was. On servers from 1.7.0
  others see a crossed-out headset next to your name.
- Keyboard shortcuts while Wisetalk's window is in front: Ctrl+Shift+M
  turns the microphone on and off, Ctrl+Shift+A steps away (⌘ on a Mac).
  Change them in Settings › Shortcuts; a short tick says what happened.
- Signal bars next to "End-to-end encrypted" show how good your connection
  is; point at them or tap them for ping, loss, jitter and what your
  microphone sends. Settings › Show Ping and Loss keeps the numbers there.
  Someone else's bars show next to their name when their connection is
  poor or lost.
- On a phone, Settings, channel and space settings, creating, Summon and
  adding a server open full screen, with Cancel and Save at the top, and
  ask before throwing changes away. Sharing a screen rises from the bottom.
- Stereo channels: with voice processing off, Linux and Windows send your
  microphone in stereo, and everyone's stereo now plays as stereo.
- Windows: a shared window brings its app's sound along, a shared screen
  everything you hear except the call. Share Sound turns it off.
- Linux: notifications show whenever Wisetalk is in the background or
  minimized, and clicking one brings its window forward.

## 0.3.2

- Linux: installed with Gear Lever or AppImageLauncher, Wisetalk shows up
  as one app with one icon, running or not, and the manager's entry opens
  links from a server's page. After updating, use Gear Lever's Reload
  Metadata once.

## 0.3.1

- Crash reports, off until you turn them on in Settings › Privacy. They
  say what broke and where in the code, never your messages, names, keys
  or servers.
- Linux: installed with Gear Lever or AppImageLauncher, Wisetalk no longer
  adds a second icon to the app menu; links from a server's page still
  open it.

## 0.3.0

The app catches up with the web client.

- Settings, behind the gear: your picture, which microphone, camera and
  speakers to use, voice processing, join and leave sounds, whether others
  may summon you, and which notifications this device shows.
- An owl hoots when someone comes into or leaves your call.
- Right-click a person, a channel or a space (or long-press on a phone):
  how loud someone is for you, Mute for Me, invite links, chat, and for
  moderators and admins muting, kicking, bans, owners, channel and space
  settings.
- Summon friends and copy invite links from the call's title row.
- Admins create channels and spaces with the + button, and reorder them by
  dragging the handle or with Move Up and Move Down.
- Spaces fold, and channels inside a space sit a step in.
- Check for Updates in the ⋯ menu.

Whitelists, permissions per role and channel icons are still set in the
web client.

## 0.2.0

Wisetalk for Windows and for Macs with Apple silicon.

- Windows gets an installer that keeps the app up to date, like the Linux
  one. Links from a server's web page (Add to Client, Open in Client) open
  the app, and a second start brings the open window forward.
- macOS gets a disk image: drag Wisetalk to Applications. It asks for the
  microphone and camera when a call needs them.
- New owl icons on Windows and macOS.

Known limits: neither is signed by a paid certificate yet. The first time,
Windows SmartScreen asks for "More info", then "Run anyway", and macOS
opens the app only from System Settings › Privacy & Security › Open
Anyway.

## 0.1.0

The first Wisetalk app, for Linux and Android.

- Sign in to any Wisetalk server with your account or as a guest. The app
  remembers your servers, so switching between communities is one click.
- Voice, video and screen sharing, end-to-end encrypted, in the same calls
  as the browser.
- Channel chats with pictures, also end-to-end encrypted. Paste a picture
  with Ctrl+V.
- Summons and new messages show up as notifications while the app is in
  the background.
- On Android, calls keep going in the background with an ongoing
  notification, and you can share the entire screen or one app. Phones get
  a one-column layout: the channel list folds into a row during a call.
- On Linux the app updates itself: it downloads the new version in the
  background, then "Restart to Update" switches to it. On Android it tells
  you when a new version is out.

Known limits: on Wayland, screen sharing shows a whole screen without
sound, and asks which screen only once per launch. System notifications
don't show up on every desktop yet.
