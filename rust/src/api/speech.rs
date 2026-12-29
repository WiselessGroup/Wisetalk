//! The voice of Howly, the owl who hosts the games (WLK-124). Her recordings
//! are Opus in Ogg, which not every platform plays by itself.

/// A recording as 16-bit little-endian mono at 48 kHz.
pub fn decode_speech(file: Vec<u8>) -> anyhow::Result<Vec<u8>> {
    Ok(crate::speech::decode(&file)?)
}

/// The address of the function the runner puts into WebRTC, as
/// `voice_cleaner` has it, so that a call plays her along with its people;
/// `None` where that isn't done.
#[flutter_rust_bridge::frb(sync)]
pub fn speech_mixer() -> Option<i64> {
    crate::speech::address()
}

/// Cuts her off. The number is for the next line she says.
#[flutter_rust_bridge::frb(sync)]
pub fn stop_speech() -> u32 {
    crate::speech::stop()
}

/// 0 to 1, also in the middle of a line.
#[flutter_rust_bridge::frb(sync)]
pub fn set_speech_volume(volume: f32) {
    crate::speech::set_volume(volume);
}

/// Plays what `decode_speech` returned, and returns once it has played or was
/// cut off. `device` and `false` are as in `play_sound`.
pub fn play_speech(pcm: Vec<u8>, device: Option<String>, run: u32) -> bool {
    crate::speech::play(pcm, device.as_deref(), run)
}
