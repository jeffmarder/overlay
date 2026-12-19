# Copyright 2026 Jeff Marder
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{12..14} )

inherit distutils-r1 systemd

DESCRIPTION="Fan speed controller for Framework laptops, with selectable fan curves"
HOMEPAGE="https://github.com/TamtamHero/fw-fanctrl"
SRC_URI="https://github.com/TamtamHero/${PN}/archive/refs/tags/v${PV}.tar.gz -> ${P}.gh.tar.gz"

LICENSE="BSD"
SLOT="0"
KEYWORDS="~amd64"

# Reads temperatures and sets fan duty by calling framework_tool from PATH.
# Upstream's install.sh also downloads its own framework_tool into /usr/bin;
# the Gentoo package is used instead.
RDEPEND="
	app-laptop/framework_tool
	<dev-python/jsonschema-5[${PYTHON_USEDEP}]
"

PATCHES=( "${FILESDIR}/smooth-fan-speed.patch" )

src_prepare() {
	distutils-r1_src_prepare

	local unit
	for unit in services/*.service; do
		sed -e "s|%PYTHON_SCRIPT_INSTALLATION_PATH%|${EPREFIX}/usr/bin/fw-fanctrl|" \
			-e "s|%SYSCONF_DIRECTORY%|${EPREFIX}/etc|" \
			-i "${unit}" || die
	done
}

python_install_all() {
	distutils-r1_python_install_all

	# fw-fanctrl.service runs the daemon; fw-fanctrl-suspend.service pauses
	# it across sleep (install.sh enables both).
	systemd_dounit services/fw-fanctrl.service services/fw-fanctrl-suspend.service

	# The daemon rewrites this file when strategies are changed with
	# `fw-fanctrl use`; CONFIG_PROTECT keeps local edits on upgrade.
	insinto /etc/fw-fanctrl
	doins src/fw_fanctrl/_resources/config.{json,schema.json}
}

pkg_postinst() {
	if [[ -z ${REPLACING_VERSIONS} ]]; then
		elog "Start the daemon and enable its sleep hook (enable only: starting"
		elog "the hook pauses fan control until the next resume):"
		elog "  systemctl enable --now fw-fanctrl.service"
		elog "  systemctl enable fw-fanctrl-suspend.service"
		elog "Strategies and the one used on battery (strategyOnDischarging)"
		elog "are set in /etc/fw-fanctrl/config.json."
	fi
}
