# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=hatchling
PYPI_PN="remarkable_mouse"
PYTHON_COMPAT=( python3_{13..14} )

inherit distutils-r1 pypi

DESCRIPTION="Use a reMarkable tablet as a mouse or graphics tablet over SSH"
HOMEPAGE="
	https://github.com/evidlo/remarkable_mouse
	https://pypi.org/project/remarkable-mouse/
"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

# dev-python/pynput and dev-python/screeninfo come from ::guru
RDEPEND="
	dev-python/libevdev[${PYTHON_USEDEP}]
	dev-python/paramiko[${PYTHON_USEDEP}]
	dev-python/pynput[${PYTHON_USEDEP}]
	dev-python/screeninfo[${PYTHON_USEDEP}]
"

distutils_enable_tests pytest

src_prepare() {
	distutils-r1_src_prepare

	# remarkable.tablet is installed into libwacom's data dir below;
	# don't let "remouse --pressure" copy it into /etc/libwacom at runtime
	sed -i -e "s|or dest.exists()|or dest.exists() or pathlib.Path('${EPREFIX}/usr/share/libwacom/remarkable.tablet').exists()|" \
		remarkable_mouse/evdev.py || die
	grep -q "usr/share/libwacom/remarkable.tablet" remarkable_mouse/evdev.py \
		|| die "libwacom sed failed"
}

python_install_all() {
	distutils-r1_python_install_all

	insinto /usr/share/libwacom
	doins remarkable_mouse/remarkable.tablet
}

pkg_postinst() {
	elog "The default mode moves the X11 pointer through pynput."
	elog "For pressure/tilt support (Krita, GIMP, Xournal++), run"
	elog "  remouse --pressure"
	elog "which needs write access to /dev/uinput (root, or a udev rule"
	elog "granting your user access to the uinput device)."
	elog
	elog "GNOME lists the virtual pen under Settings > Wacom Tablet once"
	elog "dev-libs/libwacom is installed; log out and back in after the first run."
}
