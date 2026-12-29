#ifndef RUNNER_SCREEN_SHARE_H_
#define RUNNER_SCREEN_SHARE_H_

#include <flutter_linux/flutter_linux.h>

// Serves net.wiseless.wisetalk/screen_share (lib/data/portal_screen.dart) and
// net.wiseless.wisetalk/app_sound (lib/data/app_sound.dart, voice_cleaner.dart).
void screen_share_register(FlBinaryMessenger* messenger);

#endif  // RUNNER_SCREEN_SHARE_H_
