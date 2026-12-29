//! From one sample rate to another, 10 ms at a time.

/// Makes `up` samples out of every `down`, with a windowed sinc.
pub(crate) struct Resampler {
    up: usize,
    down: usize,
    taps: Vec<f32>,
    /// The end of the sound before, as long as the filter reaches back.
    past: Vec<f32>,
}

impl Resampler {
    /// Zero crossings of the sinc on each side.
    pub(crate) const REACH: usize = 16;

    pub(crate) fn new(up: usize, down: usize) -> Self {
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

    pub(crate) fn convert(&mut self, sound: &[f32], into: &mut [f32]) {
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
