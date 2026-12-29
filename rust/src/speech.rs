//! The platform side of `api::speech`, kept out of `api` so the bindings
//! generator doesn't publish it.

use std::sync::atomic::{AtomicU32, Ordering};

use opus_pure::{MAX_PACKET_SAMPLES, OggOpusReader, OpusDecoder, Trim};

#[cfg(any(target_os = "linux", target_os = "windows"))]
pub(crate) use call::address;

const RATE: u32 = 48000;

/// Counts the lines: one goes on only while its number is up.
static RUN: AtomicU32 = AtomicU32::new(0);
/// The bits of an `f32`.
static VOLUME: AtomicU32 = AtomicU32::new(0);

fn volume() -> f32 {
    f32::from_bits(VOLUME.load(Ordering::Relaxed))
}

fn stopped(run: u32) -> bool {
    RUN.load(Ordering::Relaxed) != run
}

pub(crate) fn stop() -> u32 {
    RUN.fetch_add(1, Ordering::Relaxed).wrapping_add(1)
}

pub(crate) fn set_volume(volume: f32) {
    VOLUME.store(volume.to_bits(), Ordering::Relaxed);
}

#[cfg(not(any(target_os = "linux", target_os = "windows")))]
pub(crate) fn address() -> Option<i64> {
    None
}

pub(crate) fn play(pcm: Vec<u8>, device: Option<&str>, run: u32) -> bool {
    #[cfg(any(target_os = "linux", target_os = "windows"))]
    let Some(pcm) = call::play(pcm, run) else {
        return true;
    };
    crate::sound::play_until(&pcm, RATE, device, &volume, &|| stopped(run))
}

/// An Ogg file with one stream of Opus as 16-bit mono at 48 kHz.
pub(crate) fn decode(file: &[u8]) -> opus_pure::Result<Vec<u8>> {
    let mut reader = OggOpusReader::new_strict(file)?;
    let mut decoder = OpusDecoder::new(RATE as i32, 1)?;
    let mut trim = Trim::new(reader.head(), RATE as i32, 1)?;
    let mut part = vec![0; MAX_PACKET_SAMPLES];
    let mut pcm = Vec::new();
    for packet in reader.packets() {
        let packet = packet?;
        let count = decoder.decode_s16(&packet.data, MAX_PACKET_SAMPLES, &mut part)?;
        let sound = trim.keep(&packet, &part[..count]);
        pcm.extend(sound.iter().flat_map(|sample| sample.to_le_bytes()));
    }
    Ok(pcm)
}

/// In a call her voice goes into what WebRTC is about to play
/// (native/voice_hook.cc): the echo canceller knows only that, and anything
/// played next to it comes back to the others out of a microphone near
/// loudspeakers.
#[cfg(any(target_os = "linux", target_os = "windows"))]
mod call {
    use std::sync::{Mutex, MutexGuard, PoisonError};
    use std::thread::sleep;
    use std::time::{Duration, Instant};

    use super::{stopped, volume};
    use crate::resample::Resampler;

    /// 10 ms of hers. WebRTC may take them at a lower rate.
    const FRAME: usize = 480;
    /// Longer than this without a frame, and WebRTC plays nothing.
    const PAUSE: Duration = Duration::from_millis(200);

    static CALL: Mutex<Call> = Mutex::new(Call::new(None));

    pub(super) struct Call {
        pub(super) line: Option<Line>,
        last: Option<Instant>,
    }

    pub(super) struct Line {
        run: u32,
        pcm: Vec<u8>,
        at: usize,
        volume: f32,
        rate: Option<(usize, Resampler)>,
    }

    impl Line {
        pub(super) fn new(pcm: Vec<u8>, run: u32) -> Self {
            Self {
                run,
                pcm,
                at: 0,
                volume: volume(),
                rate: None,
            }
        }

        fn next(&mut self) -> [f32; FRAME] {
            let to = if stopped(self.run) { 0.0 } else { volume() };
            let mut part = [0; FRAME * 2];
            let left = &self.pcm[self.at..];
            let count = left.len().min(part.len());
            part[..count].copy_from_slice(&left[..count]);
            crate::sound::turn(&mut part, self.volume, to);
            self.at += count;
            self.volume = to;
            let samples = part.as_chunks::<2>().0;
            std::array::from_fn(|i| i16::from_le_bytes(samples[i]).into())
        }
    }

    impl Call {
        pub(super) const fn new(line: Option<Line>) -> Self {
            Self { line, last: None }
        }

        fn plays(&self) -> bool {
            self.last.is_some_and(|last| last.elapsed() < PAUSE)
        }

