{ config, pkgs, lib, inputs, ... }:
{
	imports =
		[
			./hardware-configuration.nix
		];

	## THEMING ##
	catppuccin = {
		enable = true;
		autoEnable = false; # opt in per port, so custom spicetify theme / cursor are left alone
		flavor = "mocha";
		accent = "mauve";

		limine.enable = true;
		tty.enable = true;
	};

	## BOOTLOADER ##
	boot = {
		loader = {
			limine = {
				enable = true;
				secureBoot.enable = true;
				extraEntries = ''
					/Windows
						protocol: efi
						path: uuid(621d6c61-f1cf-44e0-976e-7b381422a2ab):/EFI/Microsoft/Boot/bootmgfw.efi
				'';
			};

			efi.canTouchEfiVariables = true;
		};
	};

	## DISPLAY MANAGER ##
	services.displayManager.dux-greeter = {
		enable = true;
		compositor = {
			name = "hyprland";
			customConfig = ''
				-- built-in defaults
				hl.env("DMS_RUN_GREETER", "1")
				hl.config({
					cursor = { no_hardware_cursors = 1},
					render = { cm_sdr_eotf = 1, cm_auto_hdr = 1 },
					misc = {
						disable_hyprland_logo = true,
					},
				})

				-- cursor
				hl.env("XCURSOR_SIZE", "24")
				hl.env("XCURSOR_THEME", "Ellen-Joe")

				-- monitors (assumes the Acer is on the right)
				hl.monitor({
					output = "DP-1",
					mode = "2560x1440@279.96Hz",
					position = "1920x0",
					scale = 1,
					bitdepth = 10,
					vrr = 2,
					cm = "srgb",
				})
			'';
		};
		configHome = "/home/DYESAW";
	};

	## DISK MOUNTS ##
	services.fstrim.enable = true;
	zramSwap.enable = true;
	# keeps the ntfs-3g userspace tools (ntfsfix etc.) around; the mounts below use the kernel ntfs3 driver
	boot.supportedFilesystems = [ "ntfs" "exfat" ];

	fileSystems."/" = {
		device = "/dev/disk/by-uuid/07c5bab4-e5e9-476d-bd8c-3955b1ba3a0b";
		fsType = "btrfs";
		options = [ "compress=zstd" "noatime" ];
	};

	fileSystems."/home" = {
		device = "/dev/disk/by-uuid/07c5bab4-e5e9-476d-bd8c-3955b1ba3a0b";
		fsType = "btrfs";
		options = [ "subvol=home" "compress=zstd" "noatime" ];
	};

	fileSystems."/nix" = {
		device = "/dev/disk/by-uuid/07c5bab4-e5e9-476d-bd8c-3955b1ba3a0b";
		fsType = "btrfs";
		options = [ "subvol=nix" "compress=zstd" "noatime" ];
	};

	fileSystems."/mnt/windows" = {
			device = "/dev/disk/by-uuid/A2B80559B8052D7B";
			fsType = "ntfs3";
			options = [
				"rw"
				"uid=1000"
				"gid=100"
				"windows_names"
				"nofail"
			];
		};

	fileSystems."/mnt/garbage" = {
		device = "/dev/disk/by-uuid/EB27-6C1C";
		fsType = "exfat";
		options = [
			"uid=1000"
			"gid=100"
			"umask=022"
			"nofail"
			"x-systemd.automount"
			"x-systemd.device-timeout=5s"
		];
	};

	fileSystems."/mnt/wdc-ssd" = {
		device = "/dev/disk/by-uuid/17d998e9-6b0a-46a2-aa18-080330e2d8f9";
		fsType = "btrfs";
		options = [
			"compress=zstd"
			"noatime"
			"nofail"
			"x-systemd.automount"
			"x-systemd.device-timeout=5s"
		];
	};

	## GRAPHICS ##

	hardware = {
		amdgpu = {
			overdrive.enable = true;
		};
		graphics = {
			enable = true;
			enable32Bit = true;
		};
	};

	environment.sessionVariables = {
		PROTON_FSR4_UPGRADE = "1";
		ENABLE_LAYER_MESA_ANTI_LAG = "1";
		HSA_OVERRIDE_GFX_VERSION = "12.0.0";
		ROCR_VISIBLE_DEVICES = "0";
	};

	boot.kernelParams = [ "usbcore.autosuspend=-1" ];

	systemd.tmpfiles.rules = let
		rocmEnv = pkgs.symlinkJoin {
			name = "rocm-combined";
			paths = with pkgs.rocmPackages; [ rocblas hipblas clr ];
		};
	in [
		"L+ /opt/rocm - - - - ${rocmEnv}"
	];

	hardware.amdgpu.opencl.enable = true;
	programs.gpu-screen-recorder.enable = true;

	## KERNEL ##
# boot.kernelPackages = pkgs.linuxPackages_latest;

	boot.kernelPackages = pkgs.linuxPackages_zen;

	boot.extraModprobeConfig = ''options v4l2loopback devices=1 video_nr=10 card_label="VirtualCam" exclusive_caps=1'';
	boot.kernelModules = [ "v4l2loopback" ];

## NETWORKING ##
	networking.networkmanager.enable = true;
	networking.networkmanager.dns = "systemd-resolved";
	networking.networkmanager.wifi.powersave = false;
	services.resolved.enable = true;
	hardware.bluetooth.enable = true;
	services.power-profiles-daemon.enable = true;
	services.upower.enable = true;
	# NOTE: with password login off, make sure ~/.ssh/authorized_keys (or
	# users.users.DYESAW.openssh.authorizedKeys.keys) is set before relying on SSH
	services.openssh = {
		enable = true;
		settings = {
			PasswordAuthentication = false;
			KbdInteractiveAuthentication = false;
		};
	};
	services.tailscale = {
		enable = true;
		openFirewall = true;
	};
	networking.firewall = {
		enable = true;
		trustedInterfaces = [ "tailscale0" ];
		# allowedTCPPorts = [ 25565 ]; # uncomment if a Minecraft server must be reachable outside Tailscale
	};

	networking.networkmanager.plugins = with pkgs; [
		networkmanager-openvpn
	];

	hardware.wirelessRegulatoryDatabase = true;

	## password encryption for wifi
	sops.defaultSopsFile = ./secrets/eduroam.yaml;
	sops.age.keyFile = "/var/lib/sops-nix/key.txt";
	sops.secrets.eduroam-password = {};
	sops.templates."eduroam.env".content = ''
		EDUROAM_PASSWORD=${config.sops.placeholder.eduroam-password}
	'';

	networking.networkmanager.ensureProfiles.environmentFiles =
		[ config.sops.templates."eduroam.env".path ];

	networking.networkmanager.ensureProfiles.profiles = {
		eduroam = {
			connection = {
				id = "eduroam";
				type = "wifi";
				autoconnect = true;
				autoconnect-retries = -1;
			};
			wifi = {
				ssid = "eduroam";
				mode = "infrastructure";
				powersave = 2;
				band = "a";
			};
			wifi-security = {
				key-mgmt = "wpa-eap";
			};
			"802-1x" = {
				eap = "peap";
				identity = "razdolski@ut.ee";
				phase2-auth = "mschapv2";
				ca-cert = "/etc/ssl/certs/ca-certificates.crt";
				domain-suffix-match = "ut.ee";
				auth-timeout = 60;
				password = "$EDUROAM_PASSWORD";
			};
			ipv4 = {
				method = "auto";
				dhcp-timeout = 60;
			};
			ipv6.method = "auto";
		};
	};

	## HOSTNAME ##
	networking.hostName = "DYESAW-PC";

	## LOCALES ##
	time.timeZone = "Europe/Tallinn";

	i18n.defaultLocale = "en_US.UTF-8";

	i18n.extraLocaleSettings = {
		LC_ADDRESS = "et_EE.UTF-8";
		LC_MEASUREMENT = "et_EE.UTF-8";
		LC_MONETARY = "et_EE.UTF-8";
		LC_NAME = "et_EE.UTF-8";
		LC_NUMERIC = "et_EE.UTF-8";
		LC_TELEPHONE = "et_EE.UTF-8";
		LC_TIME = "en_US.UTF-8";
	};

	services.xserver.xkb = {
		layout = "us";
		variant = "";
	};
	
	## FONTS ##
	fonts.packages = with pkgs; [
		noto-fonts
		noto-fonts-cjk-sans
		noto-fonts-cjk-serif
		noto-fonts-color-emoji
		nerd-fonts.fira-code
		nerd-fonts.inconsolata-go
		nerd-fonts.symbols-only
		rubik
		corefonts
		(pkgs.google-fonts.override { fonts = [ "HostGrotesk" ]; })
		inter
		roboto
		roboto-slab
		roboto-flex
		roboto-serif
	];

	## ZSH SETUP ##
	users.defaultUserShell = pkgs.zsh;
	programs.zsh.enable = true;
	

	## USER ##
	users.users."DYESAW" = {
		isNormalUser = true;
		description = "DYESAW";
		extraGroups = [ "networkmanager" "wheel" "video" "render" ];
		packages = with pkgs; [];
	};

	nix.settings.trusted-users = [ "root" "DYESAW"];  
	nix.settings.experimental-features = [ "nix-command" "flakes" ];
	# Allow unfree packages
	nixpkgs.config = {
		allowUnfree = true;
		rocmSupport = true;
		cudaSupport = false;
	};

	nix.optimise.automatic = true;

	programs.nh = {
		enable = true;
		flake = "/home/DYESAW/.config/nixos";
		clean = {
			enable = true;
			extraArgs = "--keep-since 7d --keep 5";
		};
	};

	environment.etc."xdg/menus/applications.menu".source = "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";
	environment.pathsToLink = [ "/share/xdg-desktop-portal" "/share/applications" ];
	documentation.doc.enable = false;
	home-manager.backupFileExtension = "bak";

	programs.nix-ld.enable = true;
	programs.nix-ld.libraries = with pkgs; [ zlib openssl libffi ];

	## PACKAGES ##
	environment.systemPackages = with pkgs; [
	(pkgs.callPackage ./ellen-joe-cursor.nix { })
	gcc
	file
	stow
	btop
	lsd
	wget
	fuse
	bluez-tools
	sbctl
	wine64
	yt-dlp
	pwvucontrol
	firefox
	eartag
	#audacity
	vlc
	_7zz-rar
	ffmpeg
	libreoffice-qt
	kdePackages.dolphin
	kdePackages.kfilemetadata
	kdePackages.baloo
	kdePackages.ark
	kdePackages.okular
	kdePackages.kio-admin
	kdePackages.kio
	kdePackages.kio-fuse
	kdePackages.kio-extras
	kdePackages.kservice
	kdePackages.gwenview
	kdePackages.qtsvg
	kdePackages.qtstyleplugin-kvantum
	libsForQt5.qtstyleplugin-kvantum
	libsForQt5.qt5ct
	kdePackages.qt6ct
	hyprland-qt-support
	hyprpolkitagent
	hyprpicker
	wayscriber
	hyprshutdown
	playerctl
	rocmPackages.rocminfo
	rocmPackages.rocm-smi
	adwsteamgtk
	steam-run
	osu-lazer-bin
	copyq
	ayugram-desktop
	vesktop
	discord
#	(discord.override {
#   withOpenASAR = true;
#		withVencord = true;
#	})
	libnotify
	prismlauncher
	fastfetch
	vscodium
	killall
	fetch
	qbittorrent-enhanced
	python3
	python312
	qdigidoc
	(pkgs.thonny.overridePythonAttrs (old: {
	postPatch = ''
		substituteInPlace pyproject.toml \
			--replace-fail '<0.12.0' '<0.14.0'
	'';
	}))
	obsidian
	dualsensectl
	proton-authenticator
	nodejs
	eduvpn-client
	mangohud
	grimblast
	amdgpu_top
	grim
	slurp
	wl-clipboard
# codex
	bubblewrap
	ccache
	openjdk
	inputs.helium.packages.${stdenv.hostPlatform.system}.default
	heroic
	easyeffects
	inputs.serein.packages.${pkgs.stdenv.hostPlatform.system}.default
	lmstudio
	godot
	spotifast
	inputs.PengVIn.packages.${pkgs.stdenv.hostPlatform.system}.default
	];

	## AUDIO ##
	security.rtkit.enable = true;
	services.pipewire = {
		enable = true;
		alsa.enable = true;
		alsa.support32Bit = true;
		pulse.enable = true;
	};

	## SECRETS / KEYRING ##
	services.gnome.gnome-keyring.enable = true; # also hooks the "login" PAM service
	security.pam.services.greetd.enableGnomeKeyring = true; # unlock the keyring at greeter login
	services.gnome.gcr-ssh-agent.enable = false;

	## PROGRAMS ##
	programs = {
		hyprland = {
			enable = true;
			withUWSM = true;
			xwayland.enable = true;
		};

		dux-shell = {
			enable = true;
			systemd = {
				enable = true;
				restartIfChanged = true;
			};
		};

		steam = {
			enable = true;
			extraCompatPackages = [
				pkgs.proton-ge-bin
				pkgs.proton-cachyos-bin
			];
			gamescopeSession.enable = true;
			protontricks.enable = true;
		};

		gamescope = {
			enable = true;
			capSysNice = true;
		};

		gamemode = {
			enable = true;
		};

		nano = {
			enable = true;
			nanorc = "set tabsize 2";
		};

		obs-studio = {
			enable = true;
			enableVirtualCamera = true;
			plugins = with pkgs.obs-studio-plugins; [
				droidcam-obs
			];
		};
		git = {
			enable = true;
			config = {
				init.defaultBranch = "main";
				user.email = "haridula@proton.me";
				user.name = "DYESAW";
			};
		};

		kdeconnect = {
			enable = true;
		};

		appimage = {
			enable = true;
			binfmt = true;
		};
		ssh.startAgent = true;
	};
  virtualisation.podman.enable = true;
	
	services.lact.enable = true;
	services.syncthing = {
		enable = true;
		systemService = true;
		user = "DYESAW";
		group = "users";
		dataDir = "/home/DYESAW/.local/share/syncthing";
		configDir = "/home/DYESAW/.config/syncthing";
	};

	services.ollama = {
		enable = true;
		package = pkgs.ollama-rocm;
		environmentVariables = {
			OLLAMA_CONTEXT_LENGTH = "16384";
			OLLAMA_FLASH_ATTENTION = "1";
			OLLAMA_KV_CACHE_TYPE = "q8_0";
		};
	};
	services.gvfs.enable = true;

	services.flatpak.enable = true;  
	security.polkit.enable = true;
	security.wrappers.pkexec.enable = pkgs.lib.mkForce true;
	services.udisks2.enable = true;
	services.logind.settings.Login = {
		HandlePowerKey = "ignore";
	};

	system.stateVersion = "26.05";
}
