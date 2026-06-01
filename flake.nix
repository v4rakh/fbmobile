{
  description = "subsd Android build environment";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  inputs.flake-parts.url = "github:hercules-ci/flake-parts";

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      perSystem =
        { system, ... }:
        let
          pkgs = import inputs.nixpkgs {
            inherit system;
            config = {
              android_sdk.accept_license = true;
              allowUnfree = true;
            };
          };

          androidComposition = pkgs.androidenv.composeAndroidPackages {
            abiVersions = [
              "armeabi-v7a"
              "arm64-v8a"
              "x86_64"
            ];
            includeExtras = [ "extras;google;auto" ];
            systemImageTypes = [
              "android-36"
              "system-images"
              "google_apis_playstore"
              "x86"
              "x86_64"
            ];
            buildToolsVersions = [
              "36.0.0"
              "35.0.0"
            ];
            cmakeVersions = [ "3.22.1" ];
            includeNDK = true;
            ndkVersions = [ "27.0.12077973" ];
            platformVersions = [
              "36"
              "35"
              "34"
              "33"
              "32"
              "31"
            ];
          };

          androidSdk = androidComposition.androidsdk;

          # Android SDK tooling expects a standard FHS filesystem layout,
          # which NixOS does not provide by default.
          androidEnvVars = ''
            export ANDROID_SDK_ROOT="${androidSdk}/libexec/android-sdk"
            export ANDROID_HOME="${androidSdk}/libexec/android-sdk"
            export JAVA_HOME="${pkgs.jdk17}"
          '';
          fhs = pkgs.buildFHSEnv {
            name = "android-fhs";
            targetPkgs = _: [
              androidSdk
              pkgs.android-studio-full
              pkgs.androidenv.androidPkgs.androidsdk
              pkgs.fastlane
              pkgs.flutter335
              pkgs.git
              pkgs.glibc
              pkgs.jdk17
              pkgs.ruby
            ];
            profile = androidEnvVars;
          };

          # Stripped-down FHS environment without Android Studio, suitable for CI / fastlane builds.
          # buildFHSEnv provides a proper dynamic linker path so downloaded protoc/grpc plugin
          # binaries (generic Linux ELFs) work without requiring nix-ld on the host.
          # Usage:
          #   interactive : nix develop .#ci
          #   non-interactive: nix run .#ci-shell -- fastlane build
          androidCiEnvVars = ''
            export ANDROID_SDK_ROOT="${androidSdk}/libexec/android-sdk"
            export ANDROID_HOME="${androidSdk}/libexec/android-sdk"
            export JAVA_HOME="${pkgs.jdk17}"
            export CI="true"
            export TERM="dumb"
            export FASTLANE_SKIP_UPDATE_CHECK="true"
            export GRADLE_USER_HOME="$HOME/.gradle"
            export PUB_CACHE="$HOME/.pub-cache"
          '';
          ciFhs = pkgs.buildFHSEnv {
            name = "android-ci-fhs";
            targetPkgs = _: [
              androidSdk
              pkgs.fastlane
              pkgs.flutter335
              pkgs.git
              pkgs.jdk17
              pkgs.ruby
            ];
            profile = androidCiEnvVars;
            # Bind-mount $HOME into the FHS sandbox so Gradle and pub caches
            # written to $HOME/.gradle and $HOME/.pub-cache persist across runs.
            # $HOME is a shell variable expanded at runtime, not a Nix path.
            extraBwrapArgs = [
              "--bind"
              "$HOME"
              "$HOME"
            ];
            # Pass-through args so non-interactive invocations work:
            #   nix run .#ci-shell -- <cmd>  →  exec <cmd> inside FHS
            runScript = pkgs.writeShellScript "ci-entrypoint" ''
              if [ $# -gt 0 ]; then
                  exec "$@"
              else
                  exec bash --login
              fi
            '';
          };
        in
        {
          devShells.default = fhs.env;
          devShells.ci = ciFhs.env; # interactive: nix develop .#ci
          packages.ci-shell = ciFhs; # non-interactive: nix run .#ci-shell -- <cmd>
        };
    };
}
