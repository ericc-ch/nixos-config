{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-25.11";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Local-first dictation. Its nixpkgs must follow ours: a Hex built against
    # an older glibc finds no Vulkan adapter and its window never opens.
    hex = {
      url = "github:anomalyco/hex";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    # Lets agents see and use the desktop. Keeps its own nixpkgs, so this is
    # the build its tests ran on.
    bloodbend.url = "github:ericc-ch/bloodbend";
  };

  outputs =
    {
      nixpkgs,
      nixpkgs-stable,
      home-manager,
      hex,
      bloodbend,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs-stable = import nixpkgs-stable {
        inherit system;
        config.allowUnfree = true;
      };

      mkMachine =
        hostname:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit pkgs-stable; };
          modules = [
            ./machines/shared.nix
            ./machines/${hostname}
            home-manager.nixosModules.home-manager
            {
              nixpkgs.overlays = [
                (final: prev: {
                  # ly = pkgs-stable.ly;
                  helium-browser = prev.callPackage ./pkgs/helium-browser { };
                  executor-browse = prev.callPackage ./pkgs/executor-browse { };
                  google-chrome-dev = prev.callPackage ./pkgs/google-chrome-dev { };
                  zen-browser = (prev.callPackage ./pkgs/zen-browser { }).default;
                  grok-bot = prev.callPackage ./pkgs/grok-bot { };
                  # TODO: Remove once nixpkgs's proton-vpn pname matches the
                  # project metadata name (proton-vpn-gtk-app), as required by
                  # pythonMetadataCheckPhase.
                  proton-vpn = prev.proton-vpn.overrideAttrs {
                    pname = "proton-vpn-gtk-app";
                  };
                  # TODO: Remove once nixpkgs places the pre-fetched nvtop copy
                  # where magpie's build.rs expects it:
                  # debug/build/magpie-platform-linux/native, not debug/build/native.
                  mission-center = prev.mission-center.overrideAttrs (old: {
                    postPatch = old.postPatch + ''
                      mkdir -p $SRC_DIR/build/subprojects/magpie/src/debug/build/magpie-platform-linux
                      ln -sfn ../native $SRC_DIR/build/subprojects/magpie/src/debug/build/magpie-platform-linux/native
                    '';
                  });
                  zcode = prev.callPackage ./pkgs/zcode { };
                  chatgpt = prev.callPackage ./pkgs/chatgpt { };
                  opencode-desktop = prev.callPackage ./pkgs/opencode-desktop { };
                  t3 = prev.callPackage ./pkgs/t3 { };
                  # niri advertises the GNOME portal's GlobalShortcuts
                  # interface, but its backend is GNOME Shell, which is not
                  # running here, so every bind is rejected. Hex treats that
                  # rejection as fatal instead of falling back to `hex`
                  # commands, which leaves its listener off. Dropping the
                  # interface makes Hex take the commands path; bind them in
                  # niri (dotfiles/.config/niri/binds.kdl). Revisit when Hex
                  # falls back on its own or niri implements the portal.
                  xdg-desktop-portal-gnome =
                    prev.runCommand "xdg-desktop-portal-gnome-without-global-shortcuts" { }
                      ''
                        cp -r --no-preserve=mode ${prev.xdg-desktop-portal-gnome} $out
                        substituteInPlace $out/share/xdg-desktop-portal/portals/gnome.portal \
                          --replace-fail 'org.freedesktop.impl.portal.GlobalShortcuts;' ""
                      '';
                })
              ];
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.extraSpecialArgs = { inherit hex bloodbend; };
            }
          ];
        };
    in
    {
      nixosConfigurations = {
        hp240g5 = mkMachine "hp240g5";
        gl503ge = mkMachine "gl503ge";
      };
    };
}
