//! Slurm node CPU and GPU status querying and parsing (`scontrol show nodes -o`).

use std::collections::BTreeMap;

/// Per-card GPU occupancy entry expanded from Slurm GRES/TRES fields.
#[derive(Debug, Clone, PartialEq, Eq)]
pub(crate) struct GpuSlot {
    /// GPU model name as configured in Slurm (e.g. `3090`, `4090`, `a30`, or `gpu`).
    pub(crate) model: String,
    /// `true` when the card is currently allocated to a job.
    pub(crate) occupied: bool,
}

/// Parsed CPU and GPU summary for a single Slurm compute node.
#[derive(Debug, Clone, PartialEq, Eq)]
pub(crate) struct NodeStatus {
    /// Slurm `NodeName` (e.g. `n0`, `n1`, `n2`).
    pub(crate) name: String,
    /// Slurm `NodeHostName` (e.g. `srv2-node0`), if present.
    pub(crate) host_name: Option<String>,
    /// Slurm node state (e.g. `IDLE`, `MIXED`, `ALLOCATED`, `DOWN`).
    pub(crate) state: String,
    /// Human-readable CPU model or architecture/topology fallback.
    pub(crate) cpu_model: String,
    /// Number of allocated/occupied CPU cores (`CPUAlloc`).
    pub(crate) cpu_alloc: u32,
    /// Number of idle CPU cores (`CPUEfctv`/`CPUTot` minus `CPUAlloc`).
    pub(crate) cpu_idle: u32,
    /// Total effective CPU cores (`CPUEfctv` or `CPUTot`).
    pub(crate) cpu_total: u32,
    /// Per-card GPU occupancy list.
    pub(crate) gpus: Vec<GpuSlot>,
}

/// Outcome of querying Slurm for cluster node status.
#[derive(Debug, Clone, PartialEq, Eq)]
pub(crate) enum SlurmQuery {
    /// Successfully queried one or more nodes.
    Nodes(Vec<NodeStatus>),
    /// `scontrol` is not installed or Slurm is unavailable on this host.
    Unavailable(String),
}

/// Query Slurm nodes via `scontrol show nodes -o`, enriching the local node's CPU model from
/// `/proc/cpuinfo` when Slurm does not advertise one.
pub(crate) fn query_nodes(local_host: Option<&str>, local_cpu: Option<&str>) -> SlurmQuery {
    let output = match std::process::Command::new("scontrol")
        .args(["show", "nodes", "-o"])
        .output()
    {
        Ok(out) => out,
        Err(err) if err.kind() == std::io::ErrorKind::NotFound => {
            return SlurmQuery::Unavailable("scontrol not found".to_owned());
        }
        Err(err) => {
            return SlurmQuery::Unavailable(format!("failed to run scontrol: {err}"));
        }
    };

    if !output.status.success() {
        let stderr = String::from_utf8_lossy(&output.stderr).trim().to_owned();
        let reason = if stderr.is_empty() {
            format!("scontrol exited with {}", output.status)
        } else {
            stderr
        };
        return SlurmQuery::Unavailable(reason);
    }

    let stdout = String::from_utf8_lossy(&output.stdout);
    SlurmQuery::Nodes(parse_scontrol_nodes(&stdout, local_host, local_cpu))
}

/// Parse the full stdout of `scontrol show nodes -o` into a list of [`NodeStatus`] records.
pub(crate) fn parse_scontrol_nodes(
    output: &str,
    local_host: Option<&str>,
    local_cpu: Option<&str>,
) -> Vec<NodeStatus> {
    output
        .lines()
        .filter_map(|line| parse_node_line(line, local_host, local_cpu))
        .collect()
}

/// Parse a single one-line `scontrol show nodes -o` record.
pub(crate) fn parse_node_line(
    line: &str,
    local_host: Option<&str>,
    local_cpu: Option<&str>,
) -> Option<NodeStatus> {
    let trimmed = line.trim();
    if trimmed.is_empty() {
        return None;
    }

    let fields = split_scontrol_fields(trimmed);
    let name = fields.get("NodeName")?.clone();
    if name.is_empty() {
        return None;
    }

    let host_name = fields
        .get("NodeHostName")
        .filter(|v| !is_null_field(v))
        .cloned();
    let state = fields
        .get("State")
        .filter(|v| !v.is_empty())
        .cloned()
        .unwrap_or_else(|| "UNKNOWN".to_owned());

    let cpu_alloc = parse_u32(fields.get("CPUAlloc")).unwrap_or(0);
    let cpu_tot = parse_u32(fields.get("CPUEfctv"))
        .filter(|&v| v > 0)
        .or_else(|| parse_u32(fields.get("CPUTot")))
        .unwrap_or(cpu_alloc);
    let cpu_idle = cpu_tot.saturating_sub(cpu_alloc);

    let cpu_model = resolve_cpu_model(&fields, &name, host_name.as_deref(), local_host, local_cpu);
    let gpus = parse_gpu_slots(&fields);

    Some(NodeStatus {
        name,
        host_name,
        state,
        cpu_model,
        cpu_alloc,
        cpu_idle,
        cpu_total: cpu_tot,
        gpus,
    })
}

