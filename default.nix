{
  system ? builtins.currentSystem,
  ...
}@args:

let
  self = builtins.getFlake (toString ./.);
in
self.lib.mkPkgs (
  args
  // {
    inherit system;
  }
)
