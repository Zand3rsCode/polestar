# Polestar Skin: Lozoria

Polestar in the Lozoria look: deep navy, rounded panels with hairline borders,
one blue accent, Fira Sans. It is built only through the Skin API
(`docs/SKINS-API.md`), loads on demand, and registers the skin and scheme
`lozchat`.

## Media

The rounded 9-slice textures in `Media/` (`round.tga`, `round_line.tga`,
`round_s.tga`, `round_s_line.tga`) come from LozChat, which is the skin
author's own addon. They are contributed here with the skin under
GPL-3.0-only.

## Not wired in yet

This branch adds only the addon folder. To ship it with the bundled skins, it
still needs:

- an entry in `SKIN_ADDONS` (`rust/crates/forge-release/src/addons.rs`), or the
  release leaves it out
- a row in `rust/crates/forge-addontest/tests/addontest/skins-bundled.rs`
- optionally: localized TOC titles and notes (`tools/lib/i18n/toc.js`,
  `rust/crates/forge-guide/src/toc.rs`), the studio and preview lists, and the
  skins table in `docs/SKINS-API.md`
