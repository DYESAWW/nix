{ config, pkgs, inputs, ... }:
let
	spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};

	spotifyNew = pkgs.spotify.overrideAttrs (old: rec {
		version = "1.3.12.2781.g1dd5c2566d12";
		rev = "104";
		src = pkgs.fetchurl {
			name = "spotify-${version}-${rev}.snap";
			url = "https://api.snapcraft.io/api/v1/snaps/download/pOBIoZ2LrCB3rDohMxoYGnbN14EHOgD7_${rev}.snap";
			hash = "sha512-THGAMWfDStuKJTNPWJv5Tum66BARFoQXDBXmPNY8qJZ1z98b/V3esWB4okgZOb50SuT2sMiWVq4hrifZg8aWsA==";
		};
	});

	ellenJoeCursor = pkgs.stdenvNoCC.mkDerivation {
		pname = "ellen-joe-cursor";
		version = "1.0";
		src = ./cursors/Ellen-Joe;
		dontBuild = true;
		installPhase = ''
			mkdir -p $out/share/icons/Ellen-Joe
			cp -r $src/* $out/share/icons/Ellen-Joe/
		'';
	};
	in
	{
	home.username = "DYESAW";
	home.homeDirectory = "/home/DYESAW";

	home.stateVersion = "26.05";

	home.packages = [
		pkgs.spicetify-cli
	];

	home.pointerCursor = {
		enable = true;
		name = "Ellen-Joe";
		package = ellenJoeCursor;
		size = 24;
		x11.enable = true;
		gtk.enable = true;
		hyprcursor.enable = true;
	};

	xdg = {
		desktopEntries = {
			codium = {
				name = "VSCodium";
				exec = "codium --disable-features=WaylandWpColorManagerV1 %F";
				icon = "vscodium";
				categories = [ "Development" "TextEditor" ];
			};
			spotify = {
				name = "Spotify";
				exec = "spotify --disable-features=WaylandWpColorManagerV1 %U";
				icon = "spotify-client";
				categories = [ "Audio" "Music" ];
			};
			vesktop = {
				name = "Vesktop";
				exec = "vesktop --disable-features=WaylandWpColorManagerV1 %U";
				icon = "vesktop";
				categories = [ "Network" "InstantMessaging" ];
			};
			helium = {
				name = "Helium";
				exec = "helium --disable-features=WaylandWpColorManagerV1 %U";
				icon = "helium";
				categories = [ "Network" "WebBrowser" ];
				mimeType = [ "text/html" "x-scheme-handler/http" "x-scheme-handler/https" ];
			};

			heroic = {
				name = "Heroic Games Launcher";
				exec = "heroic --disable-features=WaylandWpColorManagerV1 %U";
				icon = "heroic";
				categories = [ "Game" ];
				mimeType = [ "x-scheme-handler/heroic" ];
			};
		};

		portal = {
			enable = true;
			extraPortals = with pkgs; [
				kdePackages.xdg-desktop-portal-kde
				xdg-desktop-portal-hyprland  # keep for screenshare
			];
			config = {
				common.default = [ "hyprland" "kde" ];
				hyprland = {
					default = [ "hyprland" "kde" ];
					"org.freedesktop.impl.portal.FileChooser" = [ "kde" ];
				};
			};
		};
	};

	qt = {
		enable = true;
		platformTheme.name = "kvantum";
		style.name = "kvantum";
	};

	catppuccin = {
		enable = true;
		autoEnable = false; # opt in per port: the custom spicetify theme and Ellen-Joe cursor stay untouched
		flavor = "mocha";
		accent = "mauve";
		kitty.enable = true;
		zsh-syntax-highlighting.enable = true;
		atuin.enable = true;
	};

	programs = {
		zsh = {
			enable = true;

			autosuggestion = {
				enable = true;
				strategy = [ "history" ];
			};
			# enableCompletion = false;
			syntaxHighlighting.enable = true;

			shellAliases = {
				ls = "lsd -a";
				batt = "dualsensectl battery";
				hconf = "nano ~/.config/nixos/home.nix";
				sysconf = "nano ~/.config/nixos/configuration.nix";
				flake = "nano ~/.config/nixos/flake.nix";
				frebuild = "sudo nixos-rebuild switch --flake ~/.config/nixos#DYESAW-PC";
				commit = "cd ~/.config/nixos && git add -A && git commit -m 'generic commit' && git push";
				update = "sudo nix flake update --flake ~/.config/nixos && sudo nixos-rebuild switch --flake ~/.config/nixos#DYESAW-PC";
			};

			initContent = ''
				ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20
				try() {
					nix-shell -p "$1" --run "$*"
				}
			'';

			oh-my-zsh = {
				enable = true;
				plugins = [ "git" ];
			};

				#plugins = [
				#  {
				#    name = "zsh-autocomplete";
				#    src = pkgs.fetchFromGitHub {
				#    owner = "marlonrichert";
				#    repo = "zsh-autocomplete";
				#    rev = "23.07.13";
				#    sha256 = "sha256-/6V6IHwB5p0GT1u5SAiUa20LjFDSrMo731jFBq/bnpw=";
				#    };
				#  }
				#];
			};

		kitty = {
			enable = true;
			# colors come from catppuccin.kitty (Catppuccin-Mocha theme file), everything else is below
			shellIntegration.mode = "no-cursor"; # HM adds "no-rc" and sources the zsh integration itself

			settings = {
				# Fonts: InconsolataGo (Bold for every style)
				font_family = "family='InconsolataGo Nerd Font Mono' style=Bold";
				bold_font = "family='InconsolataGo Nerd Font Mono' style=Bold";
				italic_font = "family='InconsolataGo Nerd Font Mono' style=Bold";
				bold_italic_font = "family='InconsolataGo Nerd Font Mono' style=Bold";
				font_size = 12;
				# Nerd Font icons are rendered from the dedicated Symbols font so they get their own (larger) size
				symbol_map = "U+E000-U+E00A,U+ea60-U+ebeb,U+e0a0-U+e0c8,U+e0ca,U+e0cc-U+e0d7,U+e200-U+e2a9,U+e300-U+e3e3,U+e5fa-U+e6b1,U+e700-U+e7c5,U+ed00-U+efc1,U+f000-U+f2ff,U+f300-U+f372,U+f400-U+f533,U+f0001-U+f1af0 Symbols Nerd Font Mono";

				# Cursor
				cursor_shape = "block";
				cursor_shape_unfocused = "unchanged";
				cursor_trail = 1;
				cursor_trail_decay = "0.3 1";
				cursor_trail_start_threshold = 2;

				# Window
				remember_window_size = true;
				linux_display_server = "wayland";
				wayland_titlebar_color = "system";
				macos_titlebar_color = "system";
				background_opacity = "0.8";
				background_blur = 1;
				confirm_os_window_close = 0;

				# Tab bar
				tab_bar_min_tabs = 1;
				tab_bar_edge = "bottom";
				tab_bar_style = "powerline";
				tab_powerline_style = "slanted";
				tab_title_template = "{title}{' :{}:'.format(num_windows) if num_windows > 1 else ''}";

				# Behaviour
				copy_on_select = true;
			};
		};

		atuin = {
			enable = true;
			enableZshIntegration = true;
		};

		oh-my-posh = {
			enable = true;
			useTheme = "catppuccin_mocha";
		};

		git = {
			enable = true;
		};

		spicetify = {
			enable = true;
			spotifyPackage = spotifyNew;
			wayland = true;
			enabledExtensions = with spicePkgs.extensions; [
#         betterGenres
				spicyLyrics 
				playNext
				fullAlbumDate
				hidePodcasts
				shuffle
				beautifulLyrics
				copyToClipboard
				volumePercentage
			];

			theme = {
				name = "material-expressive";
				src = ./themes/material-expressive;
			};
		};
		opencode = {
			enable = true;
			settings = {
				"$schema" = "https://opencode.ai/config.json";
				provider.lmstudio = {
					npm = "@ai-sdk/openai-compatible";
					name = "LM Studio (local)";
					options.baseURL = "http://127.0.0.1:1234/v1";
					models."mistralai/devstral-small-2-2512" = {
						name = "devstral-small-2-2512";
						limit = { context = 32768; output = 8192; };
					};
				};
				model = "lmstudio/mistralai/devstral-small-2-2512";
			};
		};
	};

	home.file = {

	};

	home.sessionVariables = {

	};

	programs.home-manager.enable = true;
	}