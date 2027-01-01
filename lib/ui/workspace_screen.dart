// Signed in: the channel list in a floating sidebar, the call beside it.
// The same layout as the web client, without settings yet.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wiseless_icons/wiseless_icons.dart';

import '../data/address.dart';
import '../data/api.dart';
import '../data/chat.dart';
import '../data/connection.dart';
import '../data/game_table.dart';
import '../data/gateway.dart';
import '../data/links.dart';
import '../data/notifications.dart';
import '../data/preferences.dart';
import '../data/protocol.dart';
import '../data/secrets.dart';
import '../data/servers.dart';
import '../data/session.dart';
import '../data/stay_connected.dart';
import '../data/summons.dart';
import '../data/updates.dart';
import '../data/voice.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import 'call_shortcuts.dart';
import 'call_stage.dart';
import 'chat_panel.dart';
import 'connection_status.dart';
import 'games/words.dart';
import 'manage.dart';
import 'secrets_unavailable_screen.dart';
import 'settings_dialog.dart';
import 'settings_sheet.dart';
import 'common.dart';
import 'menus.dart';

class WorkspaceScreen extends ConsumerWidget {
  const WorkspaceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final state = ref.watch(connectionProvider);
    if (state.error is SecretsUnavailable) {
      return const SecretsUnavailableScreen();
    }
    // While a new connection starts, or when it failed, the previous value
    // is the old one, already closed: never show that.
    final connection = state.isLoading || state.hasError ? null : state.value;
    final session = ref.watch(sessionProvider).value;
    if (connection == null || session == null) {
      return Scaffold(backgroundColor: palette.window);
    }
    // A new connection gets a new state, listening to it from the start.
    return _Workspace(
      key: ObjectKey(connection),
      connection: connection,
      session: session,
    );
  }
}

/// What to ask before joining [here] ends our call in [there], both ids.
@visibleForTesting
String takeOverQuestion(
  AppLocalizations texts,
  Gateway gateway, {
  required String here,
  required String there,
}) {
  final hereName = gateway.channel(here)?.channel.name;
  final thereName = gateway.channel(there)?.channel.name;
  if (hereName == null || thereName == null) return texts.takeOverElsewhere;
  return here == there
      ? texts.takeOverSameChannel(hereName)
      : texts.takeOverOtherChannel(thereName, hereName);
}

bool _askingAboutLink = false;

/// Whether to leave the call in [channel] for where a link leads. Any page can
/// open such links, so no is the answer to one that comes during the question.
Future<bool> mayLeaveForLink(
  BuildContext context,
  Gateway gateway,
  String channel,
) async {
  if (_askingAboutLink) return false;
  _askingAboutLink = true;
  final texts = AppLocalizations.of(context);
  try {
    return await confirm(
      context,
      title: texts.linkLeaveTitle,
      message: texts.linkLeaveMessage(
        gateway.channel(channel)?.channel.name ?? texts.channelSomeChannel,
      ),
      action: texts.callLeave,
    );
  } finally {
    _askingAboutLink = false;
  }
}

/// In a call, its channel and the one of the open chat as far as they are
/// listed, by id.
typedef _Layout = ({bool inCall, String? call, String? chat});

class _Workspace extends ConsumerStatefulWidget {
  const _Workspace({
    super.key,
    required this.connection,
    required this.session,
  });

  final Connection connection;
  final Session session;

  @override
  ConsumerState<_Workspace> createState() => _WorkspaceState();
}

class _WorkspaceState extends ConsumerState<_Workspace> {
  Gateway get _gateway => widget.connection.gateway;
  Voice get _voice => widget.connection.voice;
  Chats get _chats => widget.connection.chats;
  GameTable get _table => widget.connection.table;
  Preferences get _preferences => ref.read(preferencesProvider);
  late final _connection = Listenable.merge([_gateway, _voice, _chats]);
  late final _manager = Manager(
    gateway: _gateway,
    voice: _voice,
    chats: _chats,
    table: _table,
    preferences: _preferences,
    toast: _toast,
    openSettings: _openSettings,
  );

  /// Names of those we summoned, for the answer.
  final Map<String, String> _summoned = {};

  /// A channel to join once the connection is up: a summons tapped before.
  String? _joinOnReady;
  String? _shownError;

  /// The channel a link leads to, until we are in.
  String? _arriving;

  /// The call whose chat we have asked the key of.
  String? _prepared;

  /// Phones in a call: the channel list, folded into one row until opened.
  bool _listOpen = false;
  String? _lastChannel;
  String? _lastChat;

  /// What the window is laid out by; its parts follow the rest themselves.
  late _Layout _layout;

