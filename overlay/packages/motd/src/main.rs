//! CLI entry point for `motd`.

use clap::Parser as _;

/// System and Slurm cluster MOTD generator with optional rainbow group banner.
#[derive(Debug, clap::Parser)]
#[command(name = "motd", version, about)]
struct Cli {
    /// Print the group ASCII logo with lolcat-style rainbow coloring.
    #[arg(short, long)]
    logo: bool,

    /// Optional path to a custom ASCII logo file (implies `--logo`).
    #[arg(long, value_name = "PATH")]
    logo_path: Option<std::path::PathBuf>,
}

/// Parse CLI arguments and print the rendered MOTD to stdout.
fn main() -> anyhow::Result<()> {
    let cli = Cli::parse();
    let options = motd::MotdOptions {
        logo: cli.logo || cli.logo_path.is_some(),
        logo_path: cli.logo_path,
    };
    let output = motd::render(&options)?;
    print!("{output}");
    Ok(())
}
