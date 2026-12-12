{pkgs, ...}: {
  home.packages = [pkgs.git-credential-manager];

  programs.git = {
    enable = true;
    settings.user.useConfigOnly = true;
    settings.credential = {
      credentialStore = "secretservice";
      "https://github.com".helper = "${pkgs.git-credential-manager}/bin/git-credential-manager";
    };
    # Git reads personal and work identities from this unmanaged, local file.
    includes = [{path = "~/.config/git/local.inc";}];
  };
}