/// Split a one-line `scontrol` record into `Key -> Value` pairs.
///
/// Values such as `OS=Linux 7.3.6 #1-NixOS ...` contain spaces; any whitespace-delimited token
/// without a leading valid `Key=` prefix is appended to the previous field's value.
fn split_scontrol_fields(line: &str) -> BTreeMap<String, String> {
    let mut map: BTreeMap<String, String> = BTreeMap::new();
    let mut last_key: Option<String> = None;

    for token in line.split_whitespace() {
        if let Some((key, value)) = token.split_once('=')
            && is_scontrol_key(key)
        {
            map.insert(key.to_owned(), value.to_owned());
            last_key = Some(key.to_owned());
        } else if let Some(prev_key) = &last_key
            && let Some(prev_val) = map.get_mut(prev_key)
        {
            if !prev_val.is_empty() {
                prev_val.push(' ');
            }
            prev_val.push_str(token);
        }
    }

    map
}

/// Return `true` if `key` looks like a valid Slurm `scontrol` attribute identifier.
fn is_scontrol_key(key: &str) -> bool {
    !key.is_empty()
        && key.bytes().all(|b| b.is_ascii_alphanumeric() || b == b'_')
        && key.as_bytes()[0].is_ascii_alphabetic()
}

/// Return `true` for empty or Slurm `(null)` / `N/A` placeholder values.
fn is_null_field(value: &str) -> bool {
    let v = value.trim();
    v.is_empty() || v == "(null)" || v.eq_ignore_ascii_case("N/A")
}

/// Parse an optional string field as `u32`.
fn parse_u32(value: Option<&String>) -> Option<u32> {
    value?.trim().parse::<u32>().ok()
}

/// Determine the best available CPU model label for a Slurm node.
///
/// Resolution order:
/// 1. Explicit `cpu=...` / `cpu_model=...` feature in `ActiveFeatures` or `AvailableFeatures`.
/// 2. Local `/proc/cpuinfo` `model name` when the node matches the current host.
/// 3. Clean architecture + topology fallback (e.g. `x86_64 (2S×28C×2T)`).
fn resolve_cpu_model(
    fields: &BTreeMap<String, String>,
    node_name: &str,
    host_name: Option<&str>,
    local_host: Option<&str>,
    local_cpu: Option<&str>,
) -> String {
    for feature_key in ["ActiveFeatures", "AvailableFeatures"] {
        if let Some(raw) = fields.get(feature_key)
            && !is_null_field(raw)
        {
            for item in raw.split(',') {
                let item = item.trim();
                if let Some(model) = item
                    .strip_prefix("cpu=")
                    .or_else(|| item.strip_prefix("cpu_model="))
                    .or_else(|| item.strip_prefix("cpu:"))
                    && !model.is_empty()
                {
                    return model.to_owned();
                }
            }
        }
    }

    let is_local =
        local_host.is_some_and(|lh| lh == node_name || host_name.is_some_and(|hn| hn == lh));
    if is_local && let Some(model) = local_cpu {
        return model.to_owned();
    }

    let arch = fields
        .get("Arch")
        .filter(|v| !is_null_field(v))
        .map(String::as_str)
        .unwrap_or("unknown");
    let sockets = parse_u32(fields.get("Sockets"));
    let cores = parse_u32(fields.get("CoresPerSocket"));
    let threads = parse_u32(fields.get("ThreadsPerCore"));
    match (sockets, cores, threads) {
        (Some(s), Some(c), Some(t)) => format!("{arch} ({s}S×{c}C×{t}T)"),
        (Some(s), Some(c), None) => format!("{arch} ({s}S×{c}C)"),
        _ => arch.to_owned(),
    }
}