        /// Adds the next 10 ms of the line to `sound`, one channel after
        /// another.
        pub(super) fn mix(&mut self, sound: &mut [f32], frames: usize) {
            let down = match frames {
                160 => 1,
                320 => 2,
                FRAME => 3,
                _ => return,
            };
            self.last = Some(Instant::now());
            let Some(line) = &mut self.line else {
                return;
            };
            let part = line.next();
            let mut hers = [0.0; FRAME];
            let hers = &mut hers[..frames];
            if frames == FRAME {
                hers.copy_from_slice(&part);
            } else {
                let rate = match &mut line.rate {
                    Some((of, rate)) if *of == frames => rate,
                    other => &mut other.insert((frames, Resampler::new(down, 3))).1,
                };
                rate.convert(&part, hers);
            }
            for channel in sound.chunks_exact_mut(frames) {
                for (sample, hers) in channel.iter_mut().zip(&*hers) {
                    *sample = (*sample + hers).clamp(-32768.0, 32767.0);
                }
            }
            if line.at == line.pcm.len() || stopped(line.run) {
                self.line = None;
            }
        }
    }

    fn lock() -> MutexGuard<'static, Call> {
        CALL.lock().unwrap_or_else(PoisonError::into_inner)
    }

    pub(crate) fn address() -> Option<i64> {
        let function: unsafe extern "C" fn(*mut f32, usize, usize) = wisetalk_mix_speech;
        Some(function as usize as i64)
    }

    /// WebRTC calls this from its playing thread.
    ///
    /// # Safety
    ///
    /// `samples` points to `channels` times `frames` samples, one channel
    /// after another, that nobody else uses meanwhile.
    unsafe extern "C" fn wisetalk_mix_speech(samples: *mut f32, frames: usize, channels: usize) {
        if samples.is_null() {
            return;
        }
        // SAFETY: as promised above.
        let sound = unsafe { std::slice::from_raw_parts_mut(samples, frames * channels) };
        lock().mix(sound, frames);
    }

    /// Returns once the call has played the line, or with what it left of it:
    /// all, when nothing of a call plays.
    pub(super) fn play(pcm: Vec<u8>, run: u32) -> Option<Vec<u8>> {
        {
            let mut call = lock();
            if !call.plays() {
                return Some(pcm);
            }
            call.line = Some(Line::new(pcm, run));
        }
        loop {
            sleep(Duration::from_millis(10));
            let mut call = lock();
            let plays = call.plays();
            let line = call.line.take_if(|line| line.run == run && !plays);
            if let Some(line) = line {
                return Some(line.pcm[line.at..].to_vec());
            }
            if call.line.as_ref().is_none_or(|line| line.run != run) {
                return None;
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// 0.5 s of 440 Hz, a third of full scale:
    /// ffmpeg -f lavfi -i "sine=440:r=48000:d=0.5,volume=8/3" -c:a libopus -b:a 48k tone.ogg
    const TONE: &[u8] = include_bytes!("../tests/tone.ogg");

    fn samples(pcm: &[u8]) -> Vec<f32> {
        pcm.as_chunks::<2>()
            .0
            .iter()
            .map(|s| f32::from(i16::from_le_bytes(*s)))
            .collect()
    }

    #[test]
    fn a_recording_comes_out_as_long_and_as_loud_as_it_was() {
        let pcm = samples(&decode(TONE).unwrap());
        assert_eq!(pcm.len(), 24000);
        for (i, sample) in pcm.iter().enumerate().skip(2400).take(19200) {
            let wanted = (i as f32 * 440.0 * std::f32::consts::TAU / 48000.0).sin() * 32768.0 / 3.0;
            assert!((sample - wanted).abs() < 700.0, "{i}: {sample} {wanted}");
        }
    }

    #[test]
    fn what_is_no_recording_is_refused() {
        for file in [
            &b""[..],
            b"<!doctype html>",
            &TONE[..60],
            &TONE[..TONE.len() - 1],
        ] {
            assert!(decode(file).is_err());
        }
    }

    #[cfg(any(target_os = "linux", target_os = "windows"))]
    #[test]
    fn her_line_goes_into_the_call_and_stops_softly() {
        use super::call::{Call, Line};

        for frames in [160, 320, 480] {
            set_volume(0.5);
            let run = stop();
            let loud = 8000i16.to_le_bytes().repeat(480 * 20);
            let mut call = Call::new(Some(Line::new(loud, run)));
            let mut sound = vec![100.0; frames * 2];
            for _ in 0..5 {
                sound.fill(100.0);
                call.mix(&mut sound, frames);
            }
            for sample in &sound {
                assert!((sample - 4100.0).abs() < 60.0, "{frames}: {sample}");
            }

            stop();
            call.mix(&mut sound, frames);
            assert!(call.line.is_none());
            sound.fill(0.0);
            call.mix(&mut sound, frames);
            assert!(sound.iter().all(|sample| *sample == 0.0));
        }
    }
}
