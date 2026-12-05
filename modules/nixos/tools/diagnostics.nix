{ config, lib, pkgs, ... }:

with lib;
with (import ../../../lib/module-helpers.nix { inherit lib; });

let 
  cfg = config.programs.diagnostics;
  amdPkgs = with pkgs; [ 
    radeontop
    radeon-profile
  ];
in
{
  options.programs.diagnostics = with types; {
    enable = mkBoolOpt false "Whether or not to enable diagnostic utilities.";
    gpuType = mkOpt str "none" "GPU type, for installing vendor-specific utilities [none, amd, nvidia]";
  };

  config = mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      lshw
      mesa-demos
      pciutils
      inxi
      nvtop
    ] ++ optionals (cfg.gpuType == "amd") amdPkgs;
  };
}