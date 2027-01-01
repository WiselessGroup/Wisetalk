// Pieces the screens share: the centered card the web client's sign-in
// page uses, the way errors are shown, people's avatars, and the alert
// that asks before something can't be undone.

import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/gateway.dart';
import '../data/picture_store.dart';
import '../data/protocol.dart';
import '../data/secrets.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import 'named_image.dart';

/// A card in the middle of the window, like the web client's sign-in page.
class CenteredCard extends StatelessWidget {
  const CenteredCard({super.key, required this.child, this.leading});

  final Widget child;

  /// Above the card's top-left corner, e.g. a way back.
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: palette.sidebar,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x55000000),
                          blurRadius: 40,
                          offset: Offset(0, 16),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
            if (leading != null) Positioned(top: 8, left: 8, child: leading!),
          ],
        ),
      ),
    );
  }
}

/// The logo and the product's name at the top of a card.
class Masthead extends StatelessWidget {
  const Masthead({super.key, this.subtitle});

  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.asset('assets/logo.png', width: 72, height: 72),
        ),
        const SizedBox(height: 12),
        Text(
          'Wisetalk',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: palette.text,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: palette.muted),
          ),
        ],
      ],
    );
  }
}

/// What went wrong, said in the card where people look.
class ErrorBox extends StatelessWidget {
  const ErrorBox(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: palette.error.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          message,
          style: TextStyle(color: palette.error, fontSize: 14),
        ),
      ),
    );
  }
}

/// An avatar or an emoji of the server, decoded for a place that is [pixels]
/// wide. In few sizes: a place that grows with the window would otherwise have
/// it decoded anew at every step.
ImageProvider serverPicture(Uri url, double pixels) {
  final side = pixels <= 64
      ? 64
      : pixels <= 128
      ? 128
      : 256;
  return ResizeImage(
    NamedImage(
      '$url',
      () => pictureStore.bytes(url),
      onBroken: () => unawaited(pictureStore.forget(url)),
    ),
    width: side,
    height: side,
    policy: ResizeImagePolicy.fit,
  );
}

/// A person's picture, or their initial when they have none, in a circle
/// ringed in green while they talk.
class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    required this.name,
    required this.size,
    this.image,
    this.speaking,
    this.dimmed = false,
  });

  final String name;
  final double size;

  /// Faded, for someone who stepped away.
  final bool dimmed;

  /// Their picture, see [avatarUrl]; the initial shows until it loads.
  final Uri? image;

  /// Whether they talk; the ring alone rebuilds with it.
  final ValueListenable<bool>? speaking;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final ring = size > 40 ? 3.0 : 1.5;
    final image = this.image;
    final face = CircleAvatar(
      backgroundColor: palette.accent.withValues(alpha: 0.22),
      foregroundColor: palette.accent,
      foregroundImage: image == null
          ? null
          : serverPicture(
              image,
              (size - ring * 4) * MediaQuery.devicePixelRatioOf(context),
            ),
      onForegroundImageError: image == null ? null : (_, _) {},
      child: Text(
        name.characters.isEmpty ? '?' : name.characters.first.toUpperCase(),
        style: TextStyle(fontSize: size * 0.38, fontWeight: FontWeight.w700),
      ),
    );
    final avatar = ValueListenableBuilder(
      valueListenable: speaking ?? const AlwaysStoppedAnimation(false),
      builder: (context, speaking, face) => Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(ring),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: speaking ? palette.speaking : Colors.transparent,
            width: ring,
          ),
        ),
        child: face,
      ),
      child: face,
    );
    return dimmed ? Opacity(opacity: 0.4, child: avatar) : avatar;
  }
}

/// Asks before something that can't be undone; true to go ahead. Short,
/// so an alert on every screen size, unlike the forms in a SettingsSheet.
/// The way back says [cancel], Cancel when not given.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
  String? cancel,
}) async {
  final palette = context.palette;
  final back = cancel ?? AppLocalizations.of(context).cancel;
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(back),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: palette.error,
            foregroundColor: palette.onError,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: Text(action),
        ),
      ],
    ),
  );
  return yes ?? false;
}

/// A channel or space icon, as the web's Icon.svelte: an emoji as text, a
/// custom emoji (`:name:`) as its picture from the server, and [fallback]
/// (nothing, when not given) without an icon or when the custom emoji is
/// gone. The picture is decoded at the size it shows (ADR-0019).
class PlaceIcon extends StatelessWidget {
  const PlaceIcon({
    super.key,
    required this.icon,
    required this.gateway,
    this.size = 18,
    this.fallback,
  });

  final String? icon;
  final Gateway gateway;
  final double size;
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    final name = customEmojiName(icon);
    final picture = name == null ? null : gateway.emojiPicture(name);
    if (picture != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: Image(
          image: serverPicture(
            picture,
            size * MediaQuery.devicePixelRatioOf(context),
          ),
          width: size,
          height: size,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) =>
              fallback ?? SizedBox.square(dimension: size),
        ),
      );
    }
    if (icon != null && name == null) {
      return SizedBox.square(
        dimension: size,
        child: Center(
          child: Text(
            icon,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: size * 0.95, height: 1),
          ),
        ),
      );
    }
    return fallback ?? const SizedBox.shrink();
  }
}

/// Whether [change] reached the system's key store; says so if it didn't.
Future<bool> reachedStore(BuildContext context, Future<void> change) async {
  try {
    await change;
    return true;
  } on SecretsUnavailable {
    if (context.mounted) {
      toastOver(context, AppLocalizations.of(context).secretsUnavailable);
    }
    return false;
  }
}

/// A short message above the call controls, no wider than it needs to be.
void toastOver(
  BuildContext context,
  String text, {
  Duration duration = const Duration(seconds: 4),
  SnackBarAction? action,
}) {
  final side = max(24.0, (MediaQuery.sizeOf(context).width - 440) / 2);
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(text),
      behavior: SnackBarBehavior.floating,
      margin: EdgeInsets.fromLTRB(side, 0, side, 100),
      duration: duration,
      action: action,
    ),
  );
}
