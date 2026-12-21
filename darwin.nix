{ pkgs, ... }:

{

  # System version
  system.stateVersion = 6; # macOS Sequoia

  # Nix settings
  nixpkgs.config.allowUnfree = true;

  nix = {
    extraOptions = ''
      experimental-features = nix-command flakes
      keep-outputs = true
      keep-derivations = true
    '';
    gc = {
      automatic = true;
      interval = { Weekday = 0; Hour = 2; Minute = 0; };
      options = "--delete-older-than 30d";
    };
    optimise.automatic = true;
  };

  # Brew packages
  homebrew = {
    enable = true;
    onActivation = {
      cleanup = "zap";
      autoUpdate = true;
      upgrade = true;
    };

    brews = [
      #Ai
      
      #vpn
      "openvpn"

      #grafika szar
      "glfw"
      "glm"
      "openjdk@21"

      #kszk levlista service
      "poetry"

      #network tool
      "iperf3"
      "net-snmp"

      "sherlock"

    ];

    casks = [
      # Browsers
      "brave-browser"
      "helium-browser"
      "firefox"
      "google-chrome"

      # Utilities
      "flux-app"
      "ghostty"
      "appcleaner"

      "android-platform-tools"

      #IDEs
      "vscodium"

      #vpn
      "openvpn-connect"

      # Productivity
      "orbstack"
      "obsidian"
      "gimp"
      "stats"

      #remote desktop
      "rustdesk"
      "royal-tsx"

      # Drive
      "seafile-client"
      "onedrive"
      "seadrive"

      #chat
      "mattermost"
      "signal"
      "telegram-desktop"

      #devtools
      "postman"
      "tableplus"
      "wireshark-app"
      "mongodb-compass"
      "codex-app"
      "antigravity"
      "antigravity-cli"
      "copilot-cli"
      "google-gemini"
      "kiro"
      "t3-code"
    
      
      #passwords
      "bitwarden"

      "winbox"

      #freeshow
      "freeshow"
      "obs"
    ];



    masApps = {
       "Tailscale" = 1475387142;
       "Windows App" = 1295203466;
       "Microsoft Word" = 462054704;    #fúj
       "XCode" = 497799835;
       "DaVinci Resolve" = 571213070;
    };
  };

  # System settings
  security.pam.services.sudo_local.touchIdAuth = true;
  system.startup.chime = false;

  power.sleep.display = 10;

  system.defaults = {
    dock = {
      expose-group-apps = true;
      autohide = false;
      magnification = true;
      show-recents = false;
      tilesize = 25;
      largesize = 40;
      persistent-apps = [
          "/Applications/Firefox.app"
          "/Applications/Ghostty.app"
          "/Applications/VSCodium.app"
      ];
      persistent-others = [];
      mineffect = "scale";
      mru-spaces = false;
    };

    loginwindow = {
      SHOWFULLNAME = false;
      SleepDisabled = false;
      RestartDisabled = false;
      ShutDownDisabled = false;
      LoginwindowText = "nix darwin flake build";
    };


    controlcenter = {
      BatteryShowPercentage = false;
      Bluetooth = false;
      Display = false;
      FocusModes = false;
      NowPlaying = false;
      Sound = false;
      AirDrop = false;
    };

    screensaver = {
      askForPasswordDelay = 0;
      askForPassword = true;
    };

    finder = {
      ShowPathbar = true;
      FXPreferredViewStyle = "Nlsv";
      FXRemoveOldTrashItems = true;
      ShowStatusBar = true;
      AppleShowAllFiles = true;
    };

    NSGlobalDomain = {
        AppleInterfaceStyleSwitchesAutomatically = true;
        NSAutomaticSpellingCorrectionEnabled = false;
        NSAutomaticCapitalizationEnabled = false;
        NSAutomaticInlinePredictionEnabled = false;
        NSTableViewDefaultSizeMode = 1;
        NSDisableAutomaticTermination = true;
      };

      WindowManager = {
        AppWindowGroupingBehavior = true;
      };

      SoftwareUpdate.AutomaticallyInstallMacOSUpdates = false;

      screencapture = {
        target = "preview"; # clipboard
      };

      WindowManager = {
        StandardHideWidgets = true;
      };

      CustomUserPreferences = {
          "com.apple.Spotlight" = {
            MenuItemHidden = true;
          };
          "com.apple.controlcenter" = {
            VPN = 18;
          };
        };

  };


  # User settings
  users.users.bence = {
    home = "/Users/bence";
    shell = pkgs.zsh;
  };

  system.primaryUser = "bence";



}
