{ stdenvNoCC }:

stdenvNoCC.mkDerivation {
	pname = "ellen-joe-cursor";
	version = "1.0";
	src = ./cursors/Ellen-Joe;
	dontBuild = true;
	installPhase = ''
		mkdir -p $out/share/icons/Ellen-Joe
		cp -r $src/* $out/share/icons/Ellen-Joe/
	'';
}