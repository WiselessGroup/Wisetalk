//! Other programs' sound on Linux without the call's own voices in it (see
//! `screen_sound.rs` beside `api`), for a shared screen and for a sound
//! stream. Windows has only the list of programs here, as it and Android leave
//! Wisetalk out on their own. The rest does nothing and returns `false`.

/// A program that plays something now.
pub struct SoundApp {
    /// For [`screen_sound_start`]. Stays the same from song to song.
    pub id: String,
    pub name: String,
}

pub fn sound_apps() -> Vec<SoundApp> {
    crate::screen_sound::apps()
        .into_iter()
        .map(|(id, name)| SoundApp { id, name })
        .collect()
}

/// Whether the program with this id is still running, playing or not.
pub fn sound_app_runs(app: String) -> bool {
    crate::screen_sound::runs(&app)
}

/// Sets up the mix of the sound of one program, or of every other app's,
/// before the recording starts. `false` when there is no PulseAudio or
/// PipeWire to do it with: then nothing may be recorded, or the call would
/// be in it.
pub fn screen_sound_start(app: Option<String>) -> bool {
    crate::screen_sound::start(app)
}

/// After the recording has started: waits up to `timeout_ms` for
/// flutter_webrtc's recording to be moved onto the mix. `false` means it
/// still records the speakers, call and all, so its track must not go out.
pub fn screen_sound_attached(timeout_ms: u32) -> bool {
    crate::screen_sound::attached(timeout_ms)
}

/// Takes the mix down. The session also ends by itself once the plugin
/// stops recording.
pub fn screen_sound_stop() {
    crate::screen_sound::stop();
}
