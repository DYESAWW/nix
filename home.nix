{ config, pkgs, inputs, ... }:
let
	spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};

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
				source ${config.home.homeDirectory}/.zsh/catppuccin_mocha-zsh-syntax-highlighting.zsh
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