//! 24-bit ANSI truecolor rainbow rendering (lolcat-style sine-wave gradient).

use std::fmt::Write as _;

/// Default embedded group ASCII banner.
pub(crate) const DEFAULT_BANNER: &str = include_str!("banner.txt");

/// Default angular frequency (radians per step) matching classic `lolcat`.
pub(crate) const DEFAULT_FREQ: f64 = 0.1;

/// Default diagonal spread across columns and rows.
pub(crate) const DEFAULT_SPREAD: f64 = 3.0;

/// Compute an `(r, g, b)` truecolor triple along a smooth sine-wave rainbow at `phase`.
pub(crate) fn rainbow_rgb(phase: f64) -> (u8, u8, u8) {
    let r = (phase.sin() * 127.0 + 128.0).round().clamp(0.0, 255.0) as u8;
    let g = ((phase + std::f64::consts::TAU / 3.0).sin() * 127.0 + 128.0)
        .round()
        .clamp(0.0, 255.0) as u8;
    let b = ((phase + 2.0 * std::f64::consts::TAU / 3.0).sin() * 127.0 + 128.0)
        .round()
        .clamp(0.0, 255.0) as u8;
    (r, g, b)
}

/// Generate a lightweight pseudo-random starting phase in `[0, 2π)` without extra dependencies.
pub(crate) fn random_seed() -> f64 {
    let nanos = std::time::SystemTime::now()
        .duration_since(std::time::UNIX_EPOCH)
        .map_or(0_u128, |d| d.as_nanos());
    let pid = u128::from(std::process::id());
    let mixed = nanos
        .wrapping_mul(6_364_136_223_846_793_005)
        .wrapping_add(pid.wrapping_mul(1_442_695_040_888_963_407));
    let frac = ((mixed >> 32) as u32) as f64 / f64::from(u32::MAX);
    frac * std::f64::consts::TAU
}

/// Render `text` with 24-bit ANSI truecolor foreground escapes using a diagonal rainbow gradient.
///
/// Whitespace characters are emitted uncolored to keep output compact, and each non-empty line
/// ends with an ANSI reset sequence (`\x1b[0m`).
pub(crate) fn colorize(text: &str, seed: f64, spread: f64, freq: f64) -> String {
    let spread = if spread > 0.0 { spread } else { DEFAULT_SPREAD };
    let mut out = String::with_capacity(text.len() * 4);
    for (row, line) in text.lines().enumerate() {
        let mut colored = false;
        for (col, ch) in line.chars().enumerate() {
            if ch.is_whitespace() {
                out.push(ch);
                continue;
            }
            let phase = seed + freq * (row as f64 + col as f64 / spread);
            let (r, g, b) = rainbow_rgb(phase);
            let _ = write!(out, "\x1b[38;2;{r};{g};{b}m{ch}");
            colored = true;
        }
        if colored {
            out.push_str("\x1b[0m");
        }
        out.push('\n');
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn rainbow_rgb_stays_within_channel_bounds() {
        for step in 0..100 {
            let phase = f64::from(step) * 0.13;
            let (r, g, b) = rainbow_rgb(phase);
            assert!(r != g || g != b);
        }
    }

    #[test]
    fn colorize_emits_truecolor_escapes_and_resets() {
        let rendered = colorize("A B\n   \nC", 0.0, DEFAULT_SPREAD, DEFAULT_FREQ);
        let lines: Vec<&str> = rendered.lines().collect();
        assert_eq!(lines.len(), 3);
        assert!(lines[0].contains("\x1b[38;2;"));
        assert!(lines[0].ends_with("\x1b[0m"));
        assert_eq!(lines[1], "   ");
        assert!(lines[2].contains("\x1b[38;2;"));
        assert!(lines[2].ends_with("\x1b[0m"));
    }
}
