//! The platform side of `api::voice`, kept out of `api` so the bindings
//! generator doesn't publish it.

#[cfg(any(target_os = "linux", target_os = "windows"))]
pub(crate) use imp::{address, set, watch};

#[cfg(not(any(target_os = "linux", target_os = "windows")))]
pub(crate) fn address() -> Option<i64> {
    None
}

#[cfg(not(any(target_os = "linux", target_os = "windows")))]
pub(crate) fn set(_how: crate::api::voice::VoiceProcessing) -> anyhow::Result<()> {
    anyhow::bail!("the device cleans the microphone itself")
}

#[cfg(not(any(target_os = "linux", target_os = "windows")))]
pub(crate) fn watch(_sink: crate::frb_generated::StreamSink<String>) {}

#[cfg(any(target_os = "linux", target_os = "windows"))]
mod imp {
    use std::panic::{AssertUnwindSafe, catch_unwind};
    use std::sync::{Mutex, MutexGuard, PoisonError};
    use std::time::{Duration, Instant};

    use wisetalk_voice::{Cleaner, DELAY, FRAME, Heard, MODEL, Strength};

    use crate::api::voice::VoiceProcessing;
    use crate::frb_generated::StreamSink;

    /// WebRTC's samples are floats on the scale of 16-bit ones.
    const FULL_SCALE: f32 = 32768.0;
    /// How long the frames of one second may take together. Single late ones
    /// say nothing: on a busy computer the thread waits for its turn, and
    /// WebRTC has a buffer for that.
    const BUDGET: Duration = Duration::from_millis(700);
    const SECOND: u32 = 100;
    /// What one frame counts for at most, if the whole app stood still.
    const STALL: Duration = Duration::from_millis(20);
    /// WebRTC stops calling while nobody hears the microphone. What the
    /// cleaner still holds after that is old.
    const PAUSE: Duration = Duration::from_millis(300);
    const DELAYED: u32 = (DELAY / FRAME) as u32;
    /// Frames the cleaner hears before it takes over a microphone in use.
    const SETTLED: u32 = 2 * DELAYED;

    static STAGE: Mutex<Stage> = Mutex::new(Stage::new());
    static TROUBLE: Mutex<Option<StreamSink<String>>> = Mutex::new(None);

    pub fn address() -> Option<i64> {
        let function: unsafe extern "C" fn(*mut f32, usize, usize) = wisetalk_clean_voice;
        Some(function as usize as i64)
    }

    pub fn watch(sink: StreamSink<String>) {
        *lock(&TROUBLE) = Some(sink);
    }

    pub fn set(how: VoiceProcessing) -> anyhow::Result<()> {
        let strength = match how {
            VoiceProcessing::Off => {
                lock(&STAGE).on = false;
                return Ok(());
            }
            VoiceProcessing::Standard => Strength::Standard,
            VoiceProcessing::Isolation => Strength::Isolate,
        };
        // Loaded without the lock: the microphone waits for nobody.
        let loaded = if lock(&STAGE).cleaner.is_none() {
            Some(Cleaner::new(MODEL)?)
        } else {
            None
        };
        lock(&STAGE).start(loaded, strength);
        Ok(())
    }

