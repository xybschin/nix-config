{ pkgs }:
with pkgs.dotnetCorePackages;
combinePackages [
  sdk_11_0
  sdk_10_0
]
