# Rocket Launcher

Rocket is a Slingshot-style application launcher for KDE Plasma 6. It started from EliverLara's Andromeda Launcher, based on its `plasma6` branch, and was reworked with Codex through an extended round of tweaking and testing.

| Grid view | List view with categories |
| --- | --- |
| ![Rocket grid view](images/preview.png) | ![Rocket list view](images/preview2.png) |

## What Rocket does

- Grid view with pages, and list view with categories and app descriptions.
- Categories appear in list view only, keeping the grid clear.
- Live search narrows results and hides categories with no matches, inspired by elementary OS Slingshot.
- Theme-aware frosted blur for dark or light Plasma themes.
- Edge, center, and full-center placement options, including centered taskbars.
- Settings and power buttons at the top of the launcher.

## Attribution

- **Base:** [EliverLara's Andromeda Launcher](https://github.com/EliverLara/AndromedaLauncher), using its `plasma6` branch. Andromeda is itself based on [SnoutBug's mmcklauncher](https://github.com/SnoutBug/mmcklauncher). Original copyright and license notices are retained in the package.
- **Inspiration:** elementary OS Slingshot, especially its grid/list browsing and search behavior that narrows categories as you type.
- **Rocket's changes:** categories restricted to list view, edge and center placement options, theme-aware blur, app descriptions in list view, and the settings and power button layout.
- **Authors:** Checo and Codex. Checo directed and tested the work, including checking it against real desktop windows.

## Install

In Plasma, right-click the panel, choose **Add Widgets → Get New Widgets → Install Widget From Local File**, and select the Rocket package.

You can also install it from a terminal:

```sh
kpackagetool6 -t Plasma/Applet -i Rocket-Plasma-Widget.zip
```

To update an existing installation, replace `-i` with `-u`.

## Compatibility and license

Tested on CachyOS with KDE Plasma 6. Feedback is welcome, especially from users with centered taskbars.

Rocket remains under **GPL-2.0**, the same license as its upstream base. The original copyright and license notices remain in the package.
