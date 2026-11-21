{
  coreutils,
  jq,
  lib,
  nix,
  writeShellApplication,
}:

let
  npinsDirectory = ../npins;
  pinManifest = ../npins/sources.json;
in
writeShellApplication {
  name = "nix-shell-pinned";
  runtimeInputs = [ coreutils jq nix ];
  text = ''
    set -euo pipefail

    list_pins() {
      jq -r '
        .pins
        | to_entries[]
        | select(
            (.value.repository.repo? == "nixpkgs")
            or (
              .value.type == "Channel"
              and (.value.name | startswith("nixos-"))
            )
          )
        | .key
      ' "${pinManifest}"
    }

    usage() {
      cat <<'EOF'
    Usage: nix-shell-pinned <pin> [nix-shell arguments...]
            nix-shell-pinned <commit-id> [nix-shell arguments...]
           nix-shell-pinned --list-pins
           nix-shell-pinned --help

          Select a pinned nixpkgs revision or a 7-40 character nixpkgs commit ID,
          then pass normal nix-shell arguments. Example: nix-shell-pinned stable -p hello
          Example: nix-shell-pinned 381e92a -p hello
    EOF
    }

    if [[ "''${1:-}" == "--help" || "''${1:-}" == "-h" ]]; then
      usage
      exit 0
    fi

    if [[ "''${1:-}" == "--list-pins" ]]; then
      list_pins
      exit 0
    fi

    if [[ $# -lt 1 ]]; then
      usage >&2
      exit 2
    fi

    pin="$1"
    shift

    if jq -e --arg pin "$pin" '
      .pins[$pin]
      | select(
          (.repository.repo? == "nixpkgs")
          or (
            .type == "Channel"
            and (.name | startswith("nixos-"))
          )
        )
    ' "${pinManifest}" >/dev/null; then
      export NPINS_NIXPKGS_PIN="$pin"
      nixpkgs_path="$(nix eval --impure --raw --expr \
        'let pins = import ${npinsDirectory}/default.nix; in toString (builtins.getAttr (builtins.getEnv "NPINS_NIXPKGS_PIN") pins).outPath')"
    elif [[ "$pin" =~ ^[[:xdigit:]]{7,40}$ ]]; then
      export NPINS_NIXPKGS_REVISION="$pin"
      nixpkgs_path="$(nix eval --impure --raw --expr \
        'builtins.fetchTarball ("https://github.com/NixOS/nixpkgs/archive/" + builtins.getEnv "NPINS_NIXPKGS_REVISION" + ".tar.gz")')"
    else
      printf 'Unknown nixpkgs pin or invalid commit ID: %s\n' "$pin" >&2
      printf 'Available nixpkgs pins: ' >&2
      list_pins | paste -sd ', ' - >&2
      exit 2
    fi

    interactive_shell="''${NIX_EXECUTING_SHELL:-''${SHELL:-}}"
    if [[ -n "$interactive_shell" && -x "$interactive_shell" ]]; then
      exec "$interactive_shell" -ic 'nix-shell "$@"' nix-shell-pinned \
        -I "nixpkgs=$nixpkgs_path" "$@"
    fi

    exec nix-shell -I "nixpkgs=$nixpkgs_path" "$@"
  '';
  meta = {
    description = "Run nix-shell using a selected pinned nixpkgs revision";
    mainProgram = "nix-shell-pinned";
    platforms = lib.platforms.linux;
  };
}