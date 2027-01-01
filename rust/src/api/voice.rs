//! Cleans the microphone on the device (WLK-123): the keyboard, the room and,
//! on request, the voices of others in it. WebRTC hands every 10 ms it has
//! recorded to the library after its echo canceller, through the runner
//! (native/voice_hook.cc), so no sound goes through Dart. Linux and Windows;
//! elsewhere the device's own processing stays.

use crate::frb_generated::StreamSink;

/// What is done to the microphone.
pub enum VoiceProcessing {
    Off,
    /// Takes away echo and noise, and leaves every voice.
    Standard,
    /// Also holds back other people nearby while the person is silent.
    Isolation,
}

/// The address of the function the runner puts into WebRTC, a
/// `void(float*, size_t frames, size_t channels)`; `None` where the
/// microphone is not cleaned here.
#[flutter_rust_bridge::frb(sync)]
pub fn voice_cleaner() -> Option<i64> {
    crate::voice::address()
}

/// Sets how the microphone is cleaned, at once and without a gap. The first
/// time it loads the model, about 0.1 s; fails if that does not work.
pub fn clean_voice(how: VoiceProcessing) -> anyhow::Result<()> {
    crate::voice::set(how)
}

/// Lets go of the model after a call; [`clean_voice`] loads it again.
pub fn release_voice_cleaner() {
    crate::voice::release();
}

/// Tells that cleaning gave up, and why: the microphone goes out as WebRTC
/// left it until [`clean_voice`] is called again.
pub fn watch_voice_cleaner(sink: StreamSink<String>) {
    crate::voice::watch(sink);
}

/// Windows: makes WebRTC cancel echo itself rather than leave it to the
/// system's old canceller, which records in 16 kHz mono. Only works before
/// WebRTC starts. Nothing to do elsewhere.
pub fn use_own_echo_canceller() -> anyhow::Result<()> {
    #[cfg(target_os = "windows")]
    crate::echo::hide_system_canceller()?;
    Ok(())
}