  final List<StreamSubscription<Object?>> _subscriptions = [];
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _read);
    _voice.addListener(_voiceChanged);
    _chats.addListener(_chatsChanged);
    _layout = _layoutNow();
    _connection.addListener(_layOut);
    final notifications = ref.read(notificationsProvider);
    unawaited(_prepareNotifications(notifications));
    _subscriptions.addAll([
      _chats.incoming.listen(_message),
      _gateway.events.listen(_event),
      notifications.clicks.listen(_clicked),
      if (_voice.trust case final trust?) trust.notices.listen(_toast),
    ]);
    // A link followed while connected, or before signing in here.
    ref.listenManual(pendingChannelProvider, (_, link) {
      if (link != null) unawaited(Future(_followLink));
    });
    unawaited(Future(_followLink));
    if (_gateway.status == GatewayStatus.ready) {
      unawaited(_manager.loadAccounts());
    }
  }

  /// Joins the channel a wisetalk: link leads into, the microphone off, once
  /// this is its server and the channel list is here.
  Future<void> _followLink() async {
    if (!mounted || _gateway.status != GatewayStatus.ready) return;
    final link = ref.read(pendingChannelProvider);
    if (link == null || link.server != widget.session.server.origin) return;
    ref.read(pendingChannelProvider.notifier).set(null);
    if (_voice.channel == link.channel) return;
    final listed = _gateway.channel(link.channel);
    if (link.invite == null && (listed == null || listed.locked)) {
      _toast(_texts.channelNotOpen);
      return;
    }
    final here = _voice.channel;
    if (here != null) {
      final sure = await mayLeaveForLink(context, _gateway, here);
      if (!sure || !mounted || _gateway.status != GatewayStatus.ready) return;
    }
    // The list may not show the channel until the invitation lets us in. Into
    // one that is open anyway it may bring a guest the camera.
    _voice.join(link.channel, muted: true, invite: link.invite);
    _arriving = link.channel;
  }

  /// Then follows the tap that started Wisetalk, or a summons to this
  /// server tapped while another one was open.
  Future<void> _prepareNotifications(Notifications notifications) async {
    await notifications.prepare();
    final waiting = notifications.takeWaiting();
    if (waiting != null && mounted) _clicked(waiting);
    // Android, Stay Connected: once, why the battery matters, after the
    // system asked about notifications.
    final stay = ref.read(stayConnectedProvider);
    if (stay != null && mounted) {
      await stay.offerBatteryExemption(context);
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _voice.removeListener(_voiceChanged);
    _chats.removeListener(_chatsChanged);
    _connection.removeListener(_layOut);
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }

  AppLocalizations get _texts => AppLocalizations.of(context);

  String _channelName(String id) =>
      _gateway.channel(id)?.channel.name ?? _texts.channelSomeChannel;

  /// Someone else wrote in a chat we follow (ours, or the call's) while
  /// Wisetalk is in the background.
  void _message(ChatMessage message) {
    final me = widget.session.me;
    final ours = message.author == null
        ? me.isGuest && message.authorName == me.displayName
        : message.author == me.id;
    final followed =
        message.channel == _voice.channel ||
        _chats.opened.contains(message.channel);
    if (ours || !followed || appInFront) return;
    if (!ref.read(preferencesProvider).notifyMessages) return;
    final text = message.text;
    final texts = _texts;
    unawaited(
      ref
          .read(notificationsProvider)
          .show(
            title: texts.workspaceMessageTitle(
              _gateway.nameOf(message.author, message.authorName),
              _channelName(message.channel),
            ),
            body: text == null
                ? texts.workspaceMessageEncrypted
                : text.isNotEmpty
                ? text
                : texts.workspaceMessagePicture,
            target: ChatTarget(message.channel),
            message: message.id,
          ),
    );
  }

  void _event(GatewayEvent event) {
    if (!mounted) return;
    if (event.type == 'ready') {
      unawaited(_manager.loadAccounts());
      final channel = _joinOnReady;
      _joinOnReady = null;
      if (channel != null) _voice.join(channel);
      _followLink();
    }
    if (event.type case 'chat_deleted' || 'chat_cleared') {
      final data = event.data as Map<String, dynamic>;
      final channel = data['channel'] as String;
      _takeBack(channel, message: data['message'] as String?);
      return;
    }
    final texts = _texts;
    if (event.type == 'summon_sent') {
      final data = event.data as Map<String, dynamic>;
      final pushed = (data['pushed'] as int? ?? 0) > 0;
      final answer = switch (_summoned[data['account']]) {
        final name? when pushed => texts.summonPushed(name),
        final name? => texts.summonNotPushed(name),
        null when pushed => texts.summonPushedSomeone,
        null => texts.summonNotPushedSomeone,
      };
      _toast(answer);
      return;
    }
    if (event.type == 'role_changed') {
      final now = switch (_gateway.role) {
        'owner' => texts.workspaceRoleChangedOwner,
        'admin' => texts.workspaceRoleChangedAdmin,
        'moderator' => texts.workspaceRoleChangedModerator,
        'member' => texts.workspaceRoleChangedMember,
        _ => texts.workspaceRoleChangedGuest,
      };
      _toast(now);
      return;
    }
    if (event.type != 'summoned') return;
    final data = event.data as Map<String, dynamic>;
    final channel = data['channel'] as String;
    final from = data['from'] as String;
    final text = texts.summonReceived(
      from,
      summonedChannelName(data, _gateway, texts.channelSomeChannel),
    );
    // The system notification while nobody looks comes from
    // lib/data/summons.dart, also without a window.
    toastOver(
      context,
      text,
      duration: const Duration(seconds: 10),
      action: SnackBarAction(
        label: texts.channelJoin,
        onPressed: () => _voice.join(channel),
      ),
    );
  }

  void _takeBack(String channel, {String? message}) => unawaited(
    ref.read(notificationsProvider).takeBack(channel, message: message),
  );

  /// What has been read needs no notification.
  void _read() {
    final open = _chats.open;
    if (open != null && appInFront) _takeBack(open);
  }

  void _clicked(NotificationTarget target) {
    switch (target) {
      case ChatTarget(:final channel):
        unawaited(_chats.show(channel));
      case SummonTarget(:final channel, :final server):
        final here = widget.session.server.origin;
        if (server != null && server != here) {
          _switchServer(server, target);
        } else if (_gateway.status == GatewayStatus.ready) {
          _voice.join(channel);
        } else {
          _joinOnReady = channel;
        }
    }
  }

  /// A summons from another server signed in here: over there, where its
  /// workspace takes [target] up once connected.
  void _switchServer(Uri server, NotificationTarget target) {
    final known = ref.read(serversProvider).value?.list ?? const [];
    if (!known.any((s) => s.origin == server)) return;
    ref.read(notificationsProvider).wait(target);
    final servers = ref.read(serversProvider.notifier);
    unawaited(reachedStore(context, servers.select(server)));
  }

  void _toast(String text) => toastOver(context, text);

  void _chatsChanged() {
    // A chat opened from the list takes its place.
    if (_chats.open != _lastChat) {
      _lastChat = _chats.open;
      _read();
      if (_lastChat != null && _listOpen && mounted) {
        setState(() => _listOpen = false);
      }
    }
    final error = _chats.error;
    if (error != null && mounted) {
      _chats.error = null;
      _toast(error);
    }
  }

  _Layout _layoutNow() {
    final call = _voice.channel;
    final chat = _chats.open;
    return (
      inCall: call != null,
      call: call == null ? null : _gateway.channel(call)?.channel.id,
      chat: chat == null ? null : _gateway.channel(chat)?.channel.id,
    );
  }

  void _layOut() {
    // A chat that went out of reach closes itself.
    final open = _chats.open;
    if (open != null && _gateway.status == GatewayStatus.ready) {
      final view = _gateway.channel(open);
      if (view == null || view.locked) _chats.hide();
    }
    final layout = _layoutNow();
    if (layout != _layout) setState(() => _layout = layout);
  }

  /// Errors show once as a toast; the take-over question as a dialog.
  void _voiceChanged() {
    // Joining a channel from the list shows its stage.
    if (_voice.channel != _lastChannel) {
      _lastChannel = _voice.channel;
      if (_listOpen && mounted) setState(() => _listOpen = false);
    }
    final error = _voice.error;
    if (error != _shownError && mounted) {
      _shownError = error;
      if (error != null) _toast(error);
    }
    final asked = _voice.elsewhere;
    if (asked != null && mounted) {
      _voice.elsewhere = null;
      final arriving = _arriving;
      _arriving = null;
      _askTakeOver(asked.$1, asked.$2, arriving);
      return;
    }
    final inside = _voice.state == VoiceState.connected ? _voice.channel : null;
    if (_arriving case final arriving?) {
      if (_voice.channel != arriving) {
        _arriving = null;
      } else if (inside == arriving && mounted) {
        _arriving = null;
        _toast(_texts.inviteJoined(_channelName(arriving)));
      }
    }
    // Notifications of the call's chat need its key, opened or not.
    if (inside != _prepared) {
      _prepared = inside;
      if (inside != null) unawaited(_chats.prepare(inside));
    }
  }

  Future<void> _askTakeOver(String here, String there, String? arriving) async {
    final texts = _texts;
    final question = takeOverQuestion(
      texts,
      _gateway,
      here: here,
      there: there,
    );
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(texts.takeOverTitle),
        content: Text(question),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(texts.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(texts.takeOverJoinHere),
          ),
        ],
      ),
    );
    if (yes == true) {
      _voice.elsewhere = (here, there);
      _voice.takeOver();
      _arriving = arriving;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      backgroundColor: palette.window,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => ListenableBuilder(
            listenable: _preferences,
            builder: (context, child) => CallShortcuts(
              voice: _voice,
              preferences: _preferences,
              child: child!,
            ),
            child: constraints.maxWidth < _phoneWidth ? _phone() : _desktop(),
          ),
        ),
      ),
    );
  }

  Widget? _chatPanel() {
    final chat = _layout.chat;
    if (chat == null) return null;
    return ListenableBuilder(
      key: ValueKey(chat),
      listenable: Listenable.merge([_gateway, _chats]),
      builder: (context, _) => switch (_gateway.channel(chat)) {
        null => const SizedBox.shrink(),
        final view => ChatPanel(
          chats: _chats,
          gateway: _gateway,
          view: view,
          toast: _toast,
          onClose: _chats.hide,
        ),
      },
    );
  }

  Widget _sidebar({bool flat = false}) {
    final updates = ref.read(updatesProvider);
    return ListenableBuilder(
      listenable: Listenable.merge([_gateway, _voice, _preferences, updates]),
      builder: (context, _) => _Sidebar(
        manager: _manager,
        updates: updates,
        session: widget.session,
        flat: flat,
      ),
    );
  }

  Widget _stage({bool showName = true}) => ListenableBuilder(
    listenable: Listenable.merge([_gateway, _voice, _table, _preferences]),
    builder: (context, _) => CallArea(
      gateway: _gateway,
      voice: _voice,
      pip: widget.connection.pip,
      table: _table,
      showName: showName,
      onPerson: _manager.personMenu,
      actions: _callActions(_gateway.channel(_voice.channel ?? '')),
    ),
  );

  void _openSettings() => unawaited(
    showSettingsSheet<void>(
      context,
      builder: (_) => SettingsDialog(
        gateway: _gateway,
        voice: _voice,
        preferences: _preferences,
        stayConnected: ref.read(stayConnectedProvider),
      ),
    ),
  );

  /// The call's own buttons: an invite link, and summoning for accounts.
  List<Widget> _callActions(ChannelView? view) {
    if (view == null) return const [];
    final palette = context.palette;
    final texts = _texts;
    return [
      IconButton(
        tooltip: texts.inviteCopyLink,
        icon: WiselessIcon(WiselessIcons.link, color: palette.muted),
        onPressed: () => _manager.copyInvite(view),
      ),
      if (!widget.session.me.isGuest)
        IconButton(
          tooltip: texts.summonsSummon,
          icon: WiselessIcon(WiselessIcons.userPlus, color: palette.muted),
          onPressed: _voice.state == VoiceState.joining
              ? null
              : () => _summon(view),
        ),
    ];
  }

  Future<void> _summon(ChannelView view) async {
    final account = await showSettingsSheet<AccountSummary>(
      context,
      builder: (_) => SummonDialog(manager: _manager, view: view),
    );
    if (account == null || _voice.channel == null) return;
    _summoned[account.id] = _gateway.nameOf(account.id, account.displayName);
    _gateway.send('summon', {'channel': _voice.channel, 'account': account.id});
  }

  /// One column, as the web client on a phone. Out of a call it's the
  /// channel list; in a call the list folds into one row above the stage.
  /// A chat takes the whole room. Back closes the chat or the list first.
  Widget _phone() {
    final chat = _chatPanel();
    final call = _layout.call;
    final Widget body;
    if (call == null) {
      body = chat ?? _sidebar(flat: true);
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListenableBuilder(
            listenable: _gateway,
            builder: (context, _) => switch (_gateway.channel(call)) {
              null => const SizedBox.shrink(),
              final view => _NowRow(
                view: view,
                gateway: _gateway,
                open: _listOpen,
                onPressed: () => setState(() => _listOpen = !_listOpen),
              ),
            },
          ),
          Divider(height: 1, color: context.palette.separator),
          if (_listOpen) ...[
            Expanded(child: _sidebar(flat: true)),
            ListenableBuilder(
              listenable: Listenable.merge([_gateway, _voice, _preferences]),
              builder: (context, _) =>
                  CallControls(gateway: _gateway, voice: _voice),
            ),
          ] else
            Expanded(child: chat ?? _stage(showName: false)),
        ],
      );
    }
    final folded = chat != null || (call != null && _listOpen);
    return PopScope(
      canPop: !folded,
      onPopInvokedWithResult: (popped, _) {
        if (popped) return;
        if (_listOpen) {
          setState(() => _listOpen = false);
        } else {
          _chats.hide();
        }
      },
      child: body,
    );
  }

  /// A floating sidebar, the stage beside it and the chat on the right.
  Widget _desktop() {
    final chat = _chatPanel();
    final panel = chat == null
        ? null
        : FocusTraversalGroup(child: _Card(child: chat));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: FocusTraversalGroup(child: _sidebar()),
        ),
        // Out of a call the chat takes the whole stage.
        if (panel != null && !_layout.inCall)
          Expanded(child: panel)
        else ...[
          Expanded(child: FocusTraversalGroup(child: _stage())),
          if (panel != null) SizedBox(width: 380, child: panel),
        ],
      ],
    );
  }
}

