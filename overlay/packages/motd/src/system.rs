//! Local system information collection (boot time, NixOS last rebuild time, root disk usage).

use anyhow::Context as _;
use chrono::{DateTime, Local};

/// Candidate symlinks for detecting the last NixOS system rebuild timestamp.
///
/// `/nix/var/nix/profiles/system` is checked first because `/run/current-system` is recreated on
/// every boot; both are inspected via `symlink_metadata` so Nix store's normalized epoch mtime is
/// not read.
const REBUILD_PATHS: [&str; 2] = ["/nix/var/nix/profiles/system", "/run/current-system"];

/// Aggregated local system status shown in the MOTD.
#[derive(Debug, Clone, PartialEq, Eq)]
pub(crate) struct SystemInfo {
    /// Local wall-clock timestamp when the machine booted.
    pub(crate) boot_time: Option<DateTime<Local>>,
    /// Elapsed uptime in whole seconds.
    pub(crate) uptime_secs: Option<u64>,
    /// Local wall-clock timestamp of the most recent NixOS rebuild.
    pub(crate) rebuild_time: Option<DateTime<Local>>,
    /// Root filesystem (`/`) usage statistics.
    pub(crate) root_disk: Option<DiskUsage>,
}

/// Filesystem capacity and usage counters in bytes.
#[derive(Debug, Clone, PartialEq, Eq)]
pub(crate) struct DiskUsage {
    /// Total filesystem capacity in bytes.
    pub(crate) total_bytes: u64,
    /// Used space in bytes (`total - free`).
    pub(crate) used_bytes: u64,
    /// Space available to unprivileged users in bytes.
    pub(crate) avail_bytes: u64,
}

impl DiskUsage {
    /// Compute the used percentage in `[0.0, 100.0]`.
    pub(crate) fn used_percent(&self) -> f64 {
        if self.total_bytes == 0 {
            0.0
        } else {
            (self.used_bytes as f64 / self.total_bytes as f64) * 100.0
        }
    }
}

/// Collect boot time, uptime, NixOS rebuild time, and `/` disk usage.
pub(crate) fn collect() -> SystemInfo {
    let uptime_secs = read_uptime_secs("/proc/uptime").ok();
    let boot_time = uptime_secs.map(|secs| Local::now() - chrono::Duration::seconds(secs as i64));
    let rebuild_time = detect_rebuild_time(&REBUILD_PATHS);
    let root_disk = read_disk_usage("/").ok();

    SystemInfo {
        boot_time,
        uptime_secs,
        rebuild_time,
        root_disk,
    }
}

/// Parse uptime in whole seconds from a `/proc/uptime`-formatted file.
pub(crate) fn read_uptime_secs(path: &str) -> anyhow::Result<u64> {
    let content = std::fs::read_to_string(path)
        .with_context(|| format!("failed to read uptime from {path}"))?;
    parse_uptime_secs(&content)
}

/// Parse the first floating-point uptime field from `/proc/uptime` text.
pub(crate) fn parse_uptime_secs(content: &str) -> anyhow::Result<u64> {
    let first = content
        .split_whitespace()
        .next()
        .context("uptime file is empty")?;
    let secs: f64 = first
        .parse()
        .with_context(|| format!("invalid uptime value: {first}"))?;
    if !secs.is_finite() || secs < 0.0 {
        anyhow::bail!("non-finite or negative uptime value: {first}");
    }
    Ok(secs.floor() as u64)
}

/// Return the symlink modification timestamp of the first existing path in `candidates`.
///
/// Timestamps at or before `UNIX_EPOCH + 1s` (such as normalized `/nix/store` entries) are skipped.
pub(crate) fn detect_rebuild_time(candidates: &[&str]) -> Option<DateTime<Local>> {
    for path in candidates {
        if let Ok(meta) = std::fs::symlink_metadata(path)
            && let Ok(modified) = meta.modified()
            && modified
                .duration_since(std::time::UNIX_EPOCH)
                .is_ok_and(|d| d.as_secs() > 1)
        {
            return Some(DateTime::<Local>::from(modified));
        }
    }
    None
}

/// Query filesystem usage for `mount_point` via `libc::statvfs`.
pub(crate) fn read_disk_usage(mount_point: &str) -> anyhow::Result<DiskUsage> {
    let c_path = std::ffi::CString::new(mount_point)
        .with_context(|| format!("mount point contains interior NUL: {mount_point}"))?;
    let mut stat: libc::statvfs = unsafe { std::mem::zeroed() };
    let rc = unsafe { libc::statvfs(c_path.as_ptr(), &mut stat) };
    if rc != 0 {
        return Err(std::io::Error::last_os_error())
            .with_context(|| format!("statvfs failed for {mount_point}"));
    }

    let frsize = if stat.f_frsize > 0 {
        stat.f_frsize
    } else {
        stat.f_bsize
    };
    let total_bytes = stat.f_blocks.saturating_mul(frsize);
    let free_bytes = stat.f_bfree.saturating_mul(frsize);
    let avail_bytes = stat.f_bavail.saturating_mul(frsize);
    let used_bytes = total_bytes.saturating_sub(free_bytes);

    Ok(DiskUsage {
        total_bytes,
        used_bytes,
        avail_bytes,
    })
}

