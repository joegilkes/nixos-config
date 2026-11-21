{ config, lib, pkgs, ... }:

with lib;
with (import ../../../lib/module-helpers.nix { inherit lib; });

let cfg = config.programs.kyber-linuxport-unofficial;
in
{
  options.programs.kyber-linuxport-unofficial = with types; {
    enable = mkBoolOpt false "Whether or not to enable the unofficial linux port of the Kyber launcher.";
  };

  config = mkIf cfg.enable {
    environment.systemPackages = [ pkgs.kyber-linuxport-unofficial ];
  };
}