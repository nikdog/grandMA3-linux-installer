# grandMA3 onPC installer for Linux

Shell scripts that unpack MA Lighting's grandMA3 console release and run it on a desktop Linux machine.

Forked from [routmoute/grandMA3-linux-installer](https://github.com/routmoute/grandMA3-linux-installer) (`master`). The original proved that the console binary runs outside MA's own hardware. This fork tightens the wiring around that discovery, then works towards running it the way MA does.

Not affiliated with or supported by MA Lighting. No MA software is included in this repository.

> **Current state:** grandMA3 is installed under `/root` and runs as root, as in the original. See [The plan](#the-plan).

## Requirements

- x86-64 machine that meets [MA's onPC requirements](https://help2.malighting.com/Page/grandMA3/onpc_system_requirements/en/)
- Arch Linux or Debian 12
- `bash`, `sudo`, `unzip`, `xmllint`, `sha256sum`

Arch Linux:

```
yay -S unzip libxml2 libprocps
```

Debian 12, as root:

```
apt install unzip libxml2-utils sudo
```

`web_daemon` links against `libprocps.so.8`. Arch provides it in the `libprocps` package above. Debian 12 needs the older Debian package, as root:

```
wget http://ftp.de.debian.org/debian/pool/main/p/procps/libprocps8_3.3.17-5_amd64.deb
```

```
apt install ./libprocps8_3.3.17-5_amd64.deb
```

## Install

1. Clone this repository.
2. Download the [grandMA3 console software](https://www.malighting.com/downloads/products/grandma3/) that matches `FULLVERSION` in the `version` file.
3. Put `grandMA3_stick_v<FULLVERSION>.zip` in the repository folder.
4. Run the installer. It asks for `sudo` when it needs it.

```
./installScript.sh
```

Start the console with `gma3_<VERSION>`, for example:

```
gma3_2.5.1
```

## Scripts

| Script | Action |
|---|---|
| `installScript.sh` | Verifies and installs the release named in `version` |
| `add_desktop_entry.sh` | Adds an application menu entry for that version |
| `remove_desktop_entry.sh` | Removes the menu entry and leaves the program installed |
| `prune.sh [N]` | Keeps the newest `N` versions (default 1), lists the rest and asks before deleting |
| `uninstall.sh` | Removes the version in `version`, or every version **including saves** |

## What changed from the original

| Area | Original | This fork |
|---|---|---|
| Privileges | Whole script started with `sudo` | Unpacks and verifies as your user; uses `sudo` for system writes |
| Manifest handling | `sed` turns the manifest into `mkdir` and `unzip` commands, which a root shell runs | The same `unzip` operations from a loop, after checking each name and destination |
| Integrity | None | SHA-256 of every installed packet checked against the manifest before anything is installed |
| Errors | A failed `xmllint` could still produce a launcher | `set -euo pipefail` |
| Working directory | Scripts had to be started from the repository folder | Scripts find their own folder |
| Launcher | Arguments dropped | Arguments passed through to `app_gma3` |
| Old versions | Removed one `version` file at a time, or all at once | `prune.sh` with a preview and confirmation |
| Menu entry | `add_debian_application.sh`, which failed if its icon folder existed without the icon | `add_desktop_entry.sh` and `remove_desktop_entry.sh` |
| Distributions | Debian 12 | Debian 12 and Arch Linux |
| Shell | `sh` | `bash` |

The checksums come from the same download as the packets. They catch a damaged file, not a deliberately altered one.

The rewritten scripts have been exercised in a sandbox on Arch Linux with the 2.5.1.1 release. That run did not start the console, and the rewrite has not been tried on Debian.

## The plan

On MA's system the software does not run as root. The install scripts inside the release packets show the intended arrangement, and the next stage is to rebuild it on a desktop distribution. Think of it as tracing a switchgear cabinet back to its drawing: each conductor gets a label before anything is moved.

- [ ] Create the `actual` symlink that points to the active `gma3_<VERSION>` folder
- [ ] Install for a `ma` user under `/home/ma/MALightingTechnology`, the path named in the release manifest
- [ ] Replace `sudo` with file capabilities (`setcap`) on `app_gma3` and `app_pu`
- [ ] Set `app_system` to `root:ma` with the setuid bit, as MA's script does
- [ ] Load `shared/third_party` without `LD_LIBRARY_PATH`, which Linux ignores for binaries with file capabilities
- [ ] Find where show files live and move them from `/root` without loss
- [ ] Test on real Arch Linux and Debian installs, including web remote and network output

None of these is implemented yet.

## Credits

- [routmoute](https://github.com/routmoute/grandMA3-linux-installer), author of the original installer
- johnsudaar and the [Audiofanzine forum thread](https://fr.audiofanzine.com/controleur-d-eclairage-informati/ma-lighting/grandma-onpc/forums/t.706000,grandma3-il-est-possible-de-le-faire-tourner-sur-linux.html) (French), credited by the original