/// Expand per-card GPU occupancy from `Gres`/`CfgTRES` (configured) and `GresUsed`/`AllocTRES`
/// (allocated).
fn parse_gpu_slots(fields: &BTreeMap<String, String>) -> Vec<GpuSlot> {
    let mut total_by_model = parse_gres_gpu_counts(fields.get("Gres").map(String::as_str));
    if total_by_model.is_empty() {
        total_by_model = parse_tres_gpu_counts(fields.get("CfgTRES").map(String::as_str));
    }
    if total_by_model.is_empty() {
        return Vec::new();
    }

    let used_by_model = {
        let from_gres = parse_gres_gpu_counts(fields.get("GresUsed").map(String::as_str));
        if !from_gres.is_empty() {
            from_gres
        } else {
            parse_tres_gpu_counts(fields.get("AllocTRES").map(String::as_str))
        }
    };

    let generic_used = used_by_model.get("gpu").copied().unwrap_or(0);
    let has_specific_used = used_by_model.keys().any(|k| k != "gpu");
    let mut remaining_generic = if has_specific_used { 0 } else { generic_used };

    let mut slots = Vec::new();
    for (model, total) in total_by_model {
        let specific_used = if model == "gpu" {
            generic_used
        } else {
            used_by_model.get(&model).copied().unwrap_or(0)
        };
        let used = if specific_used > 0 {
            specific_used.min(total)
        } else if remaining_generic > 0 {
            let take = remaining_generic.min(total);
            remaining_generic -= take;
            take
        } else {
            0
        };

        for idx in 0..total {
            slots.push(GpuSlot {
                model: model.clone(),
                occupied: idx < used,
            });
        }
    }

    slots
}

/// Parse `Gres` or `GresUsed` strings such as `gpu:3090:1,gpu:4090:1` or `gpu:a30:2(IDX:0-1)`.
fn parse_gres_gpu_counts(raw: Option<&str>) -> BTreeMap<String, u32> {
    let mut counts: BTreeMap<String, u32> = BTreeMap::new();
    let Some(raw) = raw else {
        return counts;
    };
    if is_null_field(raw) {
        return counts;
    }

    for entry in raw.split(',') {
        let cleaned = strip_parens(entry.trim());
        let parts: Vec<&str> = cleaned.split(':').collect();
        if parts.first().copied() != Some("gpu") {
            continue;
        }
        match parts.as_slice() {
            ["gpu", count_str] => {
                if let Ok(count) = count_str.parse::<u32>() {
                    *counts.entry("gpu".to_owned()).or_insert(0) += count;
                }
            }
            ["gpu", model, count_str] => {
                if let Ok(count) = count_str.parse::<u32>() {
                    let key = if model.is_empty() { "gpu" } else { *model };
                    *counts.entry(key.to_owned()).or_insert(0) += count;
                }
            }
            _ => {}
        }
    }

    counts
}

/// Parse `CfgTRES` or `AllocTRES` strings such as `cpu=32,mem=80G,gres/gpu=2,gres/gpu:3090=1,gres/gpu:4090=1`.
fn parse_tres_gpu_counts(raw: Option<&str>) -> BTreeMap<String, u32> {
    let mut specific: BTreeMap<String, u32> = BTreeMap::new();
    let mut generic_total: Option<u32> = None;

    let Some(raw) = raw else {
        return specific;
    };
    if is_null_field(raw) {
        return specific;
    }

    for entry in raw.split(',') {
        let Some((key, val)) = entry.trim().split_once('=') else {
            continue;
        };
        let Ok(count) = val.parse::<u32>() else {
            continue;
        };
        if key == "gres/gpu" {
            generic_total = Some(count);
        } else if let Some(model) = key.strip_prefix("gres/gpu:")
            && !model.is_empty()
        {
            *specific.entry(model.to_owned()).or_insert(0) += count;
        }
    }

    if !specific.is_empty() {
        specific
    } else if let Some(total) = generic_total {
        let mut fallback = BTreeMap::new();
        if total > 0 {
            fallback.insert("gpu".to_owned(), total);
        }
        fallback
    } else {
        specific
    }
}

