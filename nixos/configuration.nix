{ pkgs, ... }:

{
  wsl.enable = true;
  wsl.defaultUser = "nixos";

  nixpkgs.config.allowUnfree = true;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  virtualisation.docker.enable = true;
  users.users.nixos.extraGroups = [ "docker" ];

  programs.nix-ld.enable = true;

  programs.zsh.enable = true;
  users.users.nixos.shell = pkgs.zsh;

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
