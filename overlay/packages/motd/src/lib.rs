//! Core MOTD rendering, system status collection, and Slurm cluster reporting.

mod rainbow;
mod slurm;
mod system;

use anyhow::Context as _;
use std::fmt::Write as _;

/// Runtime options controlling MOTD output.
#[derive(Debug, Clone)]
pub struct MotdOptions {
    /// Whether to print the rainbow-colored group banner.
    pub logo: bool,
    /// Optional path to a custom ASCII banner file (defaults to the embedded group banner).
    pub logo_path: Option<std::path::PathBuf>,
}

/// Collect local system metrics and Slurm cluster status, then render the full MOTD string.
pub fn render(options: &MotdOptions) -> anyhow::Result<String> {
    let mut out = String::new();

    if options.logo {
        let banner = match &options.logo_path {
            Some(path) => std::fs::read_to_string(path)
                .with_context(|| format!("failed to read logo file {}", path.display()))?,
            None => rainbow::DEFAULT_BANNER.to_owned(),
        };
        let seed = rainbow::random_seed();
        out.push_str(&rainbow::colorize(
            &banner,
            seed,
            rainbow::DEFAULT_SPREAD,
            rainbow::DEFAULT_FREQ,
        ));
        out.push('\n');
    }

    let sys = system::collect();
    let local_host = system::local_hostname();
    let local_cpu = system::local_cpu_model();
    let slurm_status = slurm::query_nodes(local_host.as_deref(), local_cpu.as_deref());

    out.push_str(&format_report(&sys, &slurm_status));
    Ok(out)
}

/// Format the system info and Slurm node sections into a clean ANSI-styled terminal report.
fn format_report(sys: &system::SystemInfo, slurm_status: &slurm::SlurmQuery) -> String {
    let mut out = String::new();

    let _ = writeln!(out, "\x1b[1;36mSystem Info\x1b[0m");
    match (sys.boot_time, sys.uptime_secs) {
        (Some(boot), Some(up)) => {
            let _ = writeln!(
                out,
                "  Booted      : {} (up {})",
                boot.format("%Y-%m-%d %H:%M:%S %:z"),
                system::format_uptime(up)
            );
        }
        _ => {
            let _ = writeln!(out, "  Booted      : unknown");
        }
    }

    match sys.rebuild_time {
        Some(ts) => {
            let _ = writeln!(
                out,
                "  Last Rebuild: {}",
                ts.format("%Y-%m-%d %H:%M:%S %:z")
            );
        }
        None => {
            let _ = writeln!(out, "  Last Rebuild: unknown");
        }
    }

    match &sys.root_disk {
        Some(disk) => {
            let _ = writeln!(
                out,
                "  Disk (/)    : {} / {} ({:.1}% used, {} avail)",
                system::format_bytes(disk.used_bytes),
                system::format_bytes(disk.total_bytes),
                disk.used_percent(),
                system::format_bytes(disk.avail_bytes)
            );
        }
        None => {
            let _ = writeln!(out, "  Disk (/)    : unknown");
        }
    }

    out.push('\n');
    let _ = writeln!(out, "\x1b[1;36mSlurm Cluster\x1b[0m");
    match slurm_status {
        slurm::SlurmQuery::Unavailable(reason) => {
            let _ = writeln!(out, "  Unavailable ({reason})");
        }
        slurm::SlurmQuery::Nodes(nodes) if nodes.is_empty() => {
            let _ = writeln!(out, "  No nodes reported");
        }
        slurm::SlurmQuery::Nodes(nodes) => {
            for node in nodes {
                format_node(&mut out, node);
            }
        }
    }

    out
}

/// Append a single Slurm node's CPU and GPU summary lines to `out`.
fn format_node(out: &mut String, node: &slurm::NodeStatus) {
    let host_suffix = match &node.host_name {
        Some(host) if host != &node.name => format!(" ({host})"),
        _ => String::new(),
    };
    let state_color = state_ansi_color(&node.state);
    let _ = writeln!(
        out,
        "  \x1b[1m{}\x1b[0m{} [{state_color}{}\x1b[0m]",
        node.name, host_suffix, node.state
    );
    let _ = writeln!(
        out,
        "    CPU: {} | idle: \x1b[32m{}\x1b[0m, alloc: \x1b[33m{}\x1b[0m (total: {})",
        node.cpu_model, node.cpu_idle, node.cpu_alloc, node.cpu_total
    );

    if node.gpus.is_empty() {
        let _ = writeln!(out, "    GPU: none");
    } else {
        let mut gpu_parts = Vec::with_capacity(node.gpus.len());
        for (idx, gpu) in node.gpus.iter().enumerate() {
            let status = if gpu.occupied {
                "\x1b[31moccupied\x1b[0m"
            } else {
                "\x1b[32mfree\x1b[0m"
            };
            gpu_parts.push(format!("#{idx} {} [{status}]", gpu.model));
        }
        let _ = writeln!(out, "    GPU: {}", gpu_parts.join(", "));
    }
}

/// Choose an ANSI color code for a Slurm node state string.
fn state_ansi_color(state: &str) -> &'static str {
    let upper = state.to_ascii_uppercase();
    if upper.contains("DOWN") || upper.contains("FAIL") || upper.contains("DRAIN") {
        "\x1b[31m"
    } else if upper.contains("ALLOC") {
        "\x1b[33m"
    } else if upper.contains("MIX") {
        "\x1b[36m"
    } else if upper.contains("IDLE") {
        "\x1b[32m"
    } else {
        "\x1b[37m"
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn format_report_renders_system_and_slurm_sections() {
        let sys = system::SystemInfo {
            boot_time: None,
            uptime_secs: None,
            rebuild_time: None,
            root_disk: Some(system::DiskUsage {
                total_bytes: 100 * 1024 * 1024 * 1024,
                used_bytes: 25 * 1024 * 1024 * 1024,
                avail_bytes: 75 * 1024 * 1024 * 1024,
            }),
        };
        let nodes = slurm::SlurmQuery::Nodes(vec![slurm::NodeStatus {
            name: "n0".to_owned(),
            host_name: Some("srv2-node0".to_owned()),
            state: "MIXED".to_owned(),
            cpu_model: "Intel Xeon".to_owned(),
            cpu_alloc: 8,
            cpu_idle: 24,
            cpu_total: 32,
            gpus: vec![
                slurm::GpuSlot {
                    model: "3090".to_owned(),
                    occupied: false,
                },
                slurm::GpuSlot {
                    model: "4090".to_owned(),
                    occupied: true,
                },
            ],
        }]);

        let report = format_report(&sys, &nodes);
        assert!(report.contains("System Info"));
        assert!(report.contains("25.0 GiB / 100.0 GiB (25.0% used, 75.0 GiB avail)"));
        assert!(report.contains("n0"));
        assert!(report.contains("srv2-node0"));
        assert!(report.contains("Intel Xeon"));
        assert!(report.contains("3090"));
        assert!(report.contains("4090"));
        assert!(report.contains("free"));
        assert!(report.contains("occupied"));
    }

    #[test]
    fn format_report_handles_missing_slurm_gracefully() {
        let sys = system::SystemInfo {
            boot_time: None,
            uptime_secs: None,
            rebuild_time: None,
            root_disk: None,
        };
        let report = format_report(
            &sys,
            &slurm::SlurmQuery::Unavailable("scontrol not found".to_owned()),
        );
        assert!(report.contains("Unavailable (scontrol not found)"));
    }
}
