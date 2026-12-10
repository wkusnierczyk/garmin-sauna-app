# Development

macOS and Linux. The Connect IQ SDK comes from Garmin's SDK manager; the `Makefile` reads the one
selected there, or takes `SDK_BIN=/path/to/sdk/bin`. Clone with [Git LFS](https://git-lfs.com)
installed: the images and the typefaces are LFS objects.

```sh
make help                        # every target and variable
make build                       # SaunaAppDev.prg, the development build, for the epix Pro (Gen 2) 47 mm
make build EDITION=lite DEVICE=fenix7x
make run                         # build and load into the simulator
make test                        # the unit tests, in the simulator
make sideload                    # build for the watch connected by USB and copy it over
make export EDITION=lite         # the store bundle, export/SaunaApp-<version>.iq
make check                       # every consistency check that needs no SDK
make check-store                 # nothing of the development build is in a store build
```

Every build is signed. `DEV_KEY` defaults to `../garmin-keys/developer_key`, beside the checkout; the
SDK's documentation says how to make one. The key never enters the repository.

## Three builds

One source tree builds three apps, each with its own manifest, application id and name, so all
three can sit on one watch.

| | Development | Lite | Premium |
|:--|:--|:--|:--|
| Make | `EDITION=dev`, the default | `EDITION=lite` | `EDITION=premium` |
| Jungles | `monkey.jungle;dev.jungle` | `monkey.jungle;lite.jungle` | `monkey.jungle;premium.jungle` |
| Manifest | `manifest-dev.xml` | `manifest.xml` | `manifest-premium.xml` |
| Adds | `premium/`, `dev/` | | `premium/` |
| In the store | never | yes | yes |

What Premium adds is not decided yet, so today it differs from Lite in name and id alone. The
development build is the one to sideload. `make check-manifests` holds the manifests to their pinned
ids and to each other, and `make check-lite` proves that Lite's release build does not depend on any
Premium-only file.

## Layout

| Path | What it is |
|:--|:--|
| `design/` | the design, the earlier notes, and the two simulators |
| `source/` | the watch app; the rules that draw nothing in `source/utils/`, the tests in `source/tests/` |
| `premium/`, `dev/` | what only those builds have |
| `resources/`, `resources-round-*/` | strings, settings, colours, and the fonts for each screen |
| `resources-mip/` | the colours of the 64-colour screens |
| `resources-icon-*/` | the launcher icon at each size a device asks for (generated) |
| `docs/` | these pages |
| `tools/` | the checks and generators `make` runs |
