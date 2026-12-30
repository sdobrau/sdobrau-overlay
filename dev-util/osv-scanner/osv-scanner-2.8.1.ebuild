# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit go-module

DESCRIPTION="Vulnerability scanner for open source dependencies and SBOMs"
HOMEPAGE="https://google.github.io/osv-scanner/ https://github.com/google/osv-scanner"
SRC_URI="https://github.com/google/osv-scanner/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="Apache-2.0"
# Licenses of the statically linked Go module dependencies.
LICENSE+=" BSD BSD-2 ISC MIT MIT-0 MPL-2.0 Unlicense"
SLOT="0"
KEYWORDS="~amd64"
# Upstream tests query api.osv.dev and other network services.
RESTRICT="test"

BDEPEND=">=dev-lang/go-1.27.3 app-arch/unzip"

src_unpack() {
	default
	# Upstream does not ship a vendor tree; this archive was generated with
	# `go mod vendor` from the v${PV} source and is kept in FILESDIR.
	tar -xJf "${FILESDIR}/${P}-vendor.tar.xz" -C "${S}" || die
	go-env_set_compile_environment
}

src_compile() {
	# Match upstream release builds: static Go binary, no cgo.
	local -x CGO_ENABLED=0
	ego build -mod=vendor -trimpath -o osv-scanner ./cmd/osv-scanner
}

src_install() {
	dobin osv-scanner
	einstalldocs
}
