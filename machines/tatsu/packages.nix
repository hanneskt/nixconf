{ pkgs, ... }:
{
  documentation.dev.enable = true;

  programs.firefox = {
    enable = true;
    policies = {
      WebsiteFilter.Block = [
        "*://reddit.com/*"
        "*://*.reddit.com/*"
        "*://*.redd.it/*"
      ];

      DNSOverHTTPS = {
        Enabled = false;
        Locked = true;
      };

      DisableTelemetry = true;
      DisableFirefoxStudies = true;
      DontCheckDefaultBrowser = true;
      NoDefaultBookmarks = true;
      OfferToSaveLogins = false;
      UserMessaging = {
        ExtensionRecommendations = false;
        FeatureRecommendations = false;
        SkipOnboarding = true;
      };
      FirefoxHome = {
        SponsoredTopSites = false;
        SponsoredStories = false;
        Stories = false;
      };
    };
  };

  users.users.hannes.packages = with pkgs; [
    # display manager tools
    swaylock
    swaybg
    ironbar
    catppuccin-cursors.mochaLight
    networkmanagerapplet
    brightnessctl
    xwayland-satellite
    xdg-desktop-portal
    wl-clipboard # clipboard management
    wtype # typing
    wlsunset # redshift

    # launcher
    rofi

    # daemons
    fnott

    # desktop programs
    alacritty
    spotify
    signal-desktop
    # obsidian
    # logseq
    wireshark
    kdePackages.dolphin
    libqalculate
    loupe
    thunderbird
    file-roller

    # cli
    # yazi
    zoxide
    bat
    tldr
    # taskwarrior3
    atuin
    man-pages
    man-pages-posix
    tree
    timer
    dig
    bacon
    lazysql
    gdb
    htop
    nh
    zip
    unzip
    file

    # editor
    gram
    zed-wakatime-ls

    pika-backup

    # dev
    git
    delta # diffing tool
    jujutsu
    gcc
    gnumake
    wakatime-cli

    # nix language servers
    nil
    nixd

    rustup
    podman-compose

    fishPlugins.fish-you-should-use
  ];

  fonts.packages = with pkgs; [
    font-awesome
    nerd-fonts.fantasque-sans-mono
    atkinson-hyperlegible-mono
    xits-math
  ];
}
