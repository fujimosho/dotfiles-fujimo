{ pkgs, ... }:

{
  home.username = "nixos";
  home.homeDirectory = "/home/nixos";
  home.stateVersion = "26.11";

  home.packages = with pkgs; [
    ripgrep
    jq
    tree
    unzip
    socat
    gh
    glab
    git-lfs
    jujutsu
    ghq
    uv
    go
    gopls
    nodejs_24
    pnpm
    bun
    rustup
    elan
    emacs-nox
  ];

  programs.bash = {
    enable = true;
    historyControl = [ "ignoreboth" ];
    shellAliases = {
      ll = "ls -alF";
      la = "ls -A";
      l = "ls -CF";
    };
    sessionVariables = {
      EDITOR = "vim";
      VISUAL = "vim";
    };
  };

  programs.fzf = {
    enable = true;
    enableBashIntegration = true;
    defaultOptions = [ "--height=40%" "--layout=reverse" "--border" ];
    historyWidgetOptions = [ "--preview 'echo {}'" "--preview-window=down:3:wrap" ];
  };

  programs.tmux = {
    enable = true;
    extraConfig = builtins.readFile ../tmux/.tmux.conf;
  };

  home.file.".emacs.d/init.el".source = ../emacs/init.el;

  programs.home-manager.enable = true;
}
