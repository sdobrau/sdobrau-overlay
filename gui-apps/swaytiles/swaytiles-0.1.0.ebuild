# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..15} )
inherit optfeature python-single-r1 systemd

DESCRIPTION="Per-workspace tiling layouts for sway"
HOMEPAGE="https://github.com/sertacartun/swaytiles"

if [[ ${PV} == 9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/sertacartun/swaytiles.git"
	EGIT_BRANCH="main"
else
	# pyproject.toml declares version 0.1.0; pin to the tested Git commit.
	MY_COMMIT="160c2aa436933301bead3089d469ba669391f4c5"
	SRC_URI="https://github.com/sertacartun/swaytiles/archive/${MY_COMMIT}.tar.gz -> ${P}.tar.gz"
	KEYWORDS="~amd64 ~arm64 ~x86"
	S="${WORKDIR}/swaytiles-${MY_COMMIT}"
fi

LICENSE="MIT"
SLOT="0"
RESTRICT="test"

REQUIRED_USE="${PYTHON_REQUIRED_USE}"

RDEPEND="
	${PYTHON_DEPS}
	gui-wm/sway
"
DEPEND="${PYTHON_DEPS}"
BDEPEND="${PYTHON_DEPS}"

src_install() {
	insinto /usr/lib/${PN}
	doins swaytiles.py
	python_optimize "${ED}/usr/lib/${PN}"

	python_newscript "${FILESDIR}/swaytiles" swaytiles

	systemd_douserunit "${FILESDIR}/swaytiles.service"

	dodoc README.md ARCHITECTURE.md docs/details.md docs/layouts.md
	newdoc contrib/sway.conf sway.conf.example
}

pkg_postinst() {
	optfeature "layout menu with rofi" x11-misc/rofi
	optfeature "layout menu with wofi" gui-apps/wofi
	optfeature "layout menu with wmenu" gui-apps/wmenu
	optfeature "layout menu with dmenu" x11-misc/dmenu
	optfeature "layout menu with bemenu" dev-libs/bemenu
	optfeature "desktop notifications (notify-send)" x11-libs/libnotify

	elog "Add bindings to your sway config, for example:"
	elog '  bindsym $mod+Shift+t exec swaytiles menu --launcher fuzzel'
	elog '  bindsym $mod+m exec swaytiles swap'
	elog "To start swaytiles as a systemd user service:"
	elog "  systemctl --user daemon-reload"
	elog "  systemctl --user enable --now swaytiles.service"
	elog "Without systemd, add 'exec swaytiles' to your sway config instead."
}

pkg_postrm() {
	if [[ -z ${REPLACED_BY_VERSION} ]]; then
		elog "If you enabled swaytiles.service, disable it with:"
		elog "  systemctl --user disable --now swaytiles.service"
		elog "User state and cache files remain in ~/.local/state/swaytiles.json and ~/.cache/swaytiles."
	fi
}
