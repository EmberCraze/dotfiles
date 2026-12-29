# NixOS configuration

| File | Applies to |
| --- | --- |
| `configuration.common.nix` | All machines |
| `configuration.personal.laptop.nix` | Personal laptop only |
| `configuration.personal.desktop.nix` | Personal desktop only |
| `configuration.nix` | Work laptop only |
| `scripts/` | Browser wrapper scripts used by `configuration.common.nix` |

Each machine file imports `configuration.common.nix`. Never import more than one
machine file on the same machine.

Each machine also has its own `/etc/nixos/configuration.nix`, which is not in
this repo. It holds the bootloader, hostname and `system.stateVersion`, and
imports `hardware-configuration.nix` plus that machine's file from here. On the
personal laptop:

```nix
imports = [
  ./hardware-configuration.nix
  /home/embercraze/develop/dotfiles/files/.config/nixos/configuration.personal.laptop.nix
];
```

On the work laptop, the second path should end in `configuration.nix`; on the
personal desktop, in `configuration.personal.desktop.nix`.

## Add or remove a package

1. Find its name at <https://search.nixos.org/packages> (unstable channel).
2. Edit the right list:
   - All machines: `my.sharedUserPackages` in `configuration.common.nix`
   - One machine: `users.users.embercraze.packages` in that machine's file
3. Apply it:

   ```sh
   sudo nixos-rebuild switch
   ```

To remove a shared package from only one machine, move it from
`configuration.common.nix` to the other machines' files.

If a program has a NixOS option (`programs.<name>.enable` or
`services.<name>.enable`), prefer that over adding the package. Search at
<https://search.nixos.org/options>.

Changes to the common file reach the other machines once you commit, push, pull
there, and rebuild.

## Upgrade everything

`--upgrade` updates the whole system, so it isn't needed just to add a package.

```sh
sudo nixos-rebuild switch --upgrade
```

If a package fails to build, the running system stays as it was, but the channel
has already moved forward. Go back to the previous channel and rebuild:

```sh
sudo nix-channel --rollback
sudo nixos-rebuild switch
```

Then try the upgrade again later, or remove the broken package.

## Undo a rebuild

```sh
sudo nixos-rebuild switch --rollback
```

Or pick an older generation in the boot menu.

## Test without applying

```sh
nixos-rebuild build    # builds only; leaves a ./result symlink you can delete
```

This doesn't need `sudo`, but can use a different channel than `sudo` does if
your user has its own (check with `nix-channel --list`).
