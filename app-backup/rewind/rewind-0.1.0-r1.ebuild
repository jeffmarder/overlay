# Copyright 2026 Jeff Marder
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{12..14} )

inherit desktop distutils-r1 optfeature xdg

# v0.1.0 is not tagged upstream yet: fetch the commit that set the version.
# Once the tag exists, switch SRC_URI to archive/refs/tags/v${PV} and drop S.
COMMIT="b2820354e8128ccb57de503a766b28fcd414a61d"

DESCRIPTION="Browse and restore earlier versions of your files from Btrfs/Snapper home snapshots"
HOMEPAGE="https://github.com/jeffmarder/rewind"
SRC_URI="https://github.com/jeffmarder/${PN}/archive/${COMMIT}.tar.gz -> ${P}.gh.tar.gz"
S="${WORKDIR}/${PN}-${COMMIT}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="!test? ( test )"

# Use Gentoo's PySide6 (not a PyPI wheel) so the KDE platform theme loads.
# QML imports QtQuick, QtQuick.Controls, QtQuick.Layouts and QtQuick.Effects;
# the privileged helper talks to the system bus through jeepney.
RDEPEND="
	dev-python/jeepney[${PYTHON_USEDEP}]
	dev-python/pyside:6[gui,qml,quick,widgets,${PYTHON_USEDEP}]
	dev-qt/qtdeclarative:6
	dev-qt/qtsvg:6
	sys-apps/dbus
	sys-apps/systemd
	sys-auth/polkit
"
BDEPEND="
	test? ( ${RDEPEND} )
"

PATCHES=(
	# Gentoo's PySide before 6.12 has no QtQuickControls2 module; set the
	# Controls style through QT_QUICK_CONTROLS_STYLE instead. Upstream after
	# b282035.
	"${FILESDIR}"/${P}-no-qtquickcontrols2.patch
)

src_prepare() {
	distutils-r1_src_prepare

	# The unit points at /usr/share/doc/rewind/README.md; Gentoo installs
	# docs compressed under ${PF}.
	sed -i "s|^Documentation=.*|Documentation=${HOMEPAGE}|" \
		helper/rewind-helper.service || die
}

python_test() {
	local -x PYTHONPATH="${S}/src:${S}/tests"
	local -x QT_QPA_PLATFORM=offscreen
	"${EPYTHON}" -m unittest discover -v -s tests || die "tests fail with ${EPYTHON}"
}

python_install_all() {
	distutils-r1_python_install_all

	# The privileged helper: a root-owned copy of its code in /usr/lib/rewind
	# plus its D-Bus, systemd and polkit files. It starts on demand when
	# Rewind asks the system bus for it; nothing needs enabling.
	DESTDIR="${D}" sh helper/install.sh || die
	# Pin the launcher to the interpreter jeepney was installed for, rather
	# than whatever python-exec picks for /usr/bin/python3.
	python_fix_shebang "${ED}"/usr/lib/rewind/rewind-helper
	python_optimize "${ED}"/usr/lib/rewind/python

	domenu data/io.github.jeffmarder.Rewind.desktop
	doicon -s scalable data/io.github.jeffmarder.Rewind.svg
	insinto /usr/share/metainfo
	doins data/io.github.jeffmarder.Rewind.metainfo.xml
	insinto /usr/share/kio/servicemenus
	doins integrations/dolphin/rewind-{folder,file}.desktop
}

pkg_postinst() {
	xdg_pkg_postinst

	optfeature "taking the home snapshots that Rewind browses" app-backup/snapper
	optfeature "the native KDE look for buttons and menus" kde-frameworks/qqc2-desktop-style
	optfeature "file and folder icons" kde-frameworks/breeze-icons
	optfeature "\"Browse History\" and \"View Previous Versions\" in the right-click menu" kde-apps/dolphin

	if [[ -z ${REPLACING_VERSIONS} ]]; then
		elog "The snapshot helper is started by the system bus on demand. If the"
		elog "system bus was running before this install, reload it once so it"
		elog "sees the new policy:"
		elog "  systemctl daemon-reload && systemctl reload dbus.service"
	fi
}