    fn lock<T>(what: &Mutex<T>) -> MutexGuard<'_, T> {
        what.lock().unwrap_or_else(PoisonError::into_inner)
    }

    /// WebRTC calls this from its recording thread.
    ///
    /// # Safety
    ///
    /// `samples` points to `channels` times `frames` samples, one channel
    /// after another, that nobody else uses meanwhile.
    unsafe extern "C" fn wisetalk_clean_voice(samples: *mut f32, frames: usize, channels: usize) {
        if samples.is_null() || frames == 0 {
            return;
        }
        // SAFETY: as promised above.
        let sound = unsafe { std::slice::from_raw_parts_mut(samples, frames * channels) };
        let mut stage = lock(&STAGE);
        // The model panicking must not take the app down with it.
        let trouble = match catch_unwind(AssertUnwindSafe(|| stage.hear(sound, frames))) {
            Ok(Ok(())) => return,
            Ok(Err(trouble)) => trouble,
            Err(_) => {
                *stage = Stage::new();
                "the model broke down".into()
            }
        };
        stage.on = false;
        drop(stage);
        if let Some(sink) = &*lock(&TROUBLE) {
            let _ = sink.add(trouble);
        }
    }

    /// What stands between the microphone and the call.
    struct Stage {
        cleaner: Option<Cleaner>,
        on: bool,
        /// How loud the microphone's own sound and the cleaned one go out.
        /// Both move to where they should be within one frame.
        raw: f32,
        cleaned: f32,
        /// Frames the cleaner has heard since it began.
        heard: u32,
        last: Option<Instant>,
        rates: Option<Rates>,
        loudness: Loudness,
        timed: u32,
        spent: Duration,
    }

    impl Stage {
        const fn new() -> Self {
            Self {
                cleaner: None,
                on: false,
                raw: 1.0,
                cleaned: 0.0,
                heard: 0,
                last: None,
                rates: None,
                loudness: Loudness::new(),
                timed: 0,
                spent: Duration::ZERO,
            }
        }

        fn start(&mut self, loaded: Option<Cleaner>, strength: Strength) {
            if self.cleaner.is_none() {
                self.cleaner = loaded;
            }
            if let Some(cleaner) = &mut self.cleaner {
                cleaner.set_strength(strength);
                self.on = true;
            }
        }

        /// Cleans 10 ms in place, or says why it can't and leaves them alone.
        fn hear(&mut self, sound: &mut [f32], frames: usize) -> Result<(), String> {
            let began = Instant::now();
            let resumed = self.last.is_none_or(|last| began - last > PAUSE);
            self.last = Some(began);
            let Some(cleaner) = &mut self.cleaner else {
                return Ok(());
            };
            if !self.on && self.cleaned == 0.0 {
                (self.raw, self.heard) = (1.0, 0);
                return Ok(());
            }
            let channels = sound.len() / frames;
            if !matches!(frames, 160 | 320 | FRAME) || !matches!(channels, 1 | 2) {
                (self.raw, self.cleaned) = (1.0, 0.0);
                return Err(format!("{channels} channels of {frames} samples"));
            }
            if resumed {
                // Nobody hears the microphone yet, so nothing of it has to go
                // out before it is clean.
                (self.raw, self.cleaned, self.heard) = (0.0, 0.0, 0);
            }
            if self.heard == 0 {
                cleaner.reset();
                self.rates = None;
                (self.timed, self.spent) = (0, Duration::ZERO);
            }

            let mut own = [0.0; FRAME];
            let own = &mut own[..frames];
            for channel in sound.chunks_exact(frames) {
                for (own, sample) in own.iter_mut().zip(channel) {
                    *own += sample / (FULL_SCALE * channels as f32);
                }
            }
            let mut full = [0.0; FRAME];
            let mut clean = [0.0; FRAME];
            let clean = &mut clean[..frames];
            if frames == FRAME {
                full.copy_from_slice(own);
                let heard = cleaner.process(&mut full);
                self.loudness.even_out(&mut full, heard);
                clean.copy_from_slice(&full);
            } else {
                let rates = match &mut self.rates {
                    Some(rates) if rates.frames == frames => rates,
                    other => other.insert(Rates::new(frames)),
                };
                rates.up.convert(own, &mut full);
                let heard = cleaner.process(&mut full);
                self.loudness.even_out(&mut full, heard);
                rates.down.convert(&full, clean);
            }
            self.heard = self.heard.saturating_add(1);

            let (raw, cleaned) = if !self.on {
                (1.0, 0.0)
            } else if self.heard > if self.raw == 0.0 { DELAYED } else { SETTLED } {
                (0.0, 1.0)
            } else {
                (self.raw, self.cleaned)
            };
            for channel in sound.chunks_exact_mut(frames) {
                for (i, sample) in channel.iter_mut().enumerate() {
                    let at = (i + 1) as f32 / frames as f32;
                    let part = |from: f32, to: f32| from + (to - from) * at;
                    *sample = *sample * part(self.raw, raw)
                        + clean[i] * FULL_SCALE * part(self.cleaned, cleaned);
                }
            }
            (self.raw, self.cleaned) = (raw, cleaned);

            self.timed += 1;
            self.spent += began.elapsed().min(STALL);
            if self.timed == SECOND {
                let spent = self.spent;
                (self.timed, self.spent) = (0, Duration::ZERO);
                if spent > BUDGET {
                    return Err(format!("a second of sound took {spent:?}"));
                }
            }
            Ok(())
        }
    }

    /// Brings every voice to about the same loudness, as WebRTC's automatic
    /// gain does. That one works before the cleaner and lifts the people
    /// nearby along with the person, so it is off while this is on. This one
    /// goes by the person alone.
    struct Loudness {
        /// Mean power of the person's voice, over the last [`Self::MEMORY`]
        /// frames of it.
        voice: f32,
        frames: f32,
        /// In dB.
        gain: f32,
    }

    impl Loudness {
        const WANTED: f32 = -19.0;
        const LEAST: f32 = -10.0;
        const MOST: f32 = 18.0;
        const MEMORY: f32 = 300.0;
        const STEP: f32 = 0.1;
        /// Fainter than any voice worth lifting, in dBFS.
        const FAINT: f32 = -55.0;
        /// Speech stands out of the noise by this much, in dB.
        const CLEAR: f32 = 5.0;
        const PEAK: f32 = 0.9;

        const fn new() -> Self {
            Self {
                voice: 0.0,
                frames: 0.0,
                gain: 0.0,
            }
        }

        fn even_out(&mut self, sound: &mut [f32], heard: Heard) {
            if !heard.held && heard.level > Self::FAINT && heard.snr > Self::CLEAR {
                self.frames = (self.frames + 1.0).min(Self::MEMORY);
                self.voice += (10f32.powf(heard.level / 10.0) - self.voice) / self.frames;
            }
            let before = self.gain;
            if self.voice > 0.0 {
                let wanted = Self::WANTED - 10.0 * self.voice.log10();
                let wanted = wanted.clamp(Self::LEAST, Self::MOST);
                self.gain += (wanted - self.gain).clamp(-Self::STEP, Self::STEP);
            }
            let peak = sound.iter().fold(0f32, |peak, x| peak.max(x.abs()));
            let most = 20.0 * (Self::PEAK / peak.max(1e-6)).log10();
            // A shout comes down within a millisecond, all else over the frame.
            let ramp = if self.gain > most { 48 } else { sound.len() } as f32;
            self.gain = self.gain.min(most);
            let [from, to] = [before, self.gain].map(|db| 10f32.powf(db / 20.0));
            for (i, x) in sound.iter_mut().enumerate() {
                let at = ((i + 1) as f32 / ramp).min(1.0);
                *x = (*x * (from + (to - from) * at)).clamp(-1.0, 1.0);
            }
        }
    }

    /// To the cleaner's 48 kHz and back, for a microphone that records in
    /// less, as Bluetooth headsets do.
    struct Rates {
        frames: usize,
        up: Resampler,
        down: Resampler,
    }

    impl Rates {
        fn new(frames: usize) -> Self {
            let (up, down) = if frames == 160 { (3, 1) } else { (3, 2) };
            Self {
                frames,
                up: Resampler::new(up, down),
                down: Resampler::new(down, up),
            }
        }
    }

    /// Makes `up` samples out of every `down`, with a windowed sinc.
    struct Resampler {
        up: usize,
        down: usize,
        taps: Vec<f32>,
        /// The end of the sound before, as long as the filter reaches back.
        past: Vec<f32>,
    }

    impl Resampler {
        /// Zero crossings of the sinc on each side.
        const REACH: usize = 16;

        fn new(up: usize, down: usize) -> Self {
            use std::f32::consts::PI;
            let period = up.max(down);
            let half = (Self::REACH * period) as f32;
            let taps: Vec<f32> = (0..2 * Self::REACH * period)
                .map(|i| {
                    let from = i as f32 - half;
                    let x = PI * from / period as f32;
                    let sinc = if from == 0.0 { 1.0 } else { x.sin() / x };
                    let window = 0.5 + 0.5 * (PI * from / half).cos();
                    sinc * window * up as f32 / period as f32
                })
                .collect();
            let past = vec![0.0; taps.len().div_ceil(up)];
            Self {
                up,
                down,
                taps,
                past,
            }
        }

        fn convert(&mut self, sound: &[f32], into: &mut [f32]) {
            let reach = self.past.len();
            self.past.extend_from_slice(sound);
            for (i, sample) in into.iter_mut().enumerate() {
                let at = i * self.down;
                let newest = reach + at / self.up;
                let taps = self.taps.iter().skip(at % self.up).step_by(self.up);
                let sound = self.past[..=newest].iter().rev();
                *sample = taps.zip(sound).map(|(tap, x)| tap * x).sum();
            }
            self.past.drain(..sound.len());
        }
    }

    #[cfg(test)]
    mod tests {
        use super::*;

        fn tone(at: usize, rate: usize) -> f32 {
            (at as f32 * 440.0 * std::f32::consts::TAU / rate as f32).sin() * 0.3
        }

        fn level(sound: &[f32]) -> f32 {
            (sound.iter().map(|x| x * x).sum::<f32>() / sound.len() as f32).sqrt()
        }

        #[test]
        fn a_narrow_microphone_survives_the_way_up_and_back() {
            for frames in [160, 320] {
                let mut rates = Rates::new(frames);
                let mut back = Vec::new();
                for frame in 0..20 {
                    let sound: Vec<f32> = (0..frames)
                        .map(|i| tone(frame * frames + i, frames * 100))
                        .collect();
                    let (mut full, mut out) = ([0.0; FRAME], vec![0.0; frames]);
                    rates.up.convert(&sound, &mut full);
                    rates.down.convert(&full, &mut out);
                    back.extend(out);
                }
                let delay = 2 * Resampler::REACH;
                for (i, sample) in back.iter().enumerate().skip(4 * delay) {
                    let wanted = tone(i - delay, frames * 100);
                    assert!((sample - wanted).abs() < 0.005, "{frames}: {i}");
                }
            }
        }

        #[test]
        fn lifts_a_quiet_voice_and_not_the_one_behind_it() {
            let mut loudness = Loudness::new();
            let mut say = |amplitude: f32, held: bool| {
                let mut sound = [0.0; FRAME];
                for (i, x) in sound.iter_mut().enumerate() {
                    *x = tone(i, FRAME * 100) / 0.3 * amplitude;
                }
                let heard = Heard {
                    level: 20.0 * level(&sound).log10(),
                    snr: 20.0,
                    held,
                };
                loudness.even_out(&mut sound, heard);
                assert!(sound.iter().all(|x| x.abs() <= 1.0));
                20.0 * level(&sound).log10()
            };
            let lifted = (0..300).map(|_| say(0.03, false)).last().unwrap();
            assert!((lifted - Loudness::WANTED).abs() < 0.5, "{lifted}");
            // 20 dB weaker, and stays so.
            let behind = (0..300).map(|_| say(0.003, true)).last().unwrap();
            assert!((lifted - behind - 20.0).abs() < 0.5, "{behind}");
            // Suddenly loud, and not beyond full scale.
            assert!(say(0.9, false) < -2.0);
        }

        fn stage() -> Stage {
            let mut stage = Stage::new();
            stage.start(Some(Cleaner::new(MODEL).unwrap()), Strength::Standard);
            stage
        }

        /// A frame of a steady rumble that is no voice.
        fn noise(seed: &mut u32, samples: usize) -> Vec<f32> {
            (0..samples)
                .map(|_| {
                    *seed = seed.wrapping_mul(1664525).wrapping_add(1013904223);
                    (*seed as i32 as f32 / i32::MAX as f32) * 1000.0
                })
                .collect()
        }

        #[test]
        fn cleans_every_format_webrtc_records_in() {
            for (frames, channels) in [(160, 1), (320, 1), (480, 1), (480, 2)] {
                let (mut stage, mut seed) = (stage(), 1);
                let mut end = Vec::new();
                for _ in 0..150 {
                    end = noise(&mut seed, frames * channels);
                    stage.hear(&mut end, frames).unwrap();
                    // A debug build of the model is slow.
                    stage.spent = Duration::ZERO;
                }
                assert!(level(&end) < 60.0, "{frames}: {}", level(&end));
                assert_eq!(end[..frames], end[frames * (channels - 1)..]);
            }
        }

        #[test]
        fn takes_over_and_lets_go_without_a_gap() {
            let mut stage = stage();
            stage.on = false;
            let mut seed = 1;
            let mut hear = |stage: &mut Stage| {
                let own = noise(&mut seed, FRAME);
                let mut sound = own.clone();
                stage.hear(&mut sound, FRAME).unwrap();
                (own, sound)
            };
            let (own, sound) = hear(&mut stage);
            assert_eq!(own, sound);
            stage.on = true;
            for _ in 0..SETTLED {
                let (own, sound) = hear(&mut stage);
                assert_eq!(own, sound);
            }
            hear(&mut stage);
            assert_eq!((stage.raw, stage.cleaned), (0.0, 1.0));
            stage.on = false;
            hear(&mut stage);
            let (own, sound) = hear(&mut stage);
            assert_eq!(own, sound);
        }

        #[test]
        fn after_a_pause_nothing_goes_out_uncleaned() {
            let mut stage = stage();
            let mut seed = 1;
            for _ in 0..DELAYED {
                let mut sound = noise(&mut seed, FRAME);
                stage.hear(&mut sound, FRAME).unwrap();
                assert_eq!(level(&sound), 0.0);
            }
        }

        #[test]
        fn leaves_a_format_it_does_not_know_alone() {
            let mut stage = stage();
            let own = noise(&mut 1, 441);
            let mut sound = own.clone();
            assert!(stage.hear(&mut sound, 441).is_err());
            assert_eq!(own, sound);
        }

        #[test]
        fn gives_up_when_it_is_too_slow() {
            let (mut stage, mut seed) = (stage(), 1);
            stage.hear(&mut noise(&mut seed, FRAME), FRAME).unwrap();
            stage.spent = BUDGET;
            let gave_up =
                (1..SECOND).any(|_| stage.hear(&mut noise(&mut seed, FRAME), FRAME).is_err());
            assert!(gave_up);
        }
    }
}
