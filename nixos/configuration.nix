{ pkgs, ... }:

{
  wsl.enable = true;
  wsl.defaultUser = "nixos";

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  virtualisation.docker.enable = true;
  users.users.nixos.extraGroups = [ "docker" ];

  programs.nix-ld.enable = true;

  environment.systemPackages = with pkgs; [
    git
    vim
    curl
  ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.nixos = import ./home.nix;
  };

  system.stateVersion = "26.11";
}
