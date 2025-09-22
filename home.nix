{ config, pkgs, lib, ... }:

{
programs.firefox.enable = true;
  home = {
    username = "liforra";
    homeDirectory = "/home/liforra";
    stateVersion = "25.05";

    packages = with pkgs; [
      # CLI/dev tools (user-level)
      tmux
      zellij
      git
      gcc
      neovim
      tree
      ripgrep
      fzf
      cryptsetup
      file
      stow
      yazi
      fastfetch
      zoxide
      # GUI/user apps
      kitty
      rofi-wayland
      wl-clipboard
      swaybg
      waybar
      #hyprlock
      #kdePackages.dolphin
      #vscodium
      #kdePackages.kleopatra
    ];
    sessionVariables = {
      KITTY_ENABLE_WAYLAND = "1";
      # If you want per-user Qt theme control via HM, you could also set:
      # QT_QPA_PLATFORMTHEME = "qt6ct";
    };
  };

  programs.nushell = {
  enable = true;

  envFile.text = ''
    # Generate zoxide script for nushell on startup (idempotent)
    if (which zoxide | is-empty) == false {
      zoxide init nushell | save -f ~/.zoxide.nu
    }
  '';

  configFile.text = ''
    # Managed by Home Manager

    # Basic config
    $env.config = {
      show_banner: false
      buffer_editor: "nvim"
      hooks: {
        command_not_found: {
          |cmd_name| (
            try {
              if (which pkgfile | is-empty) {
                return null
              }
              let pkgs = (pkgfile --binaries --verbose $cmd_name)
              if ($pkgs | is-empty) { return null }
              (
                $"(ansi $env.config.color_config.shape_external)($cmd_name)(ansi reset) " +
                $"may be found in the following packages:\n($pkgs)"
              )
            }
          )
        }
      }
    }

    # Editor env
    $env.EDITOR = "nvim"
    let $EDITOR = $env.EDITOR

    # Only attempt to set GPG_TTY when in a TTY
    #if (is-terminal) {
    #  $env.GPG_TTY = (tty)
    #}

    # Ensure autoload dir exists
    mkdir ($nu.data-dir | path join "vendor/autoload")

    # Initialize starship for nushell if available
    if (which starship | is-empty) == false {
      starship init nu | save -f ($nu.data-dir | path join "vendor/autoload/starship.nu")
    }

    # Paths
    $env.GOPATH = "/home/liforra/go"
    $env.PATH ++= [ ($env.GOPATH | path join "bin") ]
    $env.PATH ++= [ ([$nu.home-path "scripts"] | path join) ]

    # Aliases
    alias dnvim = doas nvim

    # Git helpers
    def gc [msg?: string, ...args] {
      git add .
      if $msg == null { git commit ...$args } else { git commit -m $msg ...$args }
    }
    alias gp = git push
    alias gpl = git pull
    alias gps = git push
    alias gg = git clone

    # Optional: run fastfetch only in interactive sessions
    if ($nu.is-interactive) and (which fastfetch | is-empty) == false {
      fastfetch
    }
  '';
};


  # Your env.nu
  # Shell prompt and tools
  programs.starship.enable = true;

  # User git config
#  programs.git = {
#    enable = true;
#    # If you want to use system gitFull, you can omit 'package'
#    package = pkgs.gitFull;
#    userName = "Liforra";
#    userEmail = ""; # set as needed
#    extraConfig = {
#      credential.helper = "libsecret";
#      init.defaultBranch = "main";
#      pull.rebase = "false";
#    };
#  };

  # GPG agent for per-user GPG and SSH
  programs.gpg = {
    enable = true;
  };
  services.gpg-agent = {
    enable = true;
    enableSshSupport = true;
    pinentryPackage = pkgs.pinentry-qt;
  };


  # Optional: waybar, niri, kitty configs could go here as well
}
