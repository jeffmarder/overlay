# Copyright 2026 Jeff Marder
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop systemd xdg

DESCRIPTION="NetBird mesh VPN client (upstream prebuilt binaries)"
HOMEPAGE="https://netbird.io https://github.com/netbirdio/netbird"
BASE_URI="https://github.com/netbirdio/netbird/releases/download/v${PV}"
SRC_URI="
	${BASE_URI}/netbird_${PV}_linux_amd64.tar.gz
	gui? ( ${BASE_URI}/netbird-ui_${PV}_linux_amd64.rpm )
"
S="${WORKDIR}"

# The client is BSD-3-Clause; only the server parts (not shipped here) are AGPL.
LICENSE="BSD"
SLOT="0"
KEYWORDS="-* ~amd64"
IUSE="+gui"
RESTRICT="strip"
QA_PREBUILT="usr/bin/netbird usr/bin/netbird-ui"

# netbird is a static Go binary. netbird-ui is a Wails app linked against
# GTK 4 and WebKitGTK 6 (ldd of the 0.84.1 build).
# Unpacked with bsdtar: rpm.eclass's rpm2tar fails on these (nfpm-built) RPMs.
BDEPEND="app-arch/libarchive"
RDEPEND="
	gui? (
		dev-libs/glib:2
		gui-libs/gtk:4
		net-libs/libsoup:3.0
		net-libs/webkit-gtk:6
		x11-libs/cairo
		x11-libs/libX11
	)
"

src_unpack() {
	unpack netbird_${PV}_linux_amd64.tar.gz
	if use gui; then
		bsdtar -xf "${DISTDIR}"/netbird-ui_${PV}_linux_amd64.rpm -C "${WORKDIR}" || die
	fi
}

src_install() {
	dobin netbird
	dodoc README.md
	systemd_dounit "${FILESDIR}"/netbird.service

	if use gui; then
		dobin usr/bin/netbird-ui
		domenu usr/share/applications/org.wails.netbird.desktop
		doicon usr/share/pixmaps/netbird.png
		insinto /usr/share/polkit-1/actions
		doins usr/share/polkit-1/actions/io.netbird.settings.policy
	fi
}

pkg_postinst() {
	xdg_pkg_postinst
	if [[ -z ${REPLACING_VERSIONS} ]]; then
		elog "Start the daemon and connect:"
		elog "  systemctl enable --now netbird"
		elog "  netbird up"
		use gui && elog "Tray app: 'NetBird' in the app menu (add it to Autostart to start at login)."
	fi
}
