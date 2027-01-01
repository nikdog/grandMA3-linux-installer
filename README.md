# grandMA3 onPC for Linux

Installers that unpack MA Lighting's grandMA3 console release and run it on a desktop Linux machine, as an ordinary user.

Not affiliated with or supported by MA Lighting. No MA software is included in this repository. Packages you build from it contain MA's software and must not be redistributed. Read MA's licence agreement, shown at first start: it restricts which hardware the software may be used on.

## From one cabinet to a drawing

[routmoute/grandMA3-linux-installer](https://github.com/routmoute/grandMA3-linux-installer) proved that the console binary runs outside MA's own hardware. Its scripts unpack into `/root` and start the console with `sudo`.

This project greenfields those scripts. The wiring was traced again from the release: the manifest names every packet, its checksum and its destination, and the packets' install scripts show that the active version is reached through a link called `actual`. Each conductor now has a label.

| | routmoute scripts | This project |
|---|---|---|
| Runs as | `root` | You |
| Program | `/root/MALightingTechnology` | `/opt/grandma3`, owned by root |
| Shows and settings | `/root` | `~/MALightingTechnology` |
| Active version | Named in the launcher | `actual` link |
| Integrity | Unchecked | SHA-256 of each installed packet against the manifest |
| Menu entry | Separate script | Installed by default |
| Window | Decorated | Full screen |

MA's console runs the software as its `ma` user, from that user's home folder. Here your account takes that role: the console follows `$HOME`. No `ma` account, `setcap` or setuid helper is installed.

The checksums come from the same download as the packets. They catch a damaged file, not a deliberately altered one.

## Status

| Function | State |
|---|---|
| onPC user interface and patching | Works, in **recovery mode** |
| Saving and reloading a show | Works |
| DMX, Art-Net and sACN output | Not tested. MA grants output parameters through its own hardware |
| Command Wing | Not tested. It might work with the installed udev rule, but likely needs a kernel module, which is not written |
| Web remote | Not tested |

The console shows "This application is running RECOVERY mode" in red along its lower edge. The cause is unknown.

Testing was done on Arch Linux with release 2.5.1.1, inside a sandbox without network or USB devices.

## Install

1. Clone this repository.
2. Download the [grandMA3 console software](https://www.malighting.com/downloads/products/grandma3/).
3. Put `grandMA3_stick_v<version>.zip` in the repository folder, keeping MA's file name.
4. Run one of the following. With several releases in the folder, you are asked which one.

| System | Command | Tested |
|---|---|---|
| Arch Linux | `./set_PKGBUILD_ver.zsh && makepkg -si` | Built and started in the sandbox |
| Any distribution | `./install.sh` | Installed to a test folder and started in the sandbox |
| Debian | `packaging/build-deb.sh`, then `sudo apt install ./grandma3-onpc_*.deb` | **Untested** |
| RPM distributions | `packaging/build-rpm.sh`, then `sudo dnf install ./grandma3-onpc-*.rpm` | **Untested** |

To skip the question, name the release: `./set_PKGBUILD_ver.zsh <version>`, `./install.sh --zip FILE`, or a zip path as the argument to `packaging/build-deb.sh` or `build-rpm.sh`.

`makepkg` and the build scripts need `unzip` and `xmllint`. `libprocps` on Arch comes from the AUR, so install it first: `yay -S libprocps`. `./install.sh` installs no dependencies; the list is in `PKGBUILD`.

Start **grandMA3 onPC** from the application menu, or run:

```
grandma3
```

The first start of each version copies the program, about 1.3 GB, into `~/MALightingTechnology`.

| Option | Action |
|---|---|
| `grandma3 --windowed` | Keeps the title bar and panel |
| `GRANDMA3_VERSION=2.5.1 grandma3` | Starts a particular installed version |

Full screen uses the X11 hint `_NET_WM_STATE_FULLSCREEN`, also under XWayland, through `xdotool` or `wmctrl`. It has been tried on KDE Plasma (Wayland) only.

## Remove

| Installed with | Command |
|---|---|
| `makepkg` | `yay -R grandma3-onpc` |
| `install.sh` | `./install.sh --uninstall` |
| `.deb` | `sudo apt remove grandma3-onpc` |
| `.rpm` | `sudo dnf remove grandma3-onpc` |

Your `~/MALightingTechnology` folder stays.

### An older `/root` install

```
./remove-legacy.sh --dry-run
```

```
./remove-legacy.sh
```

The script archives shows and settings to `~/gma3-legacy-backup-<date>.tar.gz`, then removes the old program, launchers and menu entries.

### Import the archive

```
./import-archive.sh --dry-run
```

```
./import-archive.sh
```

The importer takes the newest archive in your home folder, or the one named as an argument. Show files, backups and `onpc` settings from every old version go to one installed version (you are asked if there are several, or set `GRANDMA3_VERSION`); the libraries merge into `~/MALightingTechnology/gma3_library`. Existing files are not overwritten, and a different show with the same name is saved as `<name>_from-<version>.show`. Opening an older show in a newer release has not been tested.

## Known faults

- The console sometimes exits with status 4 during start. The cause is unknown; start it again.
- The console can ignore `SIGTERM`.
- Started from the menu, output goes to `~/MALightingTechnology/grandma3.log`.

## Layout

| File | Role |
|---|---|
| `packaging/stage.sh` | Verifies the release and builds the file tree that all installers share |
| `packaging/grandma3` | Launcher |
| `packaging/70-grandma3.rules` | USB access for MA hardware |
| `packaging/release.sh` | Finds release zips and asks which version |
| `set_PKGBUILD_ver.zsh` | Writes the release version into `PKGBUILD` |

## Credits

- [routmoute](https://github.com/routmoute/grandMA3-linux-installer), author of the original installer and source of the icon
- johnsudaar and the [Audiofanzine forum thread](https://fr.audiofanzine.com/controleur-d-eclairage-informati/ma-lighting/grandma-onpc/forums/t.706000,grandma3-il-est-possible-de-le-faire-tourner-sur-linux.html) (French), credited by the original
