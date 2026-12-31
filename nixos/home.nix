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
    uv
    go
    gopls
    nodejs_24
    pnpm
    bun
    rustup
    elan
    xsel
    (writeShellScriptBin "code-wsl" ''
      for sock in $(ls -t /run/user/"$(id -u)"/vscode-ipc-*.sock 2>/dev/null); do
        ${socat}/bin/socat -u OPEN:/dev/null UNIX-CONNECT:"$sock" 2>/dev/null || continue
        for cli in $(ls -t "$HOME"/.vscode-server/bin/*/bin/remote-cli/code 2>/dev/null); do
          VSCODE_IPC_HOOK_CLI="$sock" exec "$cli" "$@"
        done
      done
      for cli in /mnt/c/Users/*/AppData/Local/Programs/Microsoft\ VS\ Code/bin/code; do
        [ -x "$cli" ] && exec "$cli" "$@"
      done
      echo "code-wsl: VS Code not found" >&2
      exit 1
    '')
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

  home.shellAliases = {
    ls = "ls --color=auto";
    grep = "grep --color=auto";
    fgrep = "fgrep --color=auto";
    egrep = "egrep --color=auto";
    ll = "ls -alF";
    la = "ls -A";
    l = "ls -CF";
    code = "code-wsl";
  };

  programs.bash = {
    enable = true;
    historyControl = [ "ignoreboth" ];
    historySize = 1000;
    historyFileSize = 2000;
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    history = {
      size = 1000;
      save = 2000;
      ignoreDups = true;
      ignoreSpace = true;
    };
    oh-my-zsh = {
      enable = true;
      theme = "terminalparty";
      plugins = [ "git" ];
    };
    initContent = lib.mkAfter ''
      zstyle ':completion:*:-command-:*:commands' ignored-patterns '*.dll' '*.sys' '*.drv' '*.cpl' '*.ocx' '*.mui'

      if command -v wslpath >/dev/null 2>&1; then
        autoload -Uz add-zsh-hook
        wsl_report_cwd() { [ -d "$PWD" ] && printf '\e]9;9;%s\e\\' "$(wslpath -w "$PWD")" }
        add-zsh-hook precmd wsl_report_cwd
      fi

      if [[ -o interactive ]] && [ -z "$TMUX" ]; then
        exec tmux new-session -A -s "$(tty | sed 's|^/dev/||; s|/|-|g')"
      fi
    '';
  };

  programs.git = {
    enable = true;
    lfs.enable = true;
    settings."oh-my-zsh".hide-info = 1;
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
    enableZshIntegration = true;
    defaultOptions = [ "--height=40%" "--layout=reverse" "--border" ];
    historyWidgetOptions = [ "--preview 'echo {}'" "--preview-window=down:3:wrap" ];
  };

  programs.yazi = {
    enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
    settings = {
      opener.emacs = [
        { run = "emacs %s"; desc = "emacs"; block = true; for = "unix"; }
      ];
      opener.markdown = [
        { run = "code-wsl %s >/dev/null 2>&1 & \${EDITOR:-vi} %s"; desc = "code preview + $EDITOR"; block = true; for = "unix"; }
      ];
      open.prepend_rules = [
        { url = "*.org"; use = [ "emacs" "edit" "reveal" ]; }
        { url = "*.md"; use = [ "markdown" "edit" "reveal" ]; }
      ];
    };
  };

  programs.lazygit.enable = true;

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
