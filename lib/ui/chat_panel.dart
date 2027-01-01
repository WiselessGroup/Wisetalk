// One channel's chat: history, live messages, a composer. It disappears
// 4 hours after the last message. The same layout as the web client's
// ChatPanel.

import 'dart:async';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wiseless_icons/wiseless_icons.dart';

import '../data/app_window.dart';
import '../data/chat.dart';
import '../data/gateway.dart';
import '../data/pictures.dart';
import '../data/protocol.dart';
import '../l10n/app_localizations.dart';
import '../src/rust/api/picture.dart';
import '../theme.dart';
import 'common.dart';
import 'menus.dart';
import 'named_image.dart';

const _maxChars = 2000;
final _links = RegExp(r'https?://[^\s<>"]+');

void _openLink(String url) =>
    unawaited(launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication));

class ChatPanel extends StatefulWidget {
  const ChatPanel({
    super.key,
    required this.chats,
    required this.gateway,
    required this.view,
    required this.toast,
    required this.onClose,
  });

  final Chats chats;
  final Gateway gateway;
  final ChannelView view;
  final void Function(String) toast;
  final VoidCallback onClose;

  @override
  State<ChatPanel> createState() => _ChatPanelState();
}

class _ChatPanelState extends State<ChatPanel> {
  final _draft = TextEditingController();
  late final _input = FocusNode(onKeyEvent: _key);
  Picture? _picture;
  bool _preparing = false;

  /// Moves "clears in" along while the chat is on screen.
  Timer? _clock;

  Chats get _chats => widget.chats;
  String get _channel => widget.view.channel.id;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(
      const Duration(seconds: 30),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _clock?.cancel();
    _draft.dispose();
    _input.dispose();
    super.dispose();
  }

