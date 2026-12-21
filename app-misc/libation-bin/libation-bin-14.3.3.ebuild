# Copyright 2026 Jeff Marder
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop optfeature unpacker xdg

DESCRIPTION="Audible audiobook manager (upstream self-contained build)"
HOMEPAGE="https://github.com/LibationOrg/Libation"
# The .deb, not the RPM: from 14.3 the RPM has a zstd payload that rpm2tar
# (app-arch/rpm2targz 2021.03.16) cannot unpack.
SRC_URI="https://github.com/LibationOrg/Libation/releases/download/v${PV}/Libation.${PV}-linux-chardonnay-amd64.deb"
S="${WORKDIR}"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="-* ~amd64"
# Prebuilt upstream binaries, including the bundled .NET runtime.
RESTRICT="strip"
QA_PREBUILT="opt/libation/*"

BDEPEND="$(unpacker_src_uri_depends)"

# Linked directly (ldd) or loaded at runtime (dlopen) by the bundled runtime,
# SkiaSharp and Avalonia. glibc and libstdc++ come with @system.
RDEPEND="
	!app-misc/libation
	app-arch/bzip2
	dev-libs/expat
	dev-libs/icu
	dev-libs/openssl
	media-libs/fontconfig
	media-libs/freetype
	media-libs/libglvnd
	media-libs/libpng
	virtual/zlib
	x11-libs/libICE
	x11-libs/libSM
	x11-libs/libX11
	x11-libs/libXcursor
	x11-libs/libXi
	x11-libs/libXrandr
"

src_install() {
	# Keep upstream's file modes (the launchers are executable).
	dodir /opt
	cp -a usr/lib/libation "${ED}"/opt/libation || die

	# The runtime's LTTng trace provider, the one file here that needs
	# liblttng-ust. Upstream's 14.2.5 build did not ship it.
	rm "${ED}"/opt/libation/libcoreclrtraceptprovider.so || die

	# What the package's own install script does, pointing at /opt.
	dosym ../../opt/libation/Libation /usr/bin/libation
	dosym ../../opt/libation/LibationCli /usr/bin/libationcli
	dosym ../../opt/libation/Hangover /usr/bin/hangover

	doicon -s scalable usr/share/icons/hicolor/scalable/apps/libation.svg
	domenu usr/share/applications/Libation.desktop
}

pkg_postinst() {
	xdg_pkg_postinst
	optfeature "the embedded web view (Audible sign-in inside the app)" net-libs/webkit-gtk:4.1
}
