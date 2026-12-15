# Copyright 2026 Jeff Marder
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Fast-starting Clojure interpreter for scripting (upstream static binary)"
HOMEPAGE="https://babashka.org https://github.com/babashka/babashka"
SRC_URI="https://github.com/babashka/babashka/releases/download/v${PV}/babashka-${PV}-linux-amd64-static.tar.gz"
S="${WORKDIR}"

LICENSE="EPL-1.0"
SLOT="0"
KEYWORDS="-* ~amd64"
RESTRICT="strip"
QA_PREBUILT="usr/bin/bb"

# bb is a statically linked GraalVM native image (musl): no runtime
# dependencies. The tarball holds nothing but the binary.

src_install() {
	dobin bb
}
