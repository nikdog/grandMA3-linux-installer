# Maintainer: Nikolaus Lindberg
# Builds a package from a release zip you downloaded from MA Lighting.
# The package contains MA's software: do not redistribute it.
. "${BASH_SOURCE[0]%/*}/version"

pkgname=grandma3-onpc
pkgver=$FULLVERSION
pkgrel=1
pkgdesc="grandMA3 onPC, launched per user from /opt"
arch=('x86_64')
url="https://www.malighting.com/"
license=('LicenseRef-MA-Lighting-EULA')
depends=(alsa-lib at-spi2-core avahi bash bzip2 dbus expat fontconfig freetype2 glib2
         glibc gnutls libdrm libgcc libglvnd libprocps libstdc++ libva libx11 libxcb
         libxcomposite libxcursor libxdamage libxext libxfixes libxi libxinerama
         libxkbcommon libxrandr libxv libxxf86vm mesa nspr nss sdl2-compat
         systemd-libs util-linux-libs wayland xdotool zlib)
makedepends=(unzip libxml2)
optdepends=('networkmanager: network settings inside the console'
            'ethtool: network details'
            'net-tools: network details')
source=("grandMA3_stick_v$pkgver.zip")
noextract=("${source[@]}")
sha256sums=('SKIP')  # every packet is checked against MA's manifest in stage.sh
options=('!strip' '!debug')

package() {
    "$startdir/packaging/stage.sh" "$srcdir/grandMA3_stick_v$pkgver.zip" "$pkgdir"
}
