# Copyright 2026 Jeff Marder
# Distributed under the terms of the GNU General Public License v2

# Which services my machines enable, by role. A preset is systemd's default for
# "systemctl preset": it enables nothing by itself. See pkg_postinst.
# One file per role in files/; bump the version when one changes.

EAPI=8

DESCRIPTION="My systemd presets: the services each of my machines enables, by role"
HOMEPAGE="https://www.freedesktop.org/software/systemd/man/latest/systemd.preset.html"
S="${WORKDIR}"

LICENSE="public-domain"
SLOT="0"
KEYWORDS="~amd64"
IUSE="desktop virt laptop framework"

src_install() {
	local role
	cat "${FILESDIR}"/base.preset > "${T}"/system.preset || die
	for role in desktop virt laptop framework; do
		if use ${role}; then
			cat "${FILESDIR}"/${role}.preset >> "${T}"/system.preset || die
		fi
	done

	# 80: read before Gentoo's 99-default.preset, which is "disable *".
	insinto /usr/lib/systemd/system-preset
	newins "${T}"/system.preset 80-environment.preset
}

pkg_postinst() {
	if [[ -z ${REPLACING_VERSIONS} ]]; then
		elog "Nothing was enabled or disabled. On a new machine, enable everything"
		elog "listed here and in systemd's own presets, and disable nothing:"
		elog "  systemctl preset-all --preset-mode=enable-only"
		elog "Later, for a unit added to the list: systemctl enable --now UNIT"
		if use desktop; then
			elog "Sound for user sessions is not a preset (Gentoo has no default"
			elog "\"disable *\" for user units, so preset-all would enable them all):"
			elog "  systemctl --global enable pipewire.socket pipewire-pulse.socket wireplumber.service"
		fi
	fi
}
