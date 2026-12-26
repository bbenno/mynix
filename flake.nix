{
  description = "NixOS modules for servers: features, profiles, roles and runtimes";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.zst";
    srvos = {
      url = "github:nix-community/srvos";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, ... }@inputs:
    let
      inherit (nixpkgs) lib;
      # Many flakeExposed systems (e.g. armv6l) cannot evaluate NixOS or build the formatter.
      forAllSystems = lib.genAttrs [
        "x86_64-linux"
        "aarch64-linux"
      ];
      mynix = import ./. { inherit inputs; };
      mkDocs =
        system:
        import ./docs.nix {
          inherit lib;
          pkgs = nixpkgs.legacyPackages.${system};
          nixosModules = mynix.nixosModules;
          repoUrl = "https://github.com/bbenno/mynix";
        };
      inherit (mynix.nixosModules)
        feature
        profile
        role
        runtime
        ;

      stub = {
        fileSystems."/" = {
          device = lib.mkDefault "/dev/vda1";
          fsType = lib.mkDefault "ext4";
        };
        boot.loader.grub.enable = false;
        system.stateVersion = "26.05";
        users.allowNoPasswordLogin = true;
      };
      combinations = {
        server = [ role.server ];
        motd = [
          role.server
          {
            services.fail2ban.enable = true;
            services.phpfpm.pools.www = {
              user = "nobody";
              settings = {
                "listen" = "/run/php.sock";
                "pm" = "static";
                "pm.max_children" = 1;
              };
            };
            mynix.motd.services."My App" = "myapp";
          }
        ];
        hetzner = [
          role.server
          runtime.hetzner
        ];
        hetzner-ipv6 = [
          runtime.hetzner
          { mynix.runtime.hetzner.ipv6Address = "2001:db8::1/64"; }
        ];
        router = [
          role.router
          { mynix.router.filterForward = true; }
        ];
        proxmox-ct = [ runtime.proxmox-ct ];
        proxmox-vm = [ runtime.proxmox-vm ];
        profiles = builtins.attrValues profile;
        nginx-hardening = [
          feature.nginx-hardening
          {
            services.nginx.enable = true;
            mynix.nginx.hardening.enable = true;
          }
        ];
        php-mail = [
          feature.php-mail
          {
            mynix.php-mail = {
              enable = true;
              pools = [ "www" ];
            };
            services.phpfpm.pools.www = {
              user = "nobody";
              phpOptions.log_errors = true;
              settings = {
                "listen" = "/run/php.sock";
                "pm" = "static";
                "pm.max_children" = 1;
              };
            };
          }
        ];
        alloy = [
          feature.alloy
          {
            mynix.alloy = {
              enable = true;
              environmentFile = "/run/secrets/alloy";
              exporters.ping_exporter.port = 9427;
              extraConfig = ''
                prometheus.exporter.unix "extra" { }
              '';
              prometheus = {
                url = "http://localhost:9090/api/prom/push";
                user = "u";
              };
              loki = {
                url = "http://localhost:3100/loki/api/v1/push";
                user = "u";
              };
            };
          }
        ];
        borg-home = [
          feature.borg-home
          {
            mynix.borg-home = {
              enable = true;
              repository = "ssh://u1@u1.example.org:23/./host";
              passwordFile = "/run/secrets/borg";
              remotePath = "borg-1.4";
            };
          }
        ];
        borg-storagebox = [
          feature.borg-storagebox
          {
            mynix.borg-storagebox = {
              account = "u1-sub1";
              archiveBaseName = "host";
              passphraseFile = "/run/secrets/borg-passphrase";
              sshKeyFile = "/run/secrets/borg-ssh-key";
              jobs.data.paths = [ "/var/lib" ];
            };
          }
        ];
        networkmanager-wireguard = [
          feature.networkmanager-wireguard
          {
            networking.networkmanager.enable = true;
            mynix.networkmanager-wireguard.profiles.office = {
              environmentFile = "/run/secrets/wg-office";
              users = [ "alice" ];
              mtu = 1300;
              peer = {
                publicKey = "WatzbWOEV4N8tkMReXNIyQduDL8NI5mASdpnld9uNAk=";
                endpoint = "vpn.example.org:51820";
                allowedIps = [ "10.0.0.0/24" ];
              };
            };
          }
        ];
        features = builtins.attrValues (builtins.removeAttrs feature [ "systemd-boot" ]) ++ [
          { mynix.no-auth-ssh.acknowledge = true; }
        ];
      };
    in
    mynix
    // {
      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);

      packages = forAllSystems (system: rec {
        docs = mkDocs system;
        default = docs;
      });

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell { packages = [ pkgs.reuse ]; };
        }
      );

      # Evaluate each module combination; building is left to consumers.
      # Checks build derivations, which only works for the CI runner's system.
      checks = lib.genAttrs [ "x86_64-linux" ] (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        lib.mapAttrs (
          name: modules:
          let
            eval = lib.nixosSystem {
              inherit system;
              modules = modules ++ [ stub ];
            };
          in
          pkgs.writeText "eval-${name}" (
            builtins.unsafeDiscardStringContext eval.config.system.build.toplevel.drvPath
          )
        ) combinations
        // {
          # The config generated by feature.alloy, exporters included, must be valid Alloy.
          alloy-feature =
            let
              eval = lib.nixosSystem {
                inherit system;
                modules = combinations.alloy ++ [ stub ];
              };
            in
            pkgs.runCommand "check-alloy-feature" { nativeBuildInputs = [ pkgs.grafana-alloy ]; } ''
              alloy validate ${eval.config.services.alloy.configPath}
              touch $out
            '';
          # An unquoted `=` in sendmail_path is an ini syntax error that truncates the value.
          php-mail-ini =
            let
              eval = lib.nixosSystem {
                inherit system;
                modules = combinations.php-mail ++ [ stub ];
              };
              ini = pkgs.writeText "pool.ini" (
                lib.generators.toKeyValue {
                  mkKeyValue = lib.generators.mkKeyValueDefault { } " = ";
                } eval.config.services.phpfpm.pools.www.phpOptions
              );
            in
            pkgs.runCommand "check-php-mail-ini" { nativeBuildInputs = [ pkgs.php ]; } ''
              php -n -c ${ini} -r 'exit(str_contains(ini_get("sendmail_path"), "--read-envelope-from -t") ? 0 : 1);'
              touch $out
            '';
          # Detected, per-pool and host-added entries show up; disabled services do not.
          motd-services =
            let
              eval = lib.nixosSystem {
                inherit system;
                modules = combinations.motd ++ [ stub ];
              };
              s = eval.config.programs.rust-motd.settings.service_status;
            in
            assert
              s == {
                SSH = "sshd";
                Accounts = "userborn";
                Firewall = "firewall";
                Fail2ban = "fail2ban";
                "PHP-FPM www" = "phpfpm-www";
                "My App" = "myapp";
              };
            pkgs.writeText "check-motd-services" (builtins.toJSON s);
          # All snippets together must form a valid Alloy config.
          user-files = pkgs.testers.runNixOSTest ./tests/user-files.nix;
          alloy =
            let
              dir = ./nixos/share/alloy;
              render =
                vars: file:
                builtins.replaceStrings (map (k: "@${k}@") (lib.attrNames vars)) (lib.attrValues vars) (
                  builtins.readFile "${dir}/${file}.alloy"
                );
              exporter =
                name: port: interval:
                render { inherit name port interval; } "exporter";
              config = pkgs.writeText "check.alloy" (
                lib.concatStringsSep "\n" (
                  [
                    (render {
                      prometheusUrl = "http://localhost:9090/api/prom/push";
                      prometheusUser = "user";
                      lokiUrl = "http://localhost:3100/loki/api/v1/push";
                      lokiUser = "user";
                    } "base")
                  ]
                  ++ map (f: builtins.readFile "${dir}/${f}.alloy") [
                    "check"
                    "linux"
                    "linux-logs"
                    "nginx"
                    "postgres"
                  ]
                  ++ [
                    (exporter "ping_exporter" "9427" "30s")
                    (exporter "storagebox_exporter" "9509" "300s")
                    (exporter "wireguard_exporter" "9586" "30s")
                  ]
                )
              );
            in
            pkgs.runCommand "check-alloy" { nativeBuildInputs = [ pkgs.grafana-alloy ]; } ''
              alloy validate ${config}
              touch $out
            '';
          # Strict build: broken links and undocumented modules fail.
          docs = mkDocs system;
          format = pkgs.runCommand "check-format" { nativeBuildInputs = [ pkgs.nixfmt ]; } ''
            nixfmt --check ${./.}/flake.nix ${./.}/default.nix ${./.}/docs.nix $(find ${./.}/nixos -name '*.nix')
            touch $out
          '';
        }
      );
    };
}
