{
  description = "Android FHS";
  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  inputs.systems.url = "github:nix-systems/default";
  inputs.flake-utils = {
    url = "github:numtide/flake-utils";
    inputs.systems.follows = "systems";
  };

  outputs =
    { nixpkgs, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs {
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
            "31"
          ];
        };
        androidSdk = androidComposition.androidsdk;
        fhs = pkgs.buildFHSEnv {
          name = "android-fhs";
          targetPkgs = pkgs: [
            androidSdk
            pkgs.android-studio-full
            pkgs.androidenv.androidPkgs.androidsdk
            pkgs.fastlane
            pkgs.flutter335
            pkgs.git-cliff
            pkgs.glibc
            pkgs.jdk17
          ];
          profile = ''
            export ANDROID_SDK_ROOT="${androidSdk}/libexec/android-sdk";
            export ANDROID_HOME="${androidSdk}/libexec/android-sdk";
            export ANDROID_NDK_ROOT="${androidSdk}/libexec/android-sdk/ndk";
          '';
        };
      in
      {
        devShells.default = fhs.env;
      }
    );
}
