# Copyright 2026 Jeff Marder
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop optfeature rpm xdg

DESCRIPTION="Audible audiobook manager (upstream self-contained build)"
HOMEPAGE="https://github.com/rmcrackan/Libation"
SRC_URI="https://github.com/rmcrackan/Libation/releases/download/v${PV}/Libation.${PV}-linux-chardonnay-amd64.rpm"
S="${WORKDIR}"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="-* ~amd64"
# Prebuilt upstream binaries, including the bundled .NET runtime.
RESTRICT="strip"
QA_PREBUILT="opt/libation/*"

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
	cp -a usr/lib64/libation "${ED}"/opt/libation || die

	# What the RPM's own install script does, pointing at /opt.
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
