{ srvos, ... }: {
  imports = [ srvos.nixosModules.server ];

  boot.tmp.useTmpfs = true;
}
