{ config, lib, ... }:

let
  cfg = config.hardening.home.firefox;
in
{
  config = lib.mkIf cfg.enable {
    programs.firefox = {
      enable = lib.mkDefault true;
      policies = {
        DisableTelemetry = lib.mkDefault true;
        DisableFirefoxStudies = lib.mkDefault true;
        DisablePocket = lib.mkDefault true;
        DisableFirefoxAccounts = lib.mkDefault true;
        OfferToSaveLogins = lib.mkDefault false;
        PasswordManagerEnabled = lib.mkDefault false;
        HttpsOnlyMode = lib.mkDefault "force_enabled";
        Preferences = {
          "signon.rememberSignons" = {
            Value = false;
            Status = "locked";
          };
          "dom.security.https_only_mode" = {
            Value = true;
            Status = "locked";
          };
        }
        // lib.optionalAttrs cfg.disableDoH {
          "network.trr.mode" = {
            Value = 5;
            Status = "locked";
          };
        };
      }
      // lib.optionalAttrs cfg.disableDoH {
        DNSOverHTTPS = {
          Enabled = false;
          Locked = true;
        };
      }
      // lib.optionalAttrs cfg.installUblockOrigin {
        ExtensionSettings."uBlock0@raymondhill.net" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
          installation_mode = "force_installed";
        };
      };
    };
  };
}
