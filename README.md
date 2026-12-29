# snappymail-theme-aether

Aether is a theme for [SnappyMail](https://github.com/the-djmaze/snappymail),
based on its Quokka theme: a steel-blue backdrop with translucent tiles, a solid
blue selection and orange accents. It follows the light or dark setting of the
system.

![light](docs/light.png)

![dark](docs/dark.png)

## Install

With [snappy-plugin-manager](https://github.com/non7top/snappy-plugin-manager):
add `https://github.com/non7top/snappymail-theme-aether` to its repositories,
press "Check for updates" and install.

The avatars, folder tints and date groups come from the
[themes-engine](https://github.com/non7top/snappymail-themes-engine) plugin. Add its
repository too and it is installed with the theme.

By hand: unpack `snappymail-theme-aether-X.Y.Z.tgz` from the
[latest release](https://github.com/non7top/snappymail-theme-aether/releases/latest)
into the `themes/` folder of SnappyMail, next to `index.php`.

Then pick it under Settings, Themes. To make it the default, choose it in the
admin panel or set `theme = "aether@custom"` in the `[webmail]` section of
`application.ini`.

## Verify a release

```
gh attestation verify snappymail-theme-aether-X.Y.Z.tgz --repo non7top/snappymail-theme-aether
```

```
cosign verify-blob --bundle snappymail-theme-aether-X.Y.Z.tgz.cosign.bundle \
  --certificate-identity-regexp '^https://github\.com/non7top/snappymail-theme-aether/\.github/workflows/release\.yml@.+$' \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com snappymail-theme-aether-X.Y.Z.tgz
```

## Development

```
make test
make lint
```

Both run in containers. The test loads the packaged theme into SnappyMail 3.3.3
and leaves screenshots in `/tmp/snappymail-theme-aether-test/shots`.

## License and credits

GNU AGPL version 3, as SnappyMail; see [LICENSE](LICENSE) and [NOTICE](NOTICE).
The layout and icons come from the Quokka theme by Filippo Giuliani. The Inter font is under the
[SIL Open Font License](aether/fonts/OFL.md).
