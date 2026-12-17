import click
import os
import subprocess


@click.group()
def cli():
    pass


@cli.group()
def shell():
    """Run desktop shell commands."""
    pass


for name in os.environ["OS_SHELL_COMMANDS"].split():

    def run(command_name=name):
        subprocess.run(
            os.environ[f"OS_SHELL_{command_name.upper()}"], shell=True, check=True
        )

    shell.add_command(click.Command(name, callback=run))


@cli.group()
def home():
    """Manage Home Manager configuration."""
    pass


@home.command()
def switch():
    """Switch Home Manager configuration."""
    username = os.environ["OS_USERNAME"]
    home_path = f"/home/{username}"
    flake_path = f"{home_path}/dots"
    flake_attribute = f"{username}@{os.environ['OS_HOSTNAME']}"
    click.echo(f"Switching home configuration using {flake_path}")
    subprocess.run(
        [
            os.environ["OS_NH_PATH"],
            "home",
            "switch",
            flake_path,
            "-c",
            flake_attribute,
            "-b",
            "backup",
        ],
        cwd=home_path,
    )


@cli.group()
def nixos():
    """Manage NixOS configuration."""
    pass


@nixos.command()
def switch():
    """Switch NixOS configuration."""
    flake_path = f"/home/{os.environ['OS_USERNAME']}/dots"
    click.echo(f"Switching NixOS configuration using {flake_path}")
    subprocess.run(
        ["sudo", "nixos-rebuild", "switch", "--flake", ".#nixos"], cwd=flake_path
    )


if __name__ == "__main__":
    cli()
