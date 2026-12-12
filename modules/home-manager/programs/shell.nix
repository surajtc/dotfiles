{pkgs, ...}: let
  diskFunctions = ''
    # Use the polished tools for the common no-flag forms, while preserving
    # full GNU option behavior whenever a user supplies extra flags.
    df() {
      local -a duf_args=()
      local arg
      local use_duf=1
      for arg in "$@"; do
        case "$arg" in
          -h|--human-readable) ;;
          -*) use_duf=0 ;;
          *) duf_args+=("$arg") ;;
        esac
      done
      if (( use_duf )); then
        command duf "''${duf_args[@]}"
      else
        command df "$@"
      fi
    }

    du() {
      if (( $# == 0 )); then
        command dust
      elif (( $# == 1 )) && [[ "$1" != -* ]]; then
        command dust "$1"
      else
        command du "$@"
      fi
    }
  '';
in {
  # Shared aliases are available in both Bash and Zsh.
  home.shellAliases = {
    c = "clear";
    ls = "eza --group-directories-first --icons=auto";
    cat = "bat --paging=never --style=plain";
    ll = "eza -la --group-directories-first --icons=auto";
    ee = "tree -L 3";

    ga = "git add .";
    gc = "git commit -m";
    gp = "git push -u origin";
    gs = "git status";

    # Worktrunk: create/switch, inspect, and remove linked worktrees.
    wtn = "wt switch --create";
    wtl = "wt list";
    wtr = "wt remove";

    nix-edit = "cd /etc/dotfiles && nvim";
    nix-format = "nix fmt /etc/dotfiles";
    nix-rebuild = "sudo nixos-rebuild switch --show-trace --flake /etc/dotfiles#machine";
    nix-cleanup = "sudo nix-collect-garbage -d && nix-collect-garbage -d && sleep 2 && sudo /run/current-system/bin/switch-to-configuration boot";
  };

  programs.bash = {
    enable = true;
    bashrcExtra = ''
      # Keep Bash history useful and resilient in TTY/rescue environments.
      export HISTCONTROL=ignoreboth:erasedups
      export HISTSIZE=10000
      export HISTFILESIZE=20000
      shopt -s histappend cmdhist lithist
      ${diskFunctions}
    '';
  };

  programs.zsh = {
    enable = true;
    autocd = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    history.ignoreDups = true;
    history.ignoreAllDups = true;
    history.ignoreSpace = true;
    historySubstringSearch.enable = true;
    defaultKeymap = "emacs";
    cdpath = ["$HOME/Documents" "$HOME/Documents/CodeBase"];
    initContent = ''
      fastfetch
      ${diskFunctions}
    '';
  };

  programs.worktrunk = {
    enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
  };

  programs.starship.enable = true;
}
