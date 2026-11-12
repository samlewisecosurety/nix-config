Commands to run this on Linux:

```bash
cd ~/nix-config
home-manager switch --flake ".#saml"
exec zsh
```

On Apple Silicon macOS, use `.#saml-aarch64-darwin`. On Intel macOS, use
`.#saml-x86_64-darwin`.
