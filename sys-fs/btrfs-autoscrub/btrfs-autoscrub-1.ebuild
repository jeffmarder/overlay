# Copyright 2026 Jeff Marder
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit systemd

DESCRIPTION="Monthly btrfs scrub timer, one instance per filesystem"
HOMEPAGE="https://btrfs.readthedocs.io/en/latest/Scrub.html"
S="${WORKDIR}"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="sys-fs/btrfs-progs"

src_install() {
	systemd_dounit "${FILESDIR}"/btrfs-scrub@.{service,timer}
}

pkg_postinst() {
	if [[ -z ${REPLACING_VERSIONS} ]]; then
		elog "Enable one timer per btrfs filesystem; the instance is the escaped"
		elog "mount point (systemd-escape --path). For /:"
		elog "  systemctl enable --now btrfs-scrub@-.timer"
		elog "Subvolumes of the same filesystem (e.g. /home) are covered by scrubbing /."
	fi
}
