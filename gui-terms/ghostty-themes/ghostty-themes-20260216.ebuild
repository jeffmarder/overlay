# Copyright 2026 Jeff Marder
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# The theme pack is cut from mbadolato/iTerm2-Color-Schemes and published by
# Ghostty under a dated name. PV is the date; the rest of the name is below.
# Each gui-terms/ghostty ebuild in ::gentoo names the pack it was built
# against in _iterm2_color_schemes_uri: take the new name from there.
MY_STAMP="151611-fc73ce3"

DESCRIPTION="Color themes for the Ghostty terminal (the pack upstream bundles)"
HOMEPAGE="https://ghostty.org/docs/features/theme https://github.com/mbadolato/iTerm2-Color-Schemes"
SRC_URI="https://deps.files.ghostty.org/ghostty-themes-release-${PV}-${MY_STAMP}.tgz -> ${P}.tar.gz"
S="${WORKDIR}/ghostty"

# MIT is the license of the collection. Some of the themes in it carry no
# license statement of their own, which is why ::gentoo builds Ghostty
# without them (-Demit-themes=false):
# https://github.com/mbadolato/iTerm2-Color-Schemes/issues/638
LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="mirror"

RDEPEND="gui-terms/ghostty"

src_install() {
	# One plain-text file per theme, named after the theme. Ghostty reads
	# them from the themes directory of its resources directory.
	insinto /usr/share/ghostty/themes
	doins *
}
