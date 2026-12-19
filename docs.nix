# Documentation site: hand-written pages in docs/ plus the generated option reference.
{
  pkgs,
  lib,
  nixosModules,
  repoUrl,
}:
let
  # `install` needs disko, so it is documented by hand and left out here.
  groups = {
    feature = "features";
    profile = "profiles";
    role = "roles";
    runtime = "runtimes";
  };

  eval = lib.nixosSystem {
    inherit (pkgs.stdenv.hostPlatform) system;
    modules = lib.concatMap (group: lib.attrValues nixosModules.${group}) (lib.attrNames groups);
  };

  src = toString ./.;
  optionsDoc = pkgs.nixosOptionsDoc {
    options = { inherit (eval.options) mynix; };
    transformOptions =
      option:
      option
      // {
        declarations = map (
          decl:
          let
            file = toString decl;
          in
          if lib.hasPrefix "${src}/" file then
            rec {
              name = lib.removePrefix "${src}/" file;
              url = "${repoUrl}/blob/master/${name}";
            }
          else
            decl
        ) option.declarations;
      };
  };

  # Every module of a group needs a heading `## `group.name`` on the group's page.
  documented = lib.concatStringsSep "\n" (
    lib.concatLists (
      lib.mapAttrsToList (
        group: page:
        map (name: ''
          grep -qxF '## `${group}.${name}`' docs/${page}.md || { echo 'undocumented: ${group}.${name}'; exit 1; }
        '') (lib.attrNames nixosModules.${group})
      ) groups
      ++ [
        (map (name: ''
          grep -qxF '## `install.${name}`' docs/install.md || { echo 'undocumented: install.${name}'; exit 1; }
        '') (lib.attrNames nixosModules.install))
      ]
    )
  );
in
pkgs.runCommand "mynix-docs"
  {
    nativeBuildInputs = [
      (pkgs.python3.withPackages (p: [
        p.mkdocs
        p.mkdocs-material
      ]))
    ];
  }
  ''
    cp -r ${./docs} docs
    chmod -R u+w docs
    cp ${./mkdocs.yml} mkdocs.yml
    ${documented}
    { echo '# Options'; echo; cat ${optionsDoc.optionsCommonMark}; } > docs/options.md
    mkdocs build --strict --site-dir $out
  ''
