{ pkgs, ... }:

{

  imports = [
    ./vibe.nix
  ];

  environment.systemPackages = with pkgs; [
    bat # cat alternative, colorize code outputs
    black # Python code formatter
    bun
    cargo
    clang-tools
    cmake
    ctop
    gcc
    gdb
    gh # GitHub CLI
    gnumake
    go
    grpcurl # like curl, but for gRPC
    just # command runner, like make
    lazygit # TUI for git
    nodejs
    pnpm
    pre-commit
    protobuf
    # Temporary workaround for python3.14-doc failing to build with sphinx 9.2.0.
    # Remove once https://github.com/NixOS/nixpkgs/issues/607229 (PR #607275) reaches nixos-unstable.
    (
      (python3.withPackages (
        pythonPkgs: with pythonPkgs; [
          ipython
          pandas
        ]
      )).overrideAttrs
        (old: {
          passthru = old.passthru // {
            doc = old.passthru.doc.overrideAttrs {
              preBuildSphinx = "ln -s Doc/tools tools";
            };
          };
        })
    )
    rustc
    treefmt
    uv
    xh # command line HTTP client, easier to use than curl
  ];

  programs.java.enable = true;
  programs.npm.enable = true;
  programs.starship.enable = true; # shell prompt

  virtualisation.docker = {
    enable = true;
    storageDriver = "btrfs";
  };

}
