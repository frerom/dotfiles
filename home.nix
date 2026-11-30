{ config, pkgs, ... }:
{
  # Home Manager needs a bit of information about you and the
  # paths it should manage.
  home.username = "frerom";
  home.homeDirectory = "/home/frerom";

  # This value determines the Home Manager release that your
  # configuration is compatible with. This helps avoid breakage
  # when a new Home Manager release introduces backwards
  # incompatible changes.
  #
  # You can update Home Manager without changing this value. See
  # the Home Manager release notes for a list of state version
  # changes in each release.
  home.stateVersion = "25.05";

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
  home.packages = with pkgs; [
	cowsay
	lolcat
	discord
        claude-code
	gh
	vim
  ];

  home.sessionVariables = {
    EDITOR = "vim";
  };

  programs.bash = {
    enable = true;
    sessionVariables = {
      EDITOR = "vim";
    };
    shellAliases = {
      # Bypass switchInhibitors check for nixos-rebuild
      nixos-rebuild = "NIXOS_NO_CHECK=1 nixos-rebuild";
    };
  };

  programs.git = {
       enable = true;
       settings = {
            user.name = "Fredrik Roman";
            user.email = "roman.fredrik@gmail.com";
            init.defaultBranch = "main";
            core.editor = "vim";
            url."git@github.com:".insteadOf = "https://github.com/";
        };
  };
  
  programs.emacs = {
  	enable = true;
  	package = pkgs.emacs;
  };
}
