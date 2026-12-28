# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit meson

DESCRIPTION="Display key presses on screen in Wayland compositors supporting wlr-layer-shell (with config file and region support)"
HOMEPAGE="https://github.com/DreamMaoMao/wayshowkey"

MY_COMMIT="429b73e5b2d959e816301ecb33cb0e1a95e4bcd7"
SRC_URI="https://github.com/DreamMaoMao/wayshowkey/archive/${MY_COMMIT}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/wayshowkey-${MY_COMMIT}"

LICENSE="GPL-3+ MIT"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+config geometry"

RDEPEND="
	dev-libs/libinput:0=
	dev-libs/wayland
	virtual/libudev:=
	x11-libs/cairo
	x11-libs/libxkbcommon:0=
	x11-libs/pango
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-libs/wayland-protocols
	dev-util/wayland-scanner
	virtual/pkgconfig
"

src_prepare() {
	if use config; then
		eapply "${FILESDIR}/${PN}-config-file.patch"
		if use geometry; then
			eapply "${FILESDIR}/${PN}-region-geometry-config.patch"
		fi
	elif use geometry; then
		eapply "${FILESDIR}/${PN}-region-geometry.patch"
	fi
	default
}

src_install() {
	meson_src_install

	if use config; then
		insinto "/usr/share/doc/${PF}"
		newins "${FILESDIR}/${PN}.config.example" wayshowkey.config.example
	fi

	# Required at runtime to open evdev devices; privileges are dropped
	# after opening them.
	fperms 4755 /usr/bin/${PN}
}

pkg_postinst() {
	elog "wayshowkey is installed setuid root so it can open input devices."
	elog "It drops root privileges after opening them."
	elog "The setuid bit must be preserved by your filesystem (not mounted nosuid)."
	if use config; then
		elog "Configuration file support is enabled. A config file is loaded from"
		elog "  \${XDG_CONFIG_HOME:-\$HOME/.config}/wayshowkey.config"
		elog "or from the path given with -c FILE. Command-line options override it."
		elog "See /usr/share/doc/${PF}/wayshowkey.config.example for all options."
	fi
	elog "Example sway binding:"
	elog "  bindsym \$mod+Shift+k exec wayshowkey -a bottom -a right -F 'Sans Bold 30' -s '#B5B520ff' -t 500"
	if use geometry; then
		elog "Region geometry support (-g x,y WxH) enabled via USE=geometry."
	fi
}
