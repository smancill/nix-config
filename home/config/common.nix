{ config, lib, ... }:

{
  options.common = {
    publicKey = lib.mkOption {
      type = lib.types.str;
      default = "";
      description = "Personal GPG public key.";
    };

    dropboxDirectory = lib.mkOption {
      type = lib.types.str;
      default = "";
      description = "Dropbox directory.";
    };
  };

  config = {
    common = {
      publicKey = "0x76A17828526F8940";
      dropboxDirectory = "${config.home.homeDirectory}/Dropbox";
    };
  };
}
