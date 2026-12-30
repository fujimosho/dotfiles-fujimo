{ lib, pkgs, ... }:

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

  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/.cargo/bin"
    "$HOME/go/bin"
    "$HOME/.bun/bin"
  ];

  home.sessionVariables = {
    EDITOR = "vim";
    VISUAL = "vim";
    PULSE_SERVER = "/mnt/wslg/PulseServer";
  };

  services.ssh-agent.enable = true;

  programs.bash = {
    enable = true;
    historyControl = [ "ignoreboth" ];
    historySize = 1000;
    historyFileSize = 2000;
    shellAliases = {
      ls = "ls --color=auto";
      grep = "grep --color=auto";
      fgrep = "fgrep --color=auto";
      egrep = "egrep --color=auto";
      ll = "ls -alF";
      la = "ls -A";
      l = "ls -CF";
    };
    initExtra = lib.mkAfter ''
      if command -v wslpath >/dev/null 2>&1; then
        PROMPT_COMMAND=''${PROMPT_COMMAND:+"$PROMPT_COMMAND ; "}'printf "\e]9;9;%s\e\\" "$(wslpath -w "$PWD")"'
      fi

      if [[ $- == *i* ]] && [ -z "$TMUX" ]; then
        exec tmux new-session -A -s "$(tty | sed 's|^/dev/||; s|/|-|g')"
      fi
    '';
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
