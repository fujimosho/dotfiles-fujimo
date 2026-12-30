{ config, lib, pkgs, ... }:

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
    claude-code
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
    xsel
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

  programs.git = {
    enable = true;
    lfs.enable = true;
    settings.ghq.root = "${config.home.homeDirectory}/src";
    includes = [
      { path = "${config.xdg.configHome}/git/identity"; }
      {
        condition = "gitdir:~/2nd-door/gl/";
        path = "~/2nd-door/gl/.gitconfig-local";
      }
    ];
  };

  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
  };

  programs.fzf = {
    enable = true;
    enableBashIntegration = true;
    defaultOptions = [ "--height=40%" "--layout=reverse" "--border" ];
    historyWidgetOptions = [ "--preview 'echo {}'" "--preview-window=down:3:wrap" ];
  };

  programs.tmux = {
    enable = true;
    prefix = "C-a";
    mouse = true;
    keyMode = "vi";
    terminal = "tmux-256color";
    escapeTime = 10;
    sensibleOnTop = false;
    extraConfig = ''
      bind -r k select-pane -U
      bind -r j select-pane -D
      bind -r h select-pane -L
      bind -r l select-pane -R

      setw -g window-status-format "#I:#W "
      setw -g window-status-current-format "#[fg=colour254,bg=colour67] #I:#W"

      setw -g monitor-activity off
      set -g visual-activity off
      set -g status-position top
      set -g focus-events on

      bind-key -T copy-mode-vi v send-keys -X begin-selection
      bind-key -T copy-mode-vi C-v send-keys -X rectangle-toggle
      bind-key -T copy-mode-vi y send-keys -X copy-pipe-and-cancel "xsel -bi"
      bind-key -T copy-mode-vi Enter send-keys -X copy-pipe-and-cancel "xsel -bi"

      bind c new-window -c "#{pane_current_path}"
      bind '"' split-window -v -c "#{pane_current_path}"
      bind % split-window -h -c "#{pane_current_path}"

      set -sa terminal-overrides ",xterm-256color:RGB"
    '';
  };

  programs.emacs = {
    enable = true;
    package = pkgs.emacs-nox;
    extraConfig = ''
      (auto-save-visited-mode 1)
      (setq auto-save-visited-interval 5)
      (global-auto-revert-mode 1)
      (setq auto-save-default nil)
      (setq make-backup-files nil)
      (setq create-lockfiles nil)
    '';
  };

  programs.home-manager.enable = true;
}
