{
  description = "NixOS and Home-Manager configuration";
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-small.url = "github:nixos/nixpkgs/nixos-unstable-small";
    cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    betterfox = {
      url = "github:yokoffing/Betterfox";
      flake = false;
    };
    dms = {
      url = "github:AvengeMedia/DankMaterialShell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dms-kmonad-toggle = {
      url = "github:noaccOS/dms-kmonad-toggle";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.dms.follows = "dms";
    };
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    rycee = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mt7927 = {
      url = "github:noaccOS/mt7927-nixos/push-nstmptpzyqls";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixarr = {
      url = "github:nix-media-server/nixarr";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    niri = {
      url = "github:sodiboo/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    kodi-scaletempo2 = {
      url = "github:noaccOS/xbmc/scaletempo2";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    playbackspeed-defaults = {
      url = "github:noaccOS/kodi-default-speed-plugin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    topiary-nu = {
      url = "github:blindFS/topiary-nushell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Theming
    catppuccin.url = "github:catppuccin/nix";
    breeze-cursors-catppuccin.url = "github:noaccOS/breeze-cursors-catppuccin";
    nosevka.url = "github:noaccOS/nosevka";
    firefox-gnome-theme = {
      url = "github:rafaelmardojai/firefox-gnome-theme";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      nixos-hardware,
      ...
    }@inputs:
    let
      makeSystem = import ./lib/makeSystem.nix inputs;
      makeHome = import ./lib/makeHome.nix inputs;
    in
    {
      nixosConfigurations = {
        mayoi = makeSystem "mayoi" {
          localModules = [
            "canon"
            "desktop"
            "development"
            "docker"
            "gaming"
            "logitech"
            "mt7927"
            "nvidia"
            "personal"
            "virtualization"
            "windowManager"
            "wireless"
          ];
          monitors = {
            "DP-6" = {
              mode = {
                x = 3440;
                y = 1440;
                hz = 100;
              };
            };
            "HDMI-A-4" = {
              mode = {
                x = 1920;
                y = 1080;
              };
              position = {
                x = -1920;
                y = 360;
              };
            };
          };

        };

        nadeko = makeSystem "nadeko" {
          localModules = [
            "desktop"
            "personal"
            "gnome"
            "development"
            "virtualization"
          ];
        };

        ougi = makeSystem "ougi" {
          localModules = [
            "desktop"
            "personal"
            "gaming"
            "docker"
            "gnome"
            "development"
            "kmonad"
            "virtualization"
            "windowManager"
            "wireless"
          ];

          monitors."eDP-1".mode = {
            x = 2256;
            y = 1504;
          };

          extraModules = [ nixos-hardware.nixosModules.framework-13-7040-amd ];
        };

        hitagi = makeSystem "hitagi" {
          system = "aarch64-linux";
          ip = "192.168.1.2";
          monitors = {
            "HDMI-A-1" = {
              mode = {
                x = 1920;
                y = 1080;
                hz = 60;
              };
            };
          };
          extraModules = [
            nixos-hardware.nixosModules.rock-5b
          ];
          localModules = [
            "homeTheater"
            "sbc"
            "server"
          ];
        };

        kaiki = makeSystem "kaiki" {
          user = "francesco";
          monitors = {
            "DP-1" = {
              mode = {
                x = 3870;
                y = 2160;
              };
            };
            "DP-2" = {
              mode = {
                x = 3870;
                y = 2160;
              };
              position = {
                x = -2160;
                y = 0;
              };
            };
          };
          localModules = [
            "desktop"
            "windowManager"
            "work"
            "docker"
            "intel"
            "development"
            "virtualization"
          ];
        };
      };

      homeConfigurations = {
        x86 = makeHome { };
        arm = makeHome { system = "aarch64-linux"; };
      };

      templates = {
        generic = {
          description = "Generic package + devshell";
          path = ./templates/generic;
        };
        generic-devshell = {
          description = "Generic devshell";
          path = ./templates/generic-devshell;
        };
        rust = {
          description = "Rust project flake with crane and flake-parts";
          path = ./templates/rust;
        };
        rust-gpu = {
          description = "Rust project flake with crane and flake-parts, for running graphical projects for wayland";
          path = ./templates/rust-gpu;
        };
      };

      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-tree;
      formatter.aarch64-linux = nixpkgs.legacyPackages.aarch64-linux.nixfmt-tree;
    };
}