/// Format an elapsed duration in seconds as a concise human-readable string (e.g. `2d 5h 12m`).
pub(crate) fn format_uptime(total_secs: u64) -> String {
    let days = total_secs / 86_400;
    let hours = (total_secs % 86_400) / 3_600;
    let minutes = (total_secs % 3_600) / 60;

    if days > 0 {
        format!("{days}d {hours}h {minutes}m")
    } else if hours > 0 {
        format!("{hours}h {minutes}m")
    } else if minutes > 0 {
        format!("{minutes}m")
    } else {
        format!("{total_secs}s")
    }
}

/// Format a byte count using binary IEC units (`B`, `KiB`, `MiB`, `GiB`, `TiB`).
pub(crate) fn format_bytes(bytes: u64) -> String {
    const UNITS: [&str; 5] = ["B", "KiB", "MiB", "GiB", "TiB"];
    let mut value = bytes as f64;
    let mut idx = 0;
    while value >= 1024.0 && idx + 1 < UNITS.len() {
        value /= 1024.0;
        idx += 1;
    }
    if idx == 0 {
        format!("{bytes} {}", UNITS[idx])
    } else {
        format!("{value:.1} {}", UNITS[idx])
    }
}

/// Read the local CPU model name from `/proc/cpuinfo` (if available).
pub(crate) fn local_cpu_model() -> Option<String> {
    let content = std::fs::read_to_string("/proc/cpuinfo").ok()?;
    parse_cpuinfo_model(&content)
}

/// Extract the first `model name` entry from `/proc/cpuinfo` text.
pub(crate) fn parse_cpuinfo_model(content: &str) -> Option<String> {
    for line in content.lines() {
        if let Some((key, value)) = line.split_once(':')
            && key.trim().eq_ignore_ascii_case("model name")
        {
            let cleaned = value.trim();
            if !cleaned.is_empty() {
                return Some(cleaned.to_owned());
            }
        }
    }
    None
}

/// Return the local short hostname for matching against Slurm node names.
pub(crate) fn local_hostname() -> Option<String> {
    let raw = std::fs::read_to_string("/proc/sys/kernel/hostname").ok()?;
    let trimmed = raw.trim();
    if trimmed.is_empty() {
        None
    } else {
        Some(trimmed.to_owned())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn parse_uptime_secs_extracts_integer_seconds() {
        assert_eq!(parse_uptime_secs("12345.67 98765.43\n").unwrap(), 12345);
        assert!(parse_uptime_secs("").is_err());
        assert!(parse_uptime_secs("-5.0 0.0").is_err());
    }

    #[test]
    fn format_uptime_covers_units() {
        assert_eq!(format_uptime(42), "42s");
        assert_eq!(format_uptime(125), "2m");
        assert_eq!(format_uptime(3_660), "1h 1m");
        assert_eq!(format_uptime(90_061), "1d 1h 1m");
    }

    #[test]
    fn format_bytes_scales_iec_units() {
        assert_eq!(format_bytes(512), "512 B");
        assert_eq!(format_bytes(1024), "1.0 KiB");
        assert_eq!(format_bytes(1536 * 1024 * 1024), "1.5 GiB");
    }

    #[test]
    fn disk_usage_percent_handles_zero_total() {
        let empty = DiskUsage {
            total_bytes: 0,
            used_bytes: 0,
            avail_bytes: 0,
        };
        assert_eq!(empty.used_percent(), 0.0);

        let half = DiskUsage {
            total_bytes: 200,
            used_bytes: 50,
            avail_bytes: 150,
        };
        assert!((half.used_percent() - 25.0).abs() < 1e-9);
    }

    #[test]
    fn parse_cpuinfo_model_finds_model_name() {
        let sample = "processor\t: 0\nvendor_id\t: GenuineIntel\nmodel name\t: Intel(R) Xeon(R) Gold 6248R CPU @ 3.00GHz\n";
        assert_eq!(
            parse_cpuinfo_model(sample).as_deref(),
            Some("Intel(R) Xeon(R) Gold 6248R CPU @ 3.00GHz")
        );
        assert_eq!(parse_cpuinfo_model("processor : 0\n"), None);
    }
}
