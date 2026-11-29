{ config, pkgs, upkgs, lib, moon, ... }:
{
  home.packages = [
    upkgs.vim-classic # Not in 26.05
    pkgs.update-nix-fetchgit
    pkgs.fzy # Fuzzy finder
  ];

  home.sessionVariables = {
    EDITOR = "vim";
    # Running "man <foo>" will open the manpage inside vim.
    # I'm not using vim-classic here since that's broken for some reason...
    MANPAGER = "${lib.getExe pkgs.vim} -M +MANPAGER -";
  };

  # Make the vim config directory a symlink to ./config. Note that this version
  # of Vim does not support the XDG directory specification. Oh well!
  home.file.".vim".source =
    config.satellite.dev.path # .
      "home/features/vim/config";

  # Ensure the undo & swap directories exists, and delete files inside them
  # after 7 days.
  systemd.user.tmpfiles.rules = [
    "d ${config.xdg.cacheHome}/vim/undo - - - 7d"
    "d ${config.xdg.cacheHome}/vim/swap - - - 7d"
  ];

  # We install plugins in the most rudimentary way possible — by simply cloning
  # them into a directory Vim can pick them up from!
  xdg.dataFile = {
    "vim/pack/nix/start/vim-keyzorn".source = moon.keyswirl.keyzorn.vim;

    "vim/pack/nix/start/vim-zig".source = pkgs.fetchgit {
      url = "https://codeberg.org/ziglang/zig.vim";
      rev = "73c2ffe85081993017efcee4d22d623eb0a6bc32";
      sha256 = "04ragq4n3zxjbh6wz944lc7iyrmhqbxp4q8anrrs245r7mnbj1qb";
    };

    "vim/pack/nix/start/vim-nix".source = pkgs.fetchFromGitHub {
      owner = "LnL7";
      repo = "vim-nix";
      rev = "7235c7ce2cea530cb6b59bc3e46d4bfe917d15c8";
      sha256 = "109narpbw9kbih7ai49p1zw7j2bj7nzpk3n02z80jcbgb48zqs8y";
    };

    "vim/pack/nix/start/vim-glsl".source = pkgs.fetchFromGitHub {
      owner = "stykhomyrov";
      repo = "vim-glsl";
      rev = "40dd0b143ef93f3930a8a409f60c1bb85e28b727";
      sha256 = "0m7c0z7f4zz4vnl0ls71grnish7m07kqz9n2jsrm6hsq5pjn36bp";
    };

    "vim/pack/nix/start/vim-hlsl".source = pkgs.fetchFromGitHub {
      owner = "beyondmarc";
      repo = "hlsl.vim";
      rev = "21131fd207fc471fff7faa9358f047ebfd3abc4b";
      sha256 = "1hgbf3z3d3wsdvz9qwizdgm28a62qcsgzgd6hsajngmv9p20mhkp";
    };

    # TODO: use II once that supports this
    "vim/pack/dev/start/vim-angelzorn".source =
      config.lib.file.mkOutOfStoreSymlink
        "/persist/data/home/moon/projects/personal/angelfold/angelzorn/vim";
  };
}