/// Narrower than this, the window is laid out as a phone (56rem on the web).
const _phoneWidth = 896.0;

/// Phones in a call: the channel and how many are in it, opening the list.
class _NowRow extends StatelessWidget {
  const _NowRow({
    required this.view,
    required this.gateway,
    required this.open,
    required this.onPressed,
  });

  final ChannelView view;
  final Gateway gateway;
  final bool open;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    return Semantics(
      button: true,
      expanded: open,
      label: open ? texts.workspaceHideChannels : texts.workspaceShowChannels,
      child: InkWell(
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                PlaceIcon(
                  icon: view.channel.icon,
                  gateway: gateway,
                  size: 20,
                  fallback: WiselessIcon(
                    WiselessIcons.volume2,
                    size: 20,
                    color: palette.accent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        view.channel.name,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: palette.text,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        texts.workspaceInVoice(view.participants.length),
                        style: TextStyle(color: palette.muted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                AnimatedRotation(
                  turns: open ? 0.5 : 0,
                  duration: const Duration(milliseconds: 150),
                  child: WiselessIcon(
                    WiselessIcons.chevronDown,
                    color: palette.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A floating panel like the sidebar, for the chat.
class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 8, 8, 8),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: palette.sidebar,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: palette.separator, width: 0.5),
        ),
        child: child,
      ),
    );
  }
}

class _Sidebar extends ConsumerWidget {
  const _Sidebar({
    required this.manager,
    required this.updates,
    required this.session,
    this.flat = false,
  });

