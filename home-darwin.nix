{ config, lib, pkgs, inputs, programs, ... }:

let
  jdk = pkgs.jdk25;   #jdk21
  jdkHome = "${jdk}"; 
  #jdk21 = pkgs.jdk21;
in
{
  home.username = "bence";
  home.stateVersion = "25.05";

  imports = [./modules/ghostty.nix];

  home.sessionVariables = {
    PAGER = "less";
    MANPAGER = "sh -c 'col -bx | bat -l man -p'";
  };


  home.packages = with pkgs; [
    inputs.cleanrs.packages.${pkgs.stdenv.hostPlatform.system}.default

    # DevOps & Infrastructure
    terraform
    kubernetes-helm
    k9s
    kubectl
    kubectx
    flux
    gh
    talosctl
    docker
    fluxcd
    uv
    winbox
    wget

    github-copilot-cli
    forgejo-cli

    # Programming Languages & Runtimes
    nodejs
    pnpm
    #jdk25
    jdk21
    python312
    go
    
    # Version Control & Git Tools
    lazygit
    
    appcleaner

    # Tool for setting default browser
    duti
  ];

  # Set Brave as default browser after Home Manager activation
  #  home.activation.setDefaultBrowser = lib.hm.dag.entryAfter ["writeBoundary"] ''
  #    # Use duti to directly set the default browser using its bundle ID for http and https.
  #    ${pkgs.duti}/bin/duti -s Firefox http || true
  #    ${pkgs.duti}/bin/duti -s Firefox https || true
  #  '';


  programs.brave = {
     enable = true;
     commandLineArgs = [
     ];
     extensions = [
         "pejdijmoenmkgeppbflobdenhhabjlaj"
       ];
  };

  home.sessionVariables = {
    JAVA_HOME = jdkHome;
    #JDK21 = jdk21;
  };


  home.file."Library/Application Support/VSCodium/User/settings.json".text =
    builtins.toJSON {
      "java.jdt.ls.java.home" = jdkHome;
      "java.configuration.runtimes" = [
        {
          name = "JavaSE-25";
          path = jdkHome;
          default = true;
        }
      ];
    };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.eza = {
    enable = true;
    icons = "auto";
    git = true;
    extraOptions = [
      "--group-directories-first"
      "--header"
    ];
  };

  programs.bat = {
    enable = true;
    config = {
      theme = "catppuccin-mocha";
    };
  };

  programs.zsh = {
  enable = true;
  enableCompletion = true;
  autosuggestion.enable = true;
  syntaxHighlighting.enable = true;

  shellAliases = {
    ls = "eza --icons";
    ll = "eza -l --icons --git";
    lt = "eza --tree --icons";
    cat = "bat";
    oc = "opencode";
    g = "npx gemini";
    k = "kubectl";

    rebuild = "sudo darwin-rebuild switch --flake /Users/bence/nix";

    u = "nix flake update --flake /Users/bence/nix && sudo darwin-rebuild switch --flake /Users/bence/nix && sudo nix-collect-garbage -d && sudo nix-store --optimise";
  };

  initContent = ''
    _gc_project_caches() {
      local dry_run="$1"
      local root dir
      local found_root=false

      # Ide vedd fel azokat a könyvtárakat,
      # amelyek alatt projektjeid lehetnek.
      local -a roots=(
        "$HOME/Documents"
      )

      echo
      echo "==> Project cache scan"

      for root in $roots; do
        [[ -d "$root" ]] || continue
        found_root=true

        echo
        echo "Scanning: $root"

        while IFS= read -r -d $'\0' dir; do
          local size
          size=$(du -sh "$dir" 2>/dev/null | cut -f1)

          if [[ "$dry_run" == "true" ]]; then
            printf "  [would delete] %-10s %s\n" "$size" "$dir"
          else
            printf "  [delete]       %-10s %s\n" "$size" "$dir"
            command rm -rf "$dir"
          fi
        done < <(
          find -P "$root" -mindepth 1 \
            \( \
              -type d \
              \( \
                -name ".git" \
                -o -name ".venv" \
                -o -name "venv" \
              \) \
              -prune \
            \) \
            -o \
            \( \
              -type d \
              \( \
                -name "node_modules" \
                -o -name ".turbo" \
                -o -name ".expo" \
                -o -name ".next" \
                -o -name ".nuxt" \
                -o -name ".svelte-kit" \
                -o -name ".vite" \
                -o -name ".parcel-cache" \
                -o -name ".nx" \
                -o -name ".direnv" \
                -o -name ".pytest_cache" \
                -o -name ".mypy_cache" \
                -o -name ".ruff_cache" \
                -o -name "__pycache__" \
              \) \
              -print0 \
              -prune \
            \) \
            2>/dev/null
        )
      done

      if [[ "$found_root" != "true" ]]; then
        echo "No project roots found."
      fi
    }


    gc() {
      local aggressive=false
      local dry_run=false
      local arg

      for arg in "$@"; do
        case "$arg" in
          -a|--aggressive)
            aggressive=true
            ;;

          -n|--dry-run)
            dry_run=true
            ;;

          -h|--help)
            echo "Usage:"
            echo "  gc"
            echo "  gc --aggressive"
            echo "  gc --aggressive --dry-run"
            echo
            echo "Options:"
            echo "  -a, --aggressive   Remove project caches and additional caches"
            echo "  -n, --dry-run      Show project directories that would be removed"
            return 0
            ;;

          *)
            echo "Unknown argument: $arg"
            return 2
            ;;
        esac
      done


      # -----------------------------
      # DRY RUN
      # -----------------------------

      if [[ "$dry_run" == "true" ]]; then
        if [[ "$aggressive" != "true" ]]; then
          echo "--dry-run currently applies to --aggressive cleanup."
          echo
          echo "Use:"
          echo "  gc --aggressive --dry-run"
          return 1
        fi

        _gc_project_caches true
        return 0
      fi


      echo
      echo "======================================"
      echo "        macOS Garbage Collector"
      echo "======================================"
      echo

      echo "==> Disk usage before"
      df -h /

      echo
      echo "==> sudo authentication"
      sudo -v || return 1


      # -----------------------------
      # nix-darwin
      # -----------------------------

      echo
      echo "==> nix-darwin rebuild"

      sudo darwin-rebuild switch \
        --flake /Users/bence/nix \
        || return 1


      # -----------------------------
      # Homebrew
      # -----------------------------

      echo
      echo "==> Homebrew cleanup"

      brew cleanup --prune=all


      # -----------------------------
      # Nix
      # -----------------------------

      echo
      echo "==> Nix garbage collection"

      sudo nix-collect-garbage -d


      echo
      echo "==> Nix store optimisation"

      sudo nix-store --optimise


      # -----------------------------
      # macOS
      # -----------------------------

      echo
      echo "==> macOS periodic maintenance"

      sudo periodic daily weekly monthly


      # -----------------------------
      # Xcode / Simulator
      # -----------------------------

      if command -v xcrun >/dev/null 2>&1; then
        echo
        echo "==> Removing unavailable Xcode simulators"

        xcrun simctl delete unavailable 2>/dev/null || true
      fi


      # ==================================================
      # AGGRESSIVE
      # ==================================================

      if [[ "$aggressive" == "true" ]]; then

        echo
        echo "======================================"
        echo "        AGGRESSIVE CLEANUP"
        echo "======================================"


        # -----------------------------
        # Project directories
        # -----------------------------

        _gc_project_caches false


        # -----------------------------
        # pnpm
        # -----------------------------

        if command -v pnpm >/dev/null 2>&1; then
          echo
          echo "==> pnpm store prune"

          pnpm store prune || true
        fi


        # -----------------------------
        # npm
        # -----------------------------

        if command -v npm >/dev/null 2>&1; then
          echo
          echo "==> npm cache clean"

          npm cache clean --force || true
        fi


        # -----------------------------
        # uv / Python
        # -----------------------------

        if command -v uv >/dev/null 2>&1; then
          echo
          echo "==> uv cache prune"

          uv cache prune || true
        fi


        # -----------------------------
        # Go
        # -----------------------------

        if command -v go >/dev/null 2>&1; then
          echo
          echo "==> Go build/test cache"

          go clean -cache -testcache || true
        fi


        # -----------------------------
        # Time Machine snapshots
        # -----------------------------

        if command -v tmutil >/dev/null 2>&1; then
          echo
          echo "==> Time Machine local snapshots"

          sudo tmutil thinlocalsnapshots / 10000000000 4 || true
        fi

      fi


      echo
      echo "======================================"
      echo "              DONE"
      echo "======================================"

      echo
      echo "==> Disk usage after"
      df -h /
    }
  '';
};
  # programs.zed-editor = {
  #   enable = true;
  #   extensions = [ "nix" "python" "javascript" "go" ];
  #   userSettings = {
  #     theme = {
  #       mode = "system";
  #       dark = "One Dark";
  #       light = "One Light";
  #     };
  #     hour_format = "hour24";
  #     vim_mode = false;

  #     load_direnv = "shell_hook";
  #     base_keymap = "VSCode";

  #     assistant = {
  #       enabled = false;
  #     };

  #     terminal = {
  #           alternate_scroll = "off";
  #           blinking = "off";
  #           copy_on_select = false;
  #           dock = "bottom";
  #           detect_venv = {
  #             on = {
  #               directories = [ ".env" "env" ".venv" "venv" ];
  #               activate_script = "default";
  #             };
  #           };
  #           env = {
  #             TERM = "alacritty";
  #           };
  #           line_height = "comfortable";
  #           option_as_meta = false;
  #           button = false;
  #           shell = "system";
  #           toolbar = {
  #             title = true;
  #           };
  #           working_directory = "current_project_directory";
  #         };


  #   };
  # };

  programs.home-manager.enable = true;

}
