# Nix configuration

My system configuration using [Nix][nix] and [Home Manager][home-manager].

## macOS

Install Nix using the [Determinate Nix Installer][determinate-installer]:

```
$ curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
```

Install [nix-darwin][nix-darwin] and the configuration:

```
$ sudo nix run nix-darwin/nix-darwin-26.11#darwin-rebuild -- switch --flake .#macbook-pro-m4
```

Apply changes to the system:

```
$ sudo darwin-rebuild switch --flake .#macbook-pro-m4
```


## Linux

Install [NixOS][nixos-manual] and enable flakes in `configuration.nix`:

```
nix.settings.experimental-features = [ "nix-command" "flakes" ];
```

Apply the configuration to the system:

```
$ sudo nixos-rebuild --flake .#macbook-pro-intel switch
```


[nix]: https://nixos.org
[nixos-manual]: https://nixos.org/manual/nixos/stable
[determinate-installer]: https://github.com/DeterminateSystems/nix-installer
[nix-darwin]: https://github.com/LnL7/nix-darwin/blob/master/README.md
[home-manager]: https://github.com/nix-community/home-manager
