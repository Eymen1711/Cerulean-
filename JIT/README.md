# JIT

Small helper app that enables JIT for other apps on your own iPhone or iPad, with one tap.
It is made to work together with the **Cerulean** launcher: when you press Play in Cerulean,
Cerulean opens JIT through the `stikjit://` link, JIT attaches to the game and jumps back.

## This is a fork of StikDebug

JIT is based on [StikDebug](https://github.com/StikDebug/StikDebug) by the StikDebug authors and is
licensed under the **GNU Affero General Public License v3.0**, the same license as the original
(see `LICENSE`). Changes in this fork: new name, bundle id, app icon and a few wording changes.
The debugging engine, pairing and all JIT logic are the work of the StikDebug authors.
If you distribute this app, you must keep the license, keep these credits and make the source available.

## Build

The `Build JIT` workflow in `.github/workflows/build.yml` produces an unsigned `JIT.ipa`.
Sign it on your device with SideStore, AltStore or similar (it needs the `get-task-allow` entitlement
that a development signature gives, because JIT works by attaching a debugger).

## Use

1. Install JIT and open it once. Follow the pairing steps on the first screen (a pairing file is required).
2. Start the game from Cerulean. JIT opens, enables JIT and returns to the game.
3. Or open JIT yourself, choose the app in the list and tap it.