/// Strip trailing parenthesized annotations like `(S:0-1)` or `(IDX:0-1)` from a GRES token.
fn strip_parens(token: &str) -> &str {
    token.split('(').next().unwrap_or(token).trim()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn parse_srv2_multi_gpu_and_alloc_tres() {
        let sample = "\
NodeName=n0 Arch=x86_64 CoresPerSocket=8 CPUAlloc=4 CPUEfctv=32 CPUTot=32 Gres=gpu:3090:1,gpu:4090:1 NodeHostName=srv2-node0 Sockets=2 State=MIXED ThreadsPerCore=2 CfgTRES=cpu=32,mem=80G,gres/gpu=2,gres/gpu:3090=1,gres/gpu:4090=1 AllocTRES=cpu=4,mem=16G,gres/gpu=1,gres/gpu:4090=1
NodeName=n1 Arch=x86_64 CoresPerSocket=22 CPUAlloc=0 CPUEfctv=88 CPUTot=88 Gres=gpu:4090:1(S:0) NodeHostName=srv2-node1 Sockets=2 State=IDLE ThreadsPerCore=2 CfgTRES=cpu=88,mem=240G,gres/gpu=1,gres/gpu:4090=1 AllocTRES=
NodeName=n2 Arch=x86_64 CoresPerSocket=28 CPUAlloc=56 CPUEfctv=112 CPUTot=112 Gres=gpu:a30:2(S:0-1) GresUsed=gpu:a30:1(IDX:0) NodeHostName=srv2-node2 Sockets=2 State=MIXED ThreadsPerCore=2 CfgTRES=cpu=112,mem=496G,gres/gpu=2,gres/gpu:a30=2 AllocTRES=cpu=56,gres/gpu=1,gres/gpu:a30=1
";

        let nodes = parse_scontrol_nodes(
            sample,
            Some("srv2-node0"),
            Some("Intel(R) Xeon(R) Gold 6248R"),
        );
        assert_eq!(nodes.len(), 3);

        assert_eq!(nodes[0].name, "n0");
        assert_eq!(nodes[0].cpu_model, "Intel(R) Xeon(R) Gold 6248R");
        assert_eq!(nodes[0].cpu_alloc, 4);
        assert_eq!(nodes[0].cpu_idle, 28);
        assert_eq!(
            nodes[0].gpus,
            vec![
                GpuSlot {
                    model: "3090".to_owned(),
                    occupied: false,
                },
                GpuSlot {
                    model: "4090".to_owned(),
                    occupied: true,
                },
            ]
        );

        assert_eq!(nodes[1].name, "n1");
        assert_eq!(nodes[1].cpu_model, "x86_64 (2S×22C×2T)");
        assert_eq!(nodes[1].cpu_alloc, 0);
        assert_eq!(nodes[1].cpu_idle, 88);
        assert_eq!(
            nodes[1].gpus,
            vec![GpuSlot {
                model: "4090".to_owned(),
                occupied: false,
            }]
        );

        assert_eq!(nodes[2].name, "n2");
        assert_eq!(nodes[2].cpu_alloc, 56);
        assert_eq!(nodes[2].cpu_idle, 56);
        assert_eq!(
            nodes[2].gpus,
            vec![
                GpuSlot {
                    model: "a30".to_owned(),
                    occupied: true,
                },
                GpuSlot {
                    model: "a30".to_owned(),
                    occupied: false,
                },
            ]
        );
    }

    #[test]
    fn parse_node_without_gpus_and_with_cpu_feature() {
        let line = "NodeName=pc Arch=x86_64 CoresPerSocket=8 CPUAlloc=0 CPUEfctv=32 CPUTot=32 AvailableFeatures=cpu=AMD_EPYC_7763 ActiveFeatures=cpu=AMD_EPYC_7763 Gres=(null) NodeHostName=pc OS=Linux 7.3.6-xanmod1 #1-NixOS SMP Sockets=2 State=IDLE ThreadsPerCore=2 CfgTRES=cpu=32,mem=96G AllocTRES=";
        let node = parse_node_line(line, None, None).unwrap();
        assert_eq!(node.name, "pc");
        assert_eq!(node.cpu_model, "AMD_EPYC_7763");
        assert_eq!(node.cpu_alloc, 0);
        assert_eq!(node.cpu_idle, 32);
        assert!(node.gpus.is_empty());
    }

    #[test]
    fn parse_generic_gpu_allocation_fallback() {
        let line = "NodeName=g0 Arch=x86_64 CPUAlloc=8 CPUTot=16 Gres=gpu:a30:2 State=MIXED CfgTRES=cpu=16,gres/gpu=2 AllocTRES=cpu=8,gres/gpu=1";
        let node = parse_node_line(line, None, None).unwrap();
        assert_eq!(
            node.gpus,
            vec![
                GpuSlot {
                    model: "a30".to_owned(),
                    occupied: true,
                },
                GpuSlot {
                    model: "a30".to_owned(),
                    occupied: false,
                },
            ]
        );
    }
}
