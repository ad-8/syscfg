# repl.nix

Helpers to inspect a host's evaluated config: enabled services and programs,
installed packages, and which file adds each package. Every function takes a
host name. Run everything from `nixos-config/`.

Each call evaluates the whole host (1–4 s). The repl keeps it in memory, so
repeat calls there are fast.

## Functions

| Function | Shows |
|---|---|
| `services ax-bee` | enabled NixOS services |
| `programs ax-bee` | enabled NixOS programs |
| `hmprograms ax-bee` | enabled Home Manager programs |
| `pkgs ax-bee` | system packages, sorted, each once |
| `hmpkgs ax-bee` | Home Manager packages, sorted, each once |
| `from ax-bee "chafa"` | which files add a package |
| `origins ax-bee` | table: package, version, scope, source file |
| `myorigins ax-bee` | the same, only packages your own modules list |
| `longorigins ax-bee` | `origins` plus description |

`programs` lists modules turned on with `programs.<name>.enable`, which
install a package and configure it. `pkgs` lists everything installed, with
or without a module, so most `programs` also show up in `pkgs`, not the other
way around. Same split for `hmprograms` and `hmpkgs`.

Sources from your own modules show as `cli/nnn` or `base/core-settings.nix`. Files
from NixOS, Home Manager and other inputs get a label, e.g.
`nixos: programs/nano.nix` or `home-manager: programs/git.nix`.

`myorigins` leaves out the NixOS base set and packages installed by
`programs.<name>.enable` (git, btop, ...); those are in `origins` and
`hmprograms`.

## Repl

```fish
nix repl --file repl.nix
```

Inside the repl:

```
services ax-bee
programs ax-bee
hmprograms ax-bee
pkgs ax-bee
hmpkgs ax-bee
from ax-bee "chafa"
:p origins ax-bee
:p myorigins ax-bee
:p longorigins ax-bee
:doc origins
:r
```

The tables need `:p`, or they print as one quoted string. `:doc` shows a
function's help, and `:r` reloads after config changes.

To go one level down, assign the result to a name and use a dot. The first
access does the evaluation, later ones are instant:

```
h = ax-fuji
h.config.services.openssh.ports
```

The repl can't save output to a file: use `nix eval` from fish for that.

## Outside (fish)

Lists use `--json` with `jq`, tables use `--raw`.

```fish
nix eval --impure --json --expr 'with import ./repl.nix; services ax-bee' | jq -r '.[]'
nix eval --impure --json --expr 'with import ./repl.nix; programs ax-bee' | jq -r '.[]'
nix eval --impure --json --expr 'with import ./repl.nix; hmprograms ax-bee' | jq -r '.[]'
nix eval --impure --json --expr 'with import ./repl.nix; pkgs ax-bee' | jq -r '.[]'
nix eval --impure --json --expr 'with import ./repl.nix; hmpkgs ax-bee' | jq -r '.[]'
nix eval --impure --json --expr 'with import ./repl.nix; from ax-bee "chafa"' | jq -r '.[]'
nix eval --impure --raw --expr 'with import ./repl.nix; origins ax-bee'
nix eval --impure --raw --expr 'with import ./repl.nix; myorigins ax-bee'
nix eval --impure --raw --expr 'with import ./repl.nix; longorigins ax-bee'
```

## Save once, grep often

```fish
nix eval --impure --raw --expr 'with import ./repl.nix; longorigins ax-bee' > /tmp/ax-bee-origins.txt
rg chafa /tmp/ax-bee-origins.txt
```

Rerun the first line after config changes.

## Notes

- In a git checkout, the flake only sees files git knows about: `git add` new
  modules first.
- Packages show once per file that adds them, so one package can have several
  rows (e.g. `shadow`, added by three NixOS modules).
