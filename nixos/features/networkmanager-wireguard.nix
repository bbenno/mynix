# WireGuard tunnels as NetworkManager profiles that connect for the permitted users.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.mynix.networkmanager-wireguard;

  # Fixed per name, so a rewritten profile updates the same connection.
  uuid =
    name:
    let
      h = builtins.hashString "md5" name;
      s = builtins.substring;
    in
    "${s 0 8 h}-${s 8 4 h}-${s 12 4 h}-${s 16 4 h}-${s 20 12 h}";
  prefix = name: "WG_" + lib.toUpper (lib.replaceStrings [ "-" ] [ "_" ] name);

  profile =
    name: p:
    let
      v = prefix name;
    in
    {
      connection = {
        id = p.id;
        uuid = if p.uuid != null then p.uuid else uuid name;
        type = "wireguard";
        interface-name = p.interface;
        autoconnect = "true";
        permissions = lib.concatMapStrings (u: "user:${u};") p.users;
      };
      wireguard = {
        private-key = "\$${v}_PRIVATE_KEY";
      }
      // lib.optionalAttrs (p.mtu != null) { mtu = toString p.mtu; };
      "wireguard-peer.${p.peer.publicKey}" = {
        inherit (p.peer) endpoint;
        allowed-ips = lib.concatMapStrings (ip: "${ip};") p.peer.allowedIps;
        preshared-key = "\$${v}_PSK";
        preshared-key-flags = "0";
        persistent-keepalive = toString p.peer.keepalive;
      };
      ipv4 = {
        method = "manual";
        address1 = "\$${v}_ADDRESS";
        never-default = "true";
      };
      ipv6.method = "ignore";
    };
in
{
  options.mynix.networkmanager-wireguard.profiles = lib.mkOption {
    default = { };
    description = ''
      Tunnels by connection name. Each `environmentFile` defines `WG_<NAME>_PRIVATE_KEY`,
      `WG_<NAME>_PSK` and `WG_<NAME>_ADDRESS` (name upper-cased, `-` as `_`).
    '';
    type = lib.types.attrsOf (
      lib.types.submodule (
        { name, ... }:
        {
          options = {
            id = lib.mkOption {
              type = lib.types.str;
              default = name;
              description = "Connection id, shown in the network applet.";
            };
            uuid = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Connection UUID; derived from the name when unset. Renaming a profile leaves the old one in `/run` until reboot.";
            };
            interface = lib.mkOption {
              type = lib.types.str;
              default = name;
              description = "Interface name (at most 15 characters).";
            };
            environmentFile = lib.mkOption {
              type = lib.types.str;
              example = "/run/secrets/wireguard-office";
              description = "Runtime path of the dotenv file with the secrets.";
            };
            users = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = [ ];
              description = "Users allowed to use the tunnel (at least one: an empty list would permit everyone); it connects when one is logged in.";
            };
            mtu = lib.mkOption {
              type = lib.types.nullOr lib.types.int;
              default = null;
              description = "Interface MTU.";
            };
            peer = {
              publicKey = lib.mkOption {
                type = lib.types.str;
                description = "Public key of the peer.";
              };
              endpoint = lib.mkOption {
                type = lib.types.str;
                example = "vpn.example.org:51820";
                description = "Peer address and port.";
              };
              allowedIps = lib.mkOption {
                type = lib.types.listOf lib.types.str;
                description = "Networks routed through the tunnel; it never becomes the default route.";
              };
              keepalive = lib.mkOption {
                type = lib.types.int;
                default = 25;
                description = "Persistent keepalive in seconds.";
              };
            };
          };
        }
      )
    );
  };

  config = lib.mkIf (cfg.profiles != { }) {
    assertions = lib.mapAttrsToList (name: p: {
      assertion = p.users != [ ];
      message = "mynix.networkmanager-wireguard.profiles.${name}.users is empty, which NetworkManager treats as every user.";
    }) cfg.profiles;

    # NetworkManager misses a new profile file on the first reload.
    systemd.services.NetworkManager-ensure-profiles.serviceConfig.ExecStartPost =
      "${pkgs.networkmanager}/bin/nmcli connection reload";
    networking.networkmanager.ensureProfiles = {
      environmentFiles = lib.mapAttrsToList (_: p: p.environmentFile) cfg.profiles;
      profiles = lib.mapAttrs profile cfg.profiles;
    };
  };
}
