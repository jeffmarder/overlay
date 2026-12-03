# Copyright 2026 Jeff Marder
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit systemd

DESCRIPTION="Set the Framework laptop battery charge limit at every boot"
HOMEPAGE="https://github.com/FrameworkComputer/framework-system"
S="${WORKDIR}"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="app-laptop/framework_tool"

src_install() {
	systemd_dounit "${FILESDIR}"/framework-charge-limit.service
	insinto /etc
	doins "${FILESDIR}"/framework-charge-limit.conf
}

pkg_postinst() {
	if [[ -z ${REPLACING_VERSIONS} ]]; then
		elog "The limit (default 80%) is CHARGE_LIMIT in /etc/framework-charge-limit.conf."
		elog "Enable it with:"
		elog "  systemctl enable --now framework-charge-limit.service"
	fi
}
