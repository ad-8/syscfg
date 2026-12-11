let
  flake = builtins.getFlake (toString ./.);
  lib = flake.inputs.nixpkgs-stable.lib;

  # Names of the entries in an options tree whose `enable` is set to true.
  on = options:
    builtins.filter (
      name: let
        enable = options.${name}.enable or {};
      in
        (enable.isDefined or false) && enable.value
    ) (builtins.attrNames options);

  # Package names, sorted, each one once.
  names = packages: lib.unique (lib.sort lib.lessThan (map (p: p.name) packages));

  hm = host: host.options.home-manager.users.valueMeta.attrs.ax.configuration;

  pkgName = p: p.pname or (builtins.parseDrvName (p.name or "")).name;

  # A definition's packages, with per-item `mkIf` resolved.
  items = def:
    builtins.concatMap (
      p:
        if (p._type or null) == "if"
        then lib.optional p.condition p.content
        else [p]
    )
    def.value;

  inStore = path: def: lib.hasPrefix (toString path + "/") def.file;

  mine = inStore flake.outPath;

  labels = {
    nixpkgs-stable = "nixos";
    home-manager-stable = "home-manager";
  };

  # Where a definition comes from: `features/cli/nnn` style paths for your
  # own modules, `nixos: programs/nano.nix` style ones for the inputs.
  source = def: let
    relative = builtins.head (builtins.match "/nix/store/[^/]*/([^,]*).*" def.file);
    input = lib.findFirst (name: inStore flake.inputs.${name} def) null (
      builtins.attrNames flake.inputs
    );
    short = lib.removePrefix "modules/" (lib.removePrefix "nixos/modules/" relative);
  in
    if mine def
    then
      lib.removeSuffix "/default.nix" (
        lib.removePrefix "features/" (lib.removePrefix "modules/" relative)
      )
    else if input == null
    then relative
    else "${labels.${input} or input}: ${short}";

  # Where a package with this name is added, as "scope  source" lines.
  definedIn = scope: name: option:
    map (def: scope + "  " + source def) (
      builtins.filter (
        def: builtins.any (p: pkgName p == name) (items def)
      )
      option.definitionsWithLocations
    );

  # One row per package and file that adds it, for the system and Home Manager.
  rows = host: let
    fromOption = scope: option:
      builtins.concatMap (
        def:
          map (p: {
            inherit scope;
            pkg = pkgName p;
            version = p.version or "";
            description = p.meta.description or "";
            source = source def;
            mine = mine def;
          }) (items def)
      )
      option.definitionsWithLocations;
  in
    lib.unique (
      lib.sort (a: b:
        if a.pkg == b.pkg
        then a.source < b.source
        else a.pkg < b.pkg) (
        fromOption "system" host.options.environment.systemPackages
        ++ fromOption "hm" (hm host).options.home.packages
      )
    );

  # Rows as a text table with padded columns.
  table = columns: rows: let
    width = col: lib.foldl' (w: row: lib.max w (builtins.stringLength row.${col})) 0 rows;
    widths = map width columns;
    pad = w: s: s + lib.concatStrings (builtins.genList (_: " ") (w - builtins.stringLength s));
    trimEnd = s: lib.defaultTo "" (builtins.head (builtins.match "(.*[^ ])? *" s));
    line = row:
      trimEnd (lib.concatStringsSep "  " (lib.zipListsWith pad widths (map (col: row.${col}) columns)));
  in
    lib.concatMapStrings (row: line row + "\n") rows;

  columns = [
    "pkg"
    "version"
    "scope"
    "source"
  ];
in
  flake.nixosConfigurations
  // {
    /**
    Enabled NixOS services, e.g. `services ax-bee`.
    Includes ones NixOS turns on itself (dbus, nscd, ...).
    */
    services = host: on host.options.services;

    /**
    Enabled NixOS program modules (`programs.<name>.enable`), e.g.
    `programs ax-bee`. A module installs its package and configures it
    (fish: shell setup, steam: firewall, 32-bit libraries), so most of
    these also show up in `pkgs`.
    */
    programs = host: on host.options.programs;

    /**
    Enabled Home Manager program modules, e.g. `hmprograms ax-bee`.
    Like `programs`: installs the package and writes its config (git,
    btop, ...), so most of these also show up in `hmpkgs`.
    */
    hmprograms = host: on (hm host).options.programs;

    /**
    Everything installed system-wide (`environment.systemPackages`),
    sorted, each once, e.g. `pkgs ax-bee`. Yours plus what NixOS and
    enabled `programs` modules add; no dependencies. Plain packages here
    are only installed, not configured.
    */
    pkgs = host: names host.config.environment.systemPackages;

    /**
    Everything Home Manager installs (`home.packages`), sorted, each
    once, e.g. `hmpkgs ax-bee`. Yours plus what enabled `hmprograms`
    modules add.
    */
    hmpkgs = host: names host.config.home-manager.users.ax.home.packages;

    /**
    The files that add a package, with their scope (system or hm), e.g.
    `from ax-bee "chafa"`. Takes the package name without version.
    */
    from = host: name:
      definedIn "system" name host.options.environment.systemPackages
      ++ definedIn "hm    " name (hm host).options.home.packages;

    /**
    Table of every package with version, scope (system or hm) and the
    file that adds it, e.g. `:p origins ax-bee` in the repl.
    */
    origins = host: table columns (rows host);

    /**
    Like `origins`, but only packages your own modules list: no NixOS base
    set and no packages from `programs.<name>.enable`.
    */
    myorigins = host: table columns (builtins.filter (row: row.mine) (rows host));

    /**
    Like `origins`, plus each package's description.
    */
    longorigins = host: table (columns ++ ["description"]) (rows host);
  }
