# 6. Making CraftApps Beautiful: egui Craftsmanship and Skinning

Default `egui` looks like a debug overlay. That is fine for a weekend prototype, not for a tool someone opens for six hours a day. Making an `egui` app genuinely pleasant to use comes down to typography, contrast discipline, visual hierarchy, and a consistent shell.

![DJCraft Star Trek LCARS Skin](screenshots/06_egui_skins_djcraft.png)

## The Universal Craft Shell

Every desktop CraftApp should feel immediately familiar on first launch:

- **8-Menu Top Bar**: `File`, `Edit`, `View`, `Insert`, `Modify`, `Commands`, `Window`, `Help` (adapt names only when the domain demands it, keep `File`, `View`, `Window`, `Help` predictable).
- **Mandatory 5-Item Help Suite**:
  1. `Command Palette...` (`Ctrl+K`) for keyboard-first navigation and cross-record search.
  2. `Keyboard Shortcuts...` (`F1`).
  3. `Project Files & Docs...` (renders embedded `HELP.md` and bundled `SKILL.md` guides in-app).
  4. `Licenses & Notices...`.
  5. `About <App>` (exact version, build date, crate credits).
- **Smooth Scaling**: `Ctrl + Mouse Wheel` zoom (`0.75x` to `2.0x`) and `Ctrl+0` reset in every window.

## Contrast Rules That Save Eyes

- **Light mode**: Never put light grey text on a white background. Body ink should be `#141A26` or darker (`>= 7:1` contrast). Secondary captions stay at `#4B5563` or darker.
- **Dark mode**: Never put red, dark orange, or mid-amber body text on a dark slate/black background. Use crisp white (`#FFFFFF`) or light slate (`#F1F5F9`) for prose, and reserve amber (`#F59E0B`) for thin 2-4 px accent rules and active highlights.
- **Live Badges**: Put real counts (`Overdue: 3`, `Low Stock: 2`, `Open Tickets: 5`) directly on sidebar items and top-bar pills so operators spot problems in one glance.

## The Multi-Skin Pattern (`DJCraft` & `SMBCraft`)

Once your widgets read colors from a single `ThemeTokens` struct instead of hardcoded `Color32::from_rgb(...)` calls, supporting multiple skins costs ~150 lines of palette data. `DJCraft` and `SMBCraft` ship 9-10 WCAG-checked skins (`Midnight`, `Daylight`, `Carbon Studio`, `Star Trek LCARS`, `Baroque Velvet & Gold`, `Synthwave Outrun`, `High Contrast`) with a 1-click Sun/Moon toggle (`Ctrl+Shift+T`) and subtle vector backdrops painted behind cards.
