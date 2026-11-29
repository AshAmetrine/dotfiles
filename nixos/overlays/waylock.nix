{ ... }: {
  nixpkgs.overlays = [
    (
      final: prev:
      let
        image = ./waylock/background.jpg;
      in
      {
        waylock = prev.waylock.overrideAttrs (oldAttrs: {
          version = "1.8.0-dev";
          src = prev.fetchFromGitea {
            domain = "codeberg.org";
            owner = "AshAmetrine";
            repo = "waylock";
            rev = "985378517c76b3d13e57c243d84519fef1764d93";
            sha256 = "sha256-kHK3+rwEME+CswTb1Faxv0zn9b2/oZhemtDtide7Bzg=";
          };
          # The fork reads its version from build.zig.zon.
          postPatch = "";
          zigBuildFlags = (oldAttrs.zigBuildFlags or [ ]) ++ [ "-Dimage=${image}" ];
          deps = prev.callPackage ./waylock/build.zig.zon.nix { };
        });
      }
    )
  ];
}
