# Copyright 2026 Jeff Marder
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{12..14} )

inherit desktop distutils-r1 optfeature xdg

DESCRIPTION="Design QR codes with your own shapes, colors and logo, and keep them in a library"
HOMEPAGE="https://github.com/jeffmarder/dotwork"
SRC_URI="https://github.com/jeffmarder/${PN}/archive/refs/tags/v${PV}.tar.gz -> ${P}.gh.tar.gz"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="!test? ( test )"

# Use Gentoo's PySide6 (not a PyPI wheel) so the KDE platform theme loads.
# QML imports QtCore, QtQuick, QtQuick.Controls, QtQuick.Dialogs,
# QtQuick.Effects and QtQuick.Layouts, all from qtdeclarative. libqrencode
# is loaded at run time through ctypes.
RDEPEND="
	dev-python/pyside:6[gui,qml,quick,svg,widgets,${PYTHON_USEDEP}]
	dev-qt/qtdeclarative:6
	dev-qt/qtsvg:6
	media-gfx/qrencode
"
# The scan tests build a small ZXing reader with the C++ compiler; without
# zxing-cpp they are skipped.
BDEPEND="
	test? (
		${RDEPEND}
		media-libs/zxing-cpp
		virtual/pkgconfig
	)
"

python_test() {
	local -x PYTHONPATH="${S}/src"
	local -x QT_QPA_PLATFORM=offscreen
	"${EPYTHON}" -m unittest discover -v -s tests || die "tests fail with ${EPYTHON}"
}

python_install_all() {
	distutils-r1_python_install_all

	domenu data/io.github.jeffmarder.Dotwork.desktop
	doicon -s scalable data/io.github.jeffmarder.Dotwork.svg
}

pkg_postinst() {
	xdg_pkg_postinst

	optfeature "the native KDE look for buttons and menus" kde-frameworks/qqc2-desktop-style
	optfeature "the icons on buttons and in menus" kde-frameworks/breeze-icons
}