  final Manager manager;
  final Updates updates;
  final Session session;

  /// Phones: the whole width, without the floating card.
  final bool flat;

  Gateway get gateway => manager.gateway;
  Voice get voice => manager.voice;

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(sessionProvider.notifier).signOut();
    } on SecretsUnavailable {
      if (!context.mounted) return;
      final texts = AppLocalizations.of(context);
      toastOver(
        context,
        texts.signOutFailed,
        duration: const Duration(seconds: 10),
        action: SnackBarAction(
          label: texts.tryAgain,
          onPressed: () {
            if (context.mounted) unawaited(_signOut(context, ref));
          },
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    final myName = gateway.nameOf(session.me.id, session.me.displayName);
    final collapsed = manager.preferences.collapsed;
    final rows = <Widget>[];
    for (final entry in topLevel(gateway)) {
      if (entry.view case final view?) {
        rows.add(_ChannelRow(view: view, manager: manager));
        continue;
      }
      final space = entry.space!;
      final inside =
          gateway.channels.where((v) => v.channel.space == space.id).toList()
            ..sort((a, b) => a.channel.position.compareTo(b.channel.position));
      // Nothing to see in it, and nothing to manage.
      if (inside.isEmpty && !gateway.managesSpace(space)) continue;
      final folded = collapsed.contains(space.id);
      rows.add(
        _SpaceHeader(
          space: space,
          folded: folded,
          people: inside.fold(0, (n, v) => n + v.participants.length),
          onToggle: () {
            if (!collapsed.remove(space.id)) collapsed.add(space.id);
            manager.preferences.changed();
          },
          onMenu: (at) => manager.spaceMenu(context, at, space),
          manager: manager,
        ),
      );
      for (final view in inside) {
        // Folded, the space still shows the call we're in.
        if (!folded || view.channel.id == voice.channel) {
          rows.add(_ChannelRow(view: view, manager: manager, inSpace: true));
        }
      }
    }
    return Container(
      width: flat ? null : 260,
      decoration: flat
          ? null
          : BoxDecoration(
              color: palette.sidebar,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: palette.separator, width: 0.5),
            ),
      // Rows draw their hover and focus on it, not under the color above.
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(7),
                    child: Image.asset(
                      'assets/logo.png',
                      width: 26,
                      height: 26,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      session.server.name,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: palette.text,
                      ),
                    ),
                  ),
                  if (gateway.isAdmin)
                    IconButton(
                      tooltip: texts.workspaceCreateTitle,
                      icon: WiselessIcon(
                        WiselessIcons.plus,
                        color: palette.muted,
                      ),
                      onPressed: () => showSettingsSheet<void>(
                        context,
                        builder: (_) => CreateDialog(manager: manager),
                      ),
                    ),
                ],
              ),
            ),
            if (gateway.status != GatewayStatus.ready)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Text(
                  gateway.ended ??
                      (gateway.status == GatewayStatus.offline
                          ? texts.workspaceStatusOffline
                          : gateway.error ?? texts.workspaceStatusConnecting),
                  style: TextStyle(color: palette.muted, fontSize: 13),
                ),
              ),
            Expanded(
              child: gateway.status == GatewayStatus.ready && rows.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        gateway.isAdmin
                            ? texts.workspaceEmptyAdmin
                            : texts.workspaceEmpty,
                        style: TextStyle(color: palette.muted, fontSize: 13),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      children: [
                        ...rows,
                        _EndDrop(manager: manager),
                      ],
                    ),
            ),
            if (updates.ready != null || updates.available != null)
              _UpdateButton(updates: updates),
            Divider(height: 1, color: palette.separator),
            ListTile(
              dense: true,
              contentPadding: const EdgeInsets.only(left: 12, right: 4),
              leading: Avatar(
                name: myName,
                size: 30,
                image: gateway.avatar(session.me.id, gateway.myAvatar),
              ),
              title: Text(
                myName,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: palette.text,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                displayAddress(session.server.origin),
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: palette.muted, fontSize: 12),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: texts.settingsTitle,
                    icon: WiselessIcon(
                      WiselessIcons.settings,
                      color: palette.muted,
                    ),
                    onPressed: manager.openSettings,
                  ),
                  PopupMenuButton<void>(
                    tooltip: texts.workspaceMore,
                    icon: WiselessIcon(
                      WiselessIcons.ellipsis,
                      color: palette.muted,
                    ),
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        enabled: false,
                        child: Text('Wisetalk $versionName'),
                      ),
                      PopupMenuItem(
                        onTap: () async =>
                            manager.toast(await updates.checkNow()),
                        child: Text(texts.workspaceCheckForUpdates),
                      ),
                      const PopupMenuDivider(),
                      PopupMenuItem(
                        onTap: () async {
                          voice.leave();
                          final servers = ref.read(serversProvider.notifier);
                          if (await reachedStore(context, servers.leave()) &&
                              context.mounted) {
                            context.go('/servers');
                          }
                        },
                        child: Text(texts.workspaceChangeServer),
                      ),
                      PopupMenuItem(
                        onTap: () {
                          voice.leave();
                          unawaited(_signOut(context, ref));
                        },
                        child: Text(
                          texts.workspaceSignOut,
                          style: TextStyle(color: palette.error),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A space's name, folding its channels away on a click; its menu on a
/// right click or a long press, for those who manage it.
class _SpaceHeader extends StatelessWidget {
  const _SpaceHeader({
    required this.space,
    required this.folded,
    required this.people,
    required this.onToggle,
    required this.onMenu,
    required this.manager,
  });

  final Manager manager;
  final Space space;
  final bool folded;

  /// How many sit in the space's channels, shown while it's folded.
  final int people;
  final VoidCallback onToggle;
  final void Function(Offset) onMenu;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    final dragged = (id: space.id, space: true, name: space.name);
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: _Drop(
        manager: manager,
        accepts: (moving) => moving.id != space.id,
        // A channel goes into the space; a space goes before it.
        target: (moving) =>
            moving.space ? DropBefore(space.id) : DropInto(space.id),
        child: MenuArea(
          onMenu: onMenu,
          child: Semantics(
            button: true,
            expanded: !folded,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 6, 8, 4),
                child: Row(
                  children: [
                    if (manager.gateway.isAdmin)
                      _Grip(manager: manager, dragged: dragged),
                    if (space.icon != null) ...[
                      PlaceIcon(
                        icon: space.icon,
                        gateway: manager.gateway,
                        size: 14,
                      ),
                      const SizedBox(width: 6),
                    ],
                    Expanded(
                      child: Text(
                        space.name,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: palette.muted,
                        ),
                      ),
                    ),
                    if (folded && people > 0)
                      Tooltip(
                        message: texts.workspaceInVoice(people),
                        child: Text(
                          '$people',
                          style: TextStyle(
                            fontSize: 12,
                            color: palette.accentText,
                          ),
                        ),
                      ),
                    const SizedBox(width: 4),
                    AnimatedRotation(
                      turns: folded ? 0 : 0.25,
                      duration: const Duration(milliseconds: 150),
                      child: WiselessIcon(
                        WiselessIcons.chevronRight,
                        size: 16,
                        color: palette.tertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChannelRow extends StatelessWidget {
  const _ChannelRow({
    required this.view,
    required this.manager,
    this.inSpace = false,
  });

  final ChannelView view;
  final Manager manager;

  /// Channels in a space sit a step in, so a top-level channel after a
  /// space doesn't read as part of it.
  final bool inSpace;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    final voice = manager.voice;
    final chats = manager.chats;
    final gateway = manager.gateway;
    final silenced = manager.preferences.silenced;
    final here = voice.channel == view.channel.id;
    final dragged = (
      id: view.channel.id,
      space: false,
      name: view.channel.name,
    );
    return _Drop(
      manager: manager,
      accepts: (moving) => moving.id != view.channel.id,
      target: (_) => DropBefore(view.channel.id),
      child: Padding(
        padding: EdgeInsets.only(left: inSpace ? 12 : 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MenuArea(
              onMenu: (at) => manager.channelMenu(context, at, view),
              child: Material(
                color: here
                    ? palette.accent.withValues(alpha: 0.22)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: view.locked ? null : () => voice.join(view.channel.id),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        if (gateway.isAdmin)
                          _Grip(manager: manager, dragged: dragged),
                        if (view.locked)
                          WiselessIcon(
                            WiselessIcons.lock,
                            size: 17,
                            color: palette.tertiary,
                          )
                        else
                          PlaceIcon(
                            icon: view.channel.icon,
                            gateway: gateway,
                            size: 17,
                            fallback: WiselessIcon(
                              WiselessIcons.volume2,
                              size: 17,
                              color: palette.accent,
                            ),
                          ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            view.channel.name,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: view.locked
                                  ? palette.tertiary
                                  : palette.text,
                              fontWeight: here
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                        if (view.game case final game?)
                          Tooltip(
                            message: texts.gamesPlayedHere(
                              texts.gameName(game),
                            ),
                            child: WiselessIcon(
                              WiselessIcons.dices,
                              size: 16,
                              color: palette.accent,
                            ),
                          ),
                        if (!view.locked)
                          _ChatButton(chats: chats, channel: view.channel.id),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            for (final p in handsFirst(view.participants))
              MenuArea(
                onMenu: (at) => manager.personMenu(context, at, view, p),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTapUp: (d) =>
                      manager.personMenu(context, d.globalPosition, view, p),
                  onTap: () {},
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(34, 4, 8, 4),
                    child: Row(
                      children: [
                        Avatar(
                          name: gateway.nameOf(p.account, p.displayName),
                          size: 20,
                          image: gateway.avatar(p.account, p.avatar),
                          // Of the others' calls we hear nothing.
                          speaking: here ? voice.speakers.of(p.session) : null,
                          dimmed: voice.isAway(p),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            gateway.nameOf(p.account, p.displayName),
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: palette.muted,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        if (p.handRaisedAt != null)
                          Tooltip(
                            message: texts.handRaised,
                            child: WiselessIcon(
                              WiselessIcons.hand,
                              size: 14,
                              color: palette.accent,
                            ),
                          ),
                        if (p.sound case final sound?)
                          Tooltip(
                            message: sound.title == null
                                ? texts.soundMark
                                : '${texts.soundMark}: ${sound.title}',
                            child: WiselessIcon(
                              WiselessIcons.appWindowAudio,
                              size: 14,
                              color: palette.accent,
                            ),
                          ),
                        // LiveKit rates only who is in our own call.
                        if (here && p.session != gateway.sessionId)
                          QualityMark(quality: voice.qualities.of(p.session)),
                        if (here && voice.keyChanged(p))
                          Tooltip(
                            message: texts.personKeyChanged,
                            child: WiselessIcon(
                              WiselessIcons.keyRound,
                              size: 14,
                              color: palette.tertiary,
                            ),
                          ),
                        if (silenced.contains(personKey(p)))
                          Tooltip(
                            message: texts.personMutedForYou,
                            child: WiselessIcon(
                              WiselessIcons.volumeX,
                              size: 14,
                              color: palette.tertiary,
                            ),
                          ),
                        if (voice.isAway(p))
                          Tooltip(
                            message: texts.awayTitle,
                            child: WiselessIcon(
                              WiselessIcons.headphoneOff,
                              size: 14,
                              color: palette.tertiary,
                            ),
                          ),
                        if (p.serverMuted)
                          Tooltip(
                            message: texts.callMutedByModerator,
                            child: WiselessIcon(
                              WiselessIcons.shield,
                              size: 14,
                              color: palette.error,
                            ),
                          )
                        // Away says the microphone is off already.
                        else if (voice.micOff.contains(p.session) &&
                            !voice.isAway(p))
                          WiselessIcon(
                            WiselessIcons.micOff,
                            size: 14,
                            color: palette.tertiary,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The handle admins drag a channel or a space by.
class _Grip extends StatelessWidget {
  const _Grip({required this.manager, required this.dragged});

  final Manager manager;
  final Dragged dragged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Draggable<Dragged>(
      data: dragged,
      onDragStarted: () => manager.dragging.value = dragged,
      onDragEnd: (_) => manager.dragging.value = null,
      feedback: Material(
        color: palette.cell,
        elevation: 6,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(dragged.name, style: TextStyle(color: palette.text)),
        ),
      ),
      child: MouseRegion(
        cursor: SystemMouseCursors.grab,
        child: Tooltip(
          message: AppLocalizations.of(context).workspaceDrag(dragged.name),
          child: Padding(
            padding: const EdgeInsets.only(right: 4),
            child: WiselessIcon(
              WiselessIcons.gripVertical,
              size: 14,
              color: palette.tertiary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Takes a dragged channel or space, marking where it would land with a
/// line above.
class _Drop extends StatelessWidget {
  const _Drop({
    required this.manager,
    required this.accepts,
    required this.target,
    required this.child,
  });

  final Manager manager;
  final bool Function(Dragged) accepts;
  final DropTarget Function(Dragged) target;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!manager.gateway.isAdmin) return child;
    return DragTarget<Dragged>(
      onWillAcceptWithDetails: (details) => accepts(details.data),
      onAcceptWithDetails: (details) =>
          manager.drop(details.data, target(details.data)),
      builder: (context, hovering, _) => DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: hovering.isEmpty
                  ? Colors.transparent
                  : context.palette.accent,
              width: 2,
            ),
          ),
        ),
        child: child,
      ),
    );
  }
}

/// While dragging: the place to drop for the end of the list.
class _EndDrop extends StatelessWidget {
  const _EndDrop({required this.manager});

  final Manager manager;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ValueListenableBuilder(
      valueListenable: manager.dragging,
      builder: (context, dragged, _) => dragged == null
          ? const SizedBox.shrink()
          : DragTarget<Dragged>(
              onAcceptWithDetails: (details) =>
                  manager.drop(details.data, const DropEnd()),
              builder: (context, hovering, _) => Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: hovering.isEmpty ? palette.tertiary : palette.accent,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  AppLocalizations.of(context).workspaceDropEndHint,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: palette.muted, fontSize: 13),
                ),
              ),
            ),
    );
  }
}

/// Opens a channel's chat; shows how many messages came in unseen.
class _ChatButton extends StatelessWidget {
  const _ChatButton({required this.chats, required this.channel});

  final Chats chats;
  final String channel;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([chats, chats.unread]),
    builder: _button,
  );

  Widget _button(BuildContext context, Widget? _) {
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    final open = chats.open == channel;
    final unread = chats.unread.value[channel] ?? 0;
    return Tooltip(
      message: open ? texts.chatClose : texts.channelOpenChat,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => open ? chats.hide() : chats.show(channel),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Badge(
            isLabelVisible: unread > 0,
            label: Text(unread > 99 ? '99+' : '$unread'),
            backgroundColor: palette.accent,
            textColor: palette.onAccent,
            child: WiselessIcon(
              open ? WiselessIcons.messageSquare : WiselessIcons.messageSquare,
              size: 17,
              color: open || unread > 0 ? palette.accent : palette.tertiary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows once a new version is waiting: restarts into it where Velopack
/// updates the app, downloads it elsewhere (Android, say).
class _UpdateButton extends StatelessWidget {
  const _UpdateButton({required this.updates});

  final Updates updates;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final ready = updates.ready;
    final available = updates.available;
    // Shown only when one of them is there.
    final version = ready ?? available?.version ?? '';
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
      child: Tooltip(
        message: ready != null
            ? texts.workspaceUpdateDownloaded(version)
            : texts.workspaceUpdateOut(version),
        child: FilledButton.icon(
          icon: const WiselessIcon(WiselessIcons.circleArrowUp, size: 18),
          label: Text(
            ready != null
                ? texts.workspaceRestartToUpdate
                : texts.workspaceUpdateTo(version),
          ),
          onPressed: ready != null
              ? updates.restart
              : () => launchUrl(
                  available!.url,
                  mode: LaunchMode.externalApplication,
                ),
        ),
      ),
    );
  }
}
