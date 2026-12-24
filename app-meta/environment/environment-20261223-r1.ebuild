# Everything I want installed. The world file holds only this package.
# Roles are USE flags, set per machine in /etc/portage/hosts/<hostname>/package.use.
# The version is the date of the last change. After editing the list, rename the
# file to today's date so every machine re-merges it on its next world update.
# The kernel is listed twice: the current one, and a 6.18 fallback. The first line's
# lower bound sits just above the fallback series, so one kernel can never satisfy both.

EAPI=8

DESCRIPTION="My environment: the programs each of my machines gets, by role"
HOMEPAGE="https://wiki.gentoo.org/wiki/Custom_repository"
S="${WORKDIR}"

LICENSE="metapackage"
SLOT="0"
KEYWORDS="~amd64"
IUSE="desktop productivity media dev virt laptop framework gaming"

RDEPEND="
	app-admin/chezmoi
	app-admin/eclean-kernel
	app-admin/needrestart
	app-admin/sudo
	app-backup/snapper
	app-editors/nano
	app-editors/neovim
	app-eselect/eselect-repository
	app-meta/presets
	app-misc/fastfetch
	app-misc/jq
	app-portage/cpuid2cpuflags
	app-portage/eix
	app-portage/gentoolkit
	app-portage/portage-utils
	app-portage/ufed
	app-shells/bash-completion
	app-shells/fish
	app-shells/fzf
	app-shells/zsh
	app-shells/zsh-autosuggestions
	app-shells/zsh-syntax-highlighting
	app-text/tree
	dev-vcs/git
	net-analyzer/fail2ban
	net-dns/avahi
	net-firewall/firewalld
	net-misc/networkmanager
	net-wireless/bluez
	net-wireless/iw
	net-wireless/wireless-regdb
	sys-apps/bat
	sys-apps/eza
	sys-apps/fd
	sys-apps/fwupd
	sys-apps/ripgrep
	sys-apps/zram-generator
	sys-auth/nss-mdns
	sys-auth/rtkit
	sys-fs/btrfs-autoscrub
	sys-fs/btrfs-progs
	sys-fs/cryptsetup
	sys-fs/dosfstools
	sys-fs/fuse:0
	>=sys-kernel/gentoo-kernel-bin-6.19
	=sys-kernel/gentoo-kernel-bin-6.18*
	sys-kernel/linux-firmware
	sys-kernel/scx
	sys-process/htop
	desktop? (
		app-admin/btrfs-assistant
		app-backup/rewind
		app-cdr/isoimagewriter
		gui-apps/grim
		gui-apps/sddm
		gui-apps/wl-clipboard
		gui-apps/wtype
		gui-terms/ghostty
		gui-terms/ghostty-themes
		kde-apps/ark
		kde-apps/dolphin
		kde-apps/filelight
		kde-apps/gwenview
		kde-apps/kate
		kde-apps/kcalc
		kde-apps/kcolorchooser
		kde-apps/konsole
		kde-apps/krdc
		kde-apps/okular
		kde-apps/yakuake
		kde-plasma/plasma-meta
		kde-plasma/spectacle
		media-fonts/jetbrains-mono
		media-fonts/noto
		media-fonts/noto-emoji
		media-gfx/dotwork
		media-video/ffmpeg
		media-video/libva-utils
		media-video/pipewire
		media-video/vlc
		media-video/wireplumber
		net-print/cups
		net-print/hplip
		net-vpn/mullvadvpn-app
		net-vpn/netbird-bin
		sys-apps/flatpak
		www-client/brave-browser
		www-client/firefox-bin
		www-client/google-chrome
		www-client/vivaldi
		x11-misc/ydotool
		x11-terms/kitty
	)
	productivity? (
		app-misc/libation-bin
		app-office/libreoffice-bin
		app-office/obsidian
		app-text/calibre
	)
	media? (
		media-gfx/gimp
		media-gfx/inkscape
		kde-apps/kdenlive
	)
	dev? (
		app-containers/distrobox
		app-containers/podman
		app-containers/podman-compose
		app-containers/skopeo
		app-editors/helix
		desktop? (
			app-editors/vscodium
			app-editors/zed
		)
		app-shells/direnv
		dev-build/just
		dev-lang/babashka-bin
		dev-lang/elixir
		dev-python/uv
		dev-util/clojure-tools
		dev-util/github-cli
		dev-util/opencode-bin
		dev-util/pkgcheck
		dev-util/pkgdev
		dev-util/nvchecker
		dev-vcs/lazygit
		net-libs/nodejs
	)
	virt? (
		app-emulation/libvirt
		desktop? (
			app-emulation/virt-manager
		)
		app-emulation/virtiofsd
	)
	laptop? (
		sys-auth/fprintd
		sys-firmware/sof-firmware
		sys-power/power-profiles-daemon
	)
	framework? (
		app-laptop/framework-charge-limit
		app-laptop/framework_tool
		app-laptop/fw-fanctrl
	)
	gaming? (
		games-util/game-device-udev-rules
	)
"
