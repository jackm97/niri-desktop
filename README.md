# niri-desktop

The [niri](https://github.com/niri-wm/niri) Wayland compositor and the Dux
Modular Shell (`dms`), both built from source with pixi, in one isolated
environment whose every library comes from conda-forge. Nothing is installed
into the host. It renders on the host's NVIDIA GPU through the host's driver.

Packages, under `packages/`:

- `niri` (v26.04), built with `pixi-build-rust`.
- `xwayland-satellite` (v0.8.3), built with `pixi-build-rust`.
- `dux-shell`, built with `pixi-build-rattler-build` from the Dux master commit
  pinned in `packages/dux-shell/recipe.yaml`. It installs `bin/dms` and
  `lib/dms/libdux-qt-base.so.0`.

The default environment also has `xwayland`, `nushell` and `coreutils`.

## Build

```sh
pixi install
```

This builds the three source packages. The first build takes a long time.

## Launch

From a text console (a TTY, not inside a graphical session):

```sh
pixi run desktop
```

It refuses to run when `WAYLAND_DISPLAY` or `DISPLAY` is set. Otherwise it
first runs `scripts/gbm-link.nu` and prints its result, then runs
`niri --session`.

The link step links the host's `libnvidia-allocator.so.1` into the environment
as `lib/gbm/nvidia-drm_gbm.so`. That is how the environment's libgbm finds the
NVIDIA backend. It does nothing on a host without the NVIDIA driver.

## niri config

niri does not start the shell by itself. Add this line to your niri config:

```kdl
spawn-at-startup "dms" "run"
```

## PAM and polkit

`dux-qt-base` is built with `-DSERVICE_PAM=OFF -DSERVICE_POLKIT=OFF`, because
neither library is on conda-forge. The shell has no lock-screen authentication
and no polkit agent.

## Git

```sh
pixi run -e git setup-git
```

sets `core.hooksPath` to `.project/hooks`.
