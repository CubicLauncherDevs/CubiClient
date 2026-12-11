{
  description = "CubiClient: cliente de reemplazo para Minecraft 1.8.9";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forEachSystem = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      devShells = forEachSystem (pkgs:
        let
          # jdk8_headless no incluye libfontmanager; UiAssets rasteriza fuentes con AWT.
          jdk = pkgs.jdk8;
        in
        {
          default = pkgs.mkShell {
            # tools/build.py exige JDK 8 y java_tool() lo toma de JAVA_HOME.
            packages = [ jdk pkgs.python3 pkgs.zip ];
            JAVA_HOME = "${jdk.home}";
            buildInputs = pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [
              # Bibliotecas de runtime que pide LWJGL 2 al abrir la ventana del smoke.
              pkgs.libGL
              pkgs.libGLU
              pkgs.openal
              pkgs.libpulseaudio
              pkgs.libX11
              pkgs.libXcursor
              pkgs.libXrandr
              pkgs.libXi
              pkgs.libXxf86vm
            ];
          };
        });
    };
}