  /// Enter sends, Shift+Enter starts a new line. Pasting checks for a
  /// picture too, while any text pastes as usual.
  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final keyboard = HardwareKeyboard.instance;
    if (event.logicalKey == LogicalKeyboardKey.enter &&
        !keyboard.isShiftPressed) {
      _send();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.keyV &&
        (keyboard.isControlPressed || keyboard.isMetaPressed)) {
      unawaited(_paste());
    }
    return KeyEventResult.ignored;
  }

  Future<void> _paste() async {
    final texts = AppLocalizations.of(context);
    try {
      final picture = await clipboardPicture();
      if (picture != null && mounted) setState(() => _picture = picture);
    } catch (e) {
      _chats.report(_unreadable(e, texts));
    }
  }

  static String _unreadable(Object error, AppLocalizations texts) {
    if (error.toString().contains('large')) return texts.pictureTooLarge;
    return texts.pictureUnreadable;
  }

  void _send() {
    final body = _draft.text.trim();
    final picture = _picture;
    if (body.isEmpty && picture == null) return;
    _chats.send(_channel, body, picture: picture);
    _draft.clear();
    setState(() => _picture = null);
  }

  /// Words of [message] go into the field: a reply is a message like any
  /// other.
  void _reply(ChatMessage message) {
    if (!mounted) return;
    final words = message.text ?? '';
    final start = quote(
      message.authorName,
      words.isEmpty ? AppLocalizations.of(context).chatPictureQuoted : words,
    );
    // Too long to send with the quote: what was written stays as it is.
    if (start.length + _draft.text.length <= _maxChars) {
      _draft.text = '$start${_draft.text}';
    }
    _draft.selection = TextSelection.collapsed(offset: _draft.text.length);
    _input.requestFocus();
  }

  Future<void> _attach() async {
    final texts = AppLocalizations.of(context);
    final file = await openFile(
      acceptedTypeGroups: [
        XTypeGroup(
          label: texts.chatPictures,
          extensions: const ['jpg', 'jpeg', 'png', 'gif', 'webp'],
          mimeTypes: const [
            'image/jpeg',
            'image/png',
            'image/gif',
            'image/webp',
          ],
        ),
      ],
    );
    if (file == null) return;
    setState(() => _preparing = true);
    try {
      final prepared = await preparePicture(bytes: await file.readAsBytes());
      if (mounted) setState(() => _picture = prepared);
      _input.requestFocus();
    } catch (e) {
      _chats.report(_unreadable(e, texts));
    } finally {
      if (mounted) setState(() => _preparing = false);
    }
  }

  List<ChatMessage>? _listed;
  Map<String, int> _places = const {};

  /// Where in the list the tile of a message is now: with that a new message
  /// only moves the others, and what is selected in them stays.
  int? _indexOf(Key key) {
    final place = key is ValueKey<String> ? _places[key.value] : null;
    return place == null ? null : _places.length - 1 - place;
  }

  static String _clearsIn(DateTime? at, AppLocalizations texts) {
    if (at == null) return texts.chatVanishes;
    final minutes = at.difference(DateTime.now()).inMinutes.clamp(1, 1 << 20);
    final hours = minutes ~/ 60;
    return hours > 0
        ? texts.chatClearsInHours(hours, minutes % 60)
        : texts.chatClearsInMinutes(minutes);
  }

  /// A message continues the previous one: same author within 5 minutes.
  static bool _continues(List<ChatMessage> messages, int i) {
    if (i == 0) return false;
    final (a, b) = (messages[i - 1], messages[i]);
    return a.authorName == b.authorName &&
        a.author == b.author &&
        b.sentAt.difference(a.sentAt) < const Duration(minutes: 5);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    final room = _chats.room(_channel);
    final messages = room.messages;
    if (!identical(messages, _listed)) {
      _listed = messages;
      _places = {for (final (i, m) in messages.indexed) m.id: i};
    }
    final moderator = widget.view.can('MODERATE');
    final me = _chats.account;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      texts.chatTitle(widget.view.channel.name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: palette.text,
                      ),
                    ),
                    Row(
                      children: [
                        WiselessIcon(
                          WiselessIcons.lockKeyhole,
                          size: 11,
                          color: palette.muted,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            _clearsIn(room.expiresAt, texts),
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: palette.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: texts.chatClose,
                icon: WiselessIcon(
                  WiselessIcons.x,
                  color: palette.muted,
                  size: 20,
                ),
                onPressed: widget.onClose,
              ),
            ],
          ),
        ),
        Divider(height: 1, color: palette.separator),
        Expanded(
          child: messages.isEmpty && room.next == null
              ? Center(
                  child: Text(
                    room.loaded ? texts.chatEmpty : texts.chatLoading,
                    style: TextStyle(color: palette.muted),
                  ),
                )
              // Reversed: it starts at the newest message and stays there.
              : ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: messages.length + (room.next == null ? 0 : 1),
                  findChildIndexCallback: _indexOf,
                  itemBuilder: (context, index) {
                    if (index == messages.length) {
                      return _Older(
                        // A chat loaded anew may begin where this one did.
                        key: ValueKey((room, room.next)),
                        load: () => _chats.loadOlder(_channel),
                      );
                    }
                    final i = messages.length - 1 - index;
                    final m = messages[i];
                    return _MessageTile(
                      key: ValueKey(m.id),
                      chats: _chats,
                      message: m,
                      continues: _continues(messages, i),
                      name: widget.gateway.nameOf(m.author, m.authorName),
                      avatar: widget.gateway.avatar(m.author, m.avatar),
                      canDelete: moderator || (me != null && m.author == me),
                      onReply: () => _reply(m),
                      toast: widget.toast,
                    );
                  },
                ),
        ),
        if (_chats.waiting.contains(_channel))
          _Status(texts.chatGettingKey)
        else if ((_chats.uploading[_channel] ?? 0) > 0)
          _Status(texts.chatSendingPicture),
        if (_picture != null || _preparing)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
            child: _picture == null
                ? Text(
                    texts.chatPreparingPicture,
                    style: TextStyle(color: palette.muted, fontSize: 13),
                  )
                : Align(
                    alignment: Alignment.centerLeft,
                    child: _Attachment(
                      picture: _picture!,
                      onRemove: () => setState(() => _picture = null),
                    ),
                  ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IconButton(
                tooltip: texts.chatAddPicture,
                icon: WiselessIcon(
                  WiselessIcons.imagePlus,
                  color: palette.muted,
                ),
                onPressed: _preparing ? null : _attach,
              ),
              Expanded(
                child: TextField(
                  controller: _draft,
                  focusNode: _input,
                  minLines: 1,
                  maxLines: 6,
                  maxLength: _maxChars,
                  keyboardType: TextInputType.multiline,
                  decoration: InputDecoration(
                    hintText: texts.chatMessageTo(widget.view.channel.name),
                    counterText: '',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              IconButton.filled(
                tooltip: texts.chatSend,
                icon: const WiselessIcon(WiselessIcons.arrowUp, size: 20),
                onPressed: _send,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The end of the messages that are here: once it comes near, it asks for the
/// page before them.
class _Older extends StatefulWidget {
  const _Older({super.key, required this.load});

  final Future<bool> Function() load;

  @override
  State<_Older> createState() => _OlderState();
}

class _OlderState extends State<_Older> {
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final done = await widget.load();
    if (mounted && !done) setState(() => _failed = true);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return SizedBox(
      height: 48,
      child: Center(
        child: _failed
            ? TextButton(
                onPressed: () {
                  setState(() => _failed = false);
                  unawaited(_load());
                },
                child: Text(texts.tryAgain),
              )
            : Text(
                texts.chatLoading,
                style: TextStyle(color: context.palette.muted),
              ),
      ),
    );
  }
}

class _Status extends StatelessWidget {
  const _Status(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
    child: Text(
      text,
      style: TextStyle(color: context.palette.muted, fontSize: 13),
    ),
  );
}

class _Attachment extends StatelessWidget {
  const _Attachment({required this.picture, required this.onRemove});

  final Picture picture;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final pixels = (72 * MediaQuery.devicePixelRatioOf(context)).round();
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.memory(
            picture.bytes,
            height: 72,
            cacheHeight: pixels,
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          right: -6,
          top: -6,
          child: Material(
            color: context.palette.text,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onRemove,
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: WiselessIcon(
                  WiselessIcons.x,
                  size: 12,
                  color: context.palette.bg,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MessageTile extends StatefulWidget {
  const _MessageTile({
    super.key,
    required this.chats,
    required this.message,
    required this.continues,
    required this.name,
    required this.avatar,
    required this.canDelete,
    required this.onReply,
    required this.toast,
  });

  final Chats chats;
  final ChatMessage message;
  final bool continues;

  /// The author's.
  final String name;
  final Uri? avatar;
  final bool canDelete;
  final VoidCallback onReply;
  final void Function(String) toast;

  @override
  State<_MessageTile> createState() => _MessageTileState();
}

class _MessageTileState extends State<_MessageTile> {
  final _text = GlobalKey<_MessageTextState>();
  bool _hovered = false;

  /// The button of the menu has the keyboard's focus.
  bool _reached = false;

  void _focusMoved(bool reached) {
    setState(() => _reached = reached);
    if (!reached) return;
    // The Tab key scrolls a list the way it reads, and this one is turned
    // upside down: without this the message stays out of sight.
    for (final side in const [
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    ]) {
      unawaited(Scrollable.ensureVisible(context, alignmentPolicy: side));
    }
  }

  /// One that never decrypted offers nothing but deleting it.
  bool get _hasMenu => widget.message.text != null || widget.canDelete;

  /// The link at [at], or without one there the only link of the message,
  /// which is how the keyboard gets to it.
  String? _linkAt(Offset at) {
    final hit = HitTestResult();
    WidgetsBinding.instance.hitTestInView(hit, at, View.of(context).viewId);
    for (final entry in hit.path) {
      if (entry.target case TextSpan(recognizer: _?, :final text)) return text;
    }
    final links = _links.allMatches(widget.message.text ?? '').toList();
    return links.length == 1 ? links.single[0] : null;
  }

  void _menu(Offset at) {
    if (!_hasMenu) return;
    final texts = AppLocalizations.of(context);
    // A new message takes this tile's place while the menu is open.
    final _MessageTile(message: m, :chats, :toast, :onReply) = widget;
    void remove() => chats.remove(m.channel, m.id);
    Future<void> copy(String text) async {
      await Clipboard.setData(ClipboardData(text: text));
      toast(texts.chatCopied);
    }

    final text = m.text;
    final link = _linkAt(at);
    final image = m.image;
    final picture = image == null ? null : chats.pictures[image.id];
    unawaited(
      showActions(context, at, [
        if (link != null) ...[
          menuAction(context, texts.chatOpenLink, () => _openLink(link)),
          menuAction(context, texts.chatCopyLink, () => copy(link)),
          const PopupMenuDivider(),
        ],
        if (text != null) menuAction(context, texts.chatReply, onReply),
        if (text != null && text.isNotEmpty)
          menuAction(context, texts.chatCopyText, () => copy(text)),
        if (picture != null && canSavePictures)
          menuAction(
            context,
            texts.chatSavePicture,
            () => _save(picture, m.sentAt, image!.type, toast, texts),
          ),
        if (widget.canDelete)
          menuAction(context, texts.chatDeleteMessage, remove, danger: true),
      ]),
    );
  }

  static Future<void> _save(
    Uint8List bytes,
    DateTime sentAt,
    String type,
    void Function(String) toast,
    AppLocalizations texts,
  ) async {
    try {
      final saved = await savePicture(bytes, pictureName(sentAt, type), type);
      if (saved) toast(texts.chatPictureSaved);
    } on Exception catch (e) {
      debugPrint('a chat picture was not saved: $e');
      toast(texts.chatPictureNotSaved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final texts = AppLocalizations.of(context);
    final m = widget.message;
    final body = <Widget>[
      if (m.text == null)
        Text(
          texts.chatLocked,
          style: TextStyle(
            color: palette.tertiary,
            fontStyle: FontStyle.italic,
            fontSize: 13,
          ),
        )
      else if (m.text!.isNotEmpty)
        _MessageText(m.text!, key: _text),
      if (m.image != null && m.text != null)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: _ChatPicture(chats: widget.chats, message: m),
        ),
    ];

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: MenuArea(
        onMenu: _menu,
        leaves: (press) => _text.currentState?.answers(press) ?? false,
        child: Container(
          // Never without one: the message would be built anew under the
          // pointer, and what is selected in it lost.
          color: _hovered
              ? palette.fill.withValues(alpha: 0.09)
              : Colors.transparent,
          padding: EdgeInsets.fromLTRB(12, widget.continues ? 1 : 8, 8, 1),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 32,
                child: widget.continues
                    ? null
                    : Avatar(name: widget.name, size: 32, image: widget.avatar),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!widget.continues)
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              widget.name,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: palette.text,
                              ),
                            ),
                          ),
                          if (m.author == null) ...[
                            const SizedBox(width: 6),
                            Text(
                              texts.chatGuest,
                              style: TextStyle(
                                fontSize: 12,
                                color: palette.muted,
                              ),
                            ),
                          ],
                          const SizedBox(width: 6),
                          Text(
                            TimeOfDay.fromDateTime(m.sentAt).format(context),
                            style: TextStyle(
                              fontSize: 12,
                              color: palette.muted,
                            ),
                          ),
                        ],
                      ),
                    ...body,
                  ],
                ),
              ),
              // Without a mouse there is no pointing at a message: the menu
              // alone, always in sight.
              if (isDesktop && widget.canDelete)
                SizedBox(
                  width: 28,
                  child: _hovered
                      ? _Tool(
                          icon: WiselessIcons.trash2,
                          label: texts.chatDeleteMessage,
                          onPressed: (_) =>
                              widget.chats.remove(m.channel, m.id),
                        )
                      : null,
                ),
              SizedBox(
                width: 28,
                child: _hasMenu
                    ? Focus(
                        canRequestFocus: false,
                        skipTraversal: true,
                        onFocusChange: _focusMoved,
                        child: Opacity(
                          opacity: _hovered || _reached
                              ? 1
                              : isDesktop
                              ? 0
                              : 0.6,
                          alwaysIncludeSemantics: true,
                          child: _Tool(
                            icon: WiselessIcons.ellipsis,
                            label: texts.chatMessageOptions(widget.name),
                            onPressed: _menu,
                          ),
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small button of a message; [onPressed] gets the point under it.
class _Tool extends StatelessWidget {
  const _Tool({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final WiselessIconData icon;
  final String label;
  final void Function(Offset under) onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: label,
    padding: EdgeInsets.zero,
    iconSize: 16,
    // No taller than a line of text: messages under one name stay close.
    constraints: const BoxConstraints.tightFor(width: 28, height: 20),
    style: IconButton.styleFrom(
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    icon: WiselessIcon(icon, color: context.palette.muted),
    onPressed: () {
      final box = context.findRenderObject()! as RenderBox;
      onPressed(box.localToGlobal(box.size.bottomLeft(Offset.zero)));
    },
  );
}

/// Plain text with links made clickable, and selectable.
class _MessageText extends StatefulWidget {
  const _MessageText(this.text, {super.key});

  final String text;

  @override
  State<_MessageText> createState() => _MessageTextState();
}

class _MessageTextState extends State<_MessageText> {
  final List<TapGestureRecognizer> _taps = [];
  // Skipped by the Tab key, as SelectableText's own is.
  final _focus = FocusNode(skipTraversal: true);
  TextSelection _selection = const TextSelection.collapsed(offset: 0);

  /// Whether the last press may bring up the text's own menu.
  bool _ownMenu = true;

  /// The right button on selected text belongs to the text; everywhere else
  /// it opens the message's menu, and the text's stays away.
  bool answers(PointerDownEvent press) {
    final box = context.findRenderObject()! as RenderBox;
    final selected =
        _focus.hasFocus &&
        !_selection.isCollapsed &&
        box.size.contains(box.globalToLocal(press.position));
    _ownMenu = press.buttons != kSecondaryButton || selected;
    return selected;
  }

  @override
  void dispose() {
    _focus.dispose();
    for (final tap in _taps) {
      tap.dispose();
    }
    super.dispose();
  }

  /// Kept between builds: another span, even of the same words, takes the
  /// selection away.
  late TextSpan _span;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _compose();
  }

  @override
  void didUpdateWidget(_MessageText old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) _compose();
  }

  void _compose() {
    final palette = context.palette;
    for (final tap in _taps) {
      tap.dispose();
    }
    _taps.clear();
    final spans = <TextSpan>[];
    var at = 0;
    for (final match in _links.allMatches(widget.text)) {
      if (match.start > at) {
        spans.add(TextSpan(text: widget.text.substring(at, match.start)));
      }
      final url = match.group(0)!;
      final tap = TapGestureRecognizer()..onTap = () => _openLink(url);
      _taps.add(tap);
      spans.add(
        TextSpan(
          text: url,
          recognizer: tap,
          mouseCursor: SystemMouseCursors.click,
          style: TextStyle(
            color: palette.accentText,
            decoration: TextDecoration.underline,
          ),
        ),
      );
      at = match.end;
    }
    if (at < widget.text.length) {
      spans.add(TextSpan(text: widget.text.substring(at)));
    }
    _span = TextSpan(
      style: TextStyle(color: palette.text, height: 1.35),
      children: spans,
    );
  }

  @override
  Widget build(BuildContext context) => SelectableText.rich(
    _span,
    focusNode: _focus,
    onSelectionChanged: (selection, _) => _selection = selection,
    contextMenuBuilder: (context, text) => _ownMenu
        ? AdaptiveTextSelectionToolbar.editableText(editableTextState: text)
        : const SizedBox.shrink(),
  );
}

/// A message's picture, fetched and decrypted when it comes into view; a
/// click shows it whole.
class _ChatPicture extends StatefulWidget {
  const _ChatPicture({required this.chats, required this.message});

  final Chats chats;
  final ChatMessage message;

  @override
  State<_ChatPicture> createState() => _ChatPictureState();
}

class _ChatPictureState extends State<_ChatPicture> {
  late final _id = widget.message.image!.id;

  @override
  void initState() {
    super.initState();
    widget.chats.inView.add(_id);
    unawaited(widget.chats.picture(widget.message));
  }

  @override
  void didUpdateWidget(_ChatPicture old) {
    super.didUpdateWidget(old);
    // After a lost connection one that did not load is asked for again.
    unawaited(widget.chats.picture(widget.message));
  }

  @override
  void dispose() {
    widget.chats.inView.remove(_id);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final image = widget.message.image!;
    const box = 280.0;
    final scale = [
      1.0,
      box / image.width,
      box / image.height,
    ].reduce((a, b) => a < b ? a : b);
    final size = Size(
      (image.width * scale).clamp(48, box),
      (image.height * scale).clamp(48, box),
    );
    final bytes = widget.chats.pictures[_id];
    final Widget child;
    if (widget.chats.failed.contains(_id)) {
      final texts = AppLocalizations.of(context);
      child = Material(
        color: palette.fill,
        child: InkWell(
          onTap: () =>
              unawaited(widget.chats.picture(widget.message, again: true)),
          child: Center(
            child: Text.rich(
              TextSpan(
                text: '${texts.pictureFailed}\n',
                children: [
                  TextSpan(
                    text: texts.tryAgain,
                    style: TextStyle(color: palette.accentText),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
              style: TextStyle(color: palette.muted, fontSize: 12),
            ),
          ),
        ),
      );
    } else if (bytes == null) {
      child = ColoredBox(
        color: palette.fill,
        child: WiselessIcon(WiselessIcons.image, color: palette.tertiary),
      );
    } else {
      final ratio = MediaQuery.devicePixelRatioOf(context);
      final Chats(:pictures) = widget.chats;
      final id = _id;
      final decrypted = NamedImage(id, () async => pictures[id]!);
      child = MouseRegion(
        cursor: SystemMouseCursors.zoomIn,
        child: GestureDetector(
          onTap: () => _view(context, decrypted),
          child: Image(
            // Decoded at the size it shows.
            image: ResizeImage(decrypted, width: (size.width * ratio).round()),
            fit: BoxFit.cover,
            gaplessPlayback: true,
          ),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox.fromSize(size: size, child: child),
    );
  }

  void _view(BuildContext context, ImageProvider picture) => showDialog<void>(
    context: context,
    barrierColor: Colors.black87,
    builder: (context) => GestureDetector(
      onTap: () => Navigator.pop(context),
      child: InteractiveViewer(
        maxScale: 6,
        child: Center(child: Image(image: picture)),
      ),
    ),
  );
}
