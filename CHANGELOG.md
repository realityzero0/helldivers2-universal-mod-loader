# Changelog — Helldivers 2 Universal Mod Loader

## [2.0.8] - Chef 1.5.4 Crash Guards, Collapsible F9 Headings, Objective Tracker & Rat's Shared Loader 1.0.1 Interop

### New Features & Compatibility Fixes
1. **Stingray Engine Native Crash Guards & Chef Shared Loader 1.5.4 API (Blast & Trajectory Markers 1.5.1 — support implemented, not yet live-tested in-game)**
   * Implemented real Stingray native crash protection inside `chef.call` / `chef.call_kind`: refuses crash-prone `Unit.*` queries on runtime-built units (`46cab355bd8d4d37`), unsettled worlds (`< 3s` after world change/hellpod drop), stale units from previous worlds, and disallowed engine tables/calls (`Localizer`, `PluginManager`, `Http`, `WebSocket`, `AI.find_intersecting_units`, `GameSession` mutations).
   * Added persistent native crash-breadcrumb journaling (`uml_crash_trace.txt` / `uml_crash_state.txt`) that records each mod's first call to an engine function and automatically skips any call that caused a hard C++ crash on a subsequent launch.
   * Added Chef 1.5.4 methods: `chef.despawn`, `chef.budget`, `chef.particles`, `chef.stop_particles`, `chef.link`, `chef.unlink`, `chef.log_file`, and read-only `chef.capabilities` (`option_headings`, `option_folds`, `crash_guard`, `despawn`, `budget`, `particles`, etc.). *(Unit-tested; B&TM 1.5.1 not yet live-tested in-game — community feedback welcome.)*
2. **Collapsible F9 Category Headings for HUDdle & Chef Mods (Live-Tested)**
   * Added full support for Chef's `spec.heading` / `spec.sub` / `spec.fold` section headers (carrying active headings across subsequent options and honoring `fold = true` default collapse state) as well as folding fallback blank-choice divider rows (`choices = { " ", "  " }`) cleanly without empty placeholder rows.
   * Updated F9 menu navigation so pressing `Space` or `Enter` on a category header toggles collapse/expand directly.
3. **Native Objective Tracker (`Objective Tracker Loader`) Coexistence & Hosting (Live-Tested)**
   * Updated the archive boot scanner to recognize `Objective Tracker Loader` boot resources and host them in a clean non-top-level `setfenv` sandbox (or yield cleanly when Objective Tracker chains into UML), and to leave `OT_ADDON` / `OT_OPTION` resources to Objective Tracker Loader with zero load errors.
4. **Rat's Shared Loader 1.0.1 / `hd2rt` / Armor Transmog 1.1.4 & 1.1.5 Interop (support implemented, not yet live-tested in-game)**
   * Fixed UML clobbering `_G.HD2Runtime` and `package.loaded["hd2rt"]` when Rat's Shared Loader is active alongside UML.
   * Added `_G.SharedLoader` (`version = "1.0.1"`, `SharedLoader.mod()`) shim when UML is the outer boot host so `mods/hd2rt/core` initializes the full HD2 Lua Runtime cleanly, and added `-- @loader rat` coexistence + `-- @after` dependency ordering so `mods/hd2rt/core` always loads before `mods/hd2tm/transmog` and `mods/native_notification/core`. *(Unit-tested; Armor Transmog 1.1.4/1.1.5 not yet live-tested in-game — community feedback welcome.)*
5. **Helldivers 2 Steam Build `27243501` (`1.8.47662.0`) & Compatibility Registry**
   * Updated supported Steam build metadata to `27243501` (`1.8.47662.0`) and added user-confirmed working mods (**Treasure Radar**, **Super Laser Sights Plus**, **Immersive First Person / Helldiver POV**, **Clear Visibility**) to `docs/COMPATIBILITY.md`.

---

## [2.0.7] - Mod Manager Manifest V1 Fix & Steam Build 26926980 Compatibility

### Bug Fixes & Packaging
1. **Fixed `manifest.json` Schema Version for Mod Managers (Arsenal / HD2 Mod Manager)**
   * Changed `"Version"` in `manifest.json` from `2` to `1` to match the standard V1 manifest schema already used by UML and the HD2 mod ecosystem.
   * Resolves `v2 manifest deserialization failed: missing field 'Guid'` errors when installing the archive in strict V2 manifest parsers (Arsenal / HD2 Mod Manager).
   * Added automated `manifest.json` V1 schema validation (`Version == 1`, valid `Guid`, non-empty `Options` / `Include`) to `scripts/verify.py`.
2. **Helldivers 2 Steam Build `26926980` (`1.8.47447.0`) Compatibility**
   * Verified clean boot, archive patch discovery, F9 settings overlay rendering, and pure-Lua mod operation on the December 8, 2026 game update (`helldivers2.exe` `1.8.47447.0`).
   * Updated supported Steam build metadata in `UniversalModLoader-manifest.json` and `UniversalModLoader-README.txt`.

---

## [2.0.6] - Chef Render Hook Adoption (Helldiver POV Fix) & Watch Handle Cleanup

### Bug Fixes
1. **Chef Shared Loader `M.render` & `chef.on("render", ...)` Support (Fixes Helldiver POV - First Person Camera)**
   * Added circuit-breaker-protected `uml_internal.register_render_hook()` dispatched in engine `render()` before `prev_render(...)` (with automatic hot-reload cleanup in `unregister_mod_hooks`).
   * Updated `uml_internal.adopt_chef_hooks()` to adopt returned **`M.render`** hooks (wrapped in `H.run_hook` so Stingray temporary vectors/bytes are released cleanly) alongside `M.update` and `M.shutdown`.
   * Wired `chef.on("render", callback)` to `register_render_hook()` instead of falling through to the `hd2rt` event bus.
   * Resolves **Helldiver POV - First Person Camera** (`mods/helldiver_pov/first_person`) and any other Chef API 3 mod that relies on `M.render` / `chef.on("render")` to position the camera or draw during render.
2. **Chef `chef.watch()` Handle `.stop()` Method (Fixes Sentry Animation Probe Shutdown Error)**
   * Added `w.stop()` to watch handles returned by `chef.watch()`, cleanly stopping and removing the watch from `H.watches` on mod shutdown (`attempt to call field 'stop' (a nil value)` in `mods/reee/sentry_animation_probe`).

---

## [2.0.5] - Full Chef Shared Loader v1.5.3 Host, Helmet Headlamp 1.6.0 & Mod Compatibility Suite

### Mod Compatibility & Runtime Enhancements
1. **Complete Chef Shared Loader API v3 / v1.5.3 Host (`chef.*`)**
   * Implemented the full Chef Shared Loader v1.5.3 host surface (`time`, `call`, `call_kind`, `fn_of`, `world`, `world_id`, `in_mission`, `watch`, `units_near`, `camera`, `unit_alive`, `unit_kind`, `unit_node`, `unit_position`, `unit_rotation`, `setting`, `key_known`, `key_down`, `key_pressed`, `mouse_down`, `mouse_pressed`, `wheel`, `mouse_delta`, `hold_mouse`, `peer_id`, `menu_open`, `notify`, `mods`, `read_file`, `save_table`, `load_table`, `save`, `load`, `screen`, `color`, `rect`, `triangle`, `arc`, `ring`, `circle`, `bitmap`, `bitmap_uv`, `world_to_screen`, `line`, `ray_box`, `spawn`, `text`, `text_width`, `own_log`, `has`, `title`, `bind`, and `TOP = 2000`).
   * Automatically adopts returned `M.update` / `M.shutdown` module hooks, binds `chef` into each mod's chunk environment (`setfenv`), absorbs `-- HD2-Options: <mod>` mod-manager option patches into `chef.options`, and registers the `"chef-shared-loader"` prerequisite alias.
   * Verified in-game compatibility with **HUDdle 0.8.4 (no helper)** (`mods/rosensterner/minimal_hud`) alongside **Reticle Ammo HUD 2.1.6** (`mods/reticle_ammo/hud`), **First Person**, **Optic Preview**, **Sentry Animation Probe**, **Treasure Radar**, **Match Colors**, **Weapon Colors**, and **ZombiePack Headlamp**.
2. **Chef UI Rendering, 3D World Overlays & Performance Fixes**
   * **Per-Texture GUI Material Binding (`chef.bitmap_uv` / `chef.bitmap`):** Binds mod textures onto Chef's UI material (`e2d6ed90906c1e8b` / slot `3aa8b87e00000000`) via dedicated per-texture `ScreenGui` handles so icon atlases and stratagem sprites render cleanly instead of white squares.
   * **3D Lines, Decals & Projection:** Updated `fn_of` to accept callable Stingray tables (`__call`, e.g., `Vector3` / `Vector2`); fixed `chef.line` + `post_step` (`LineObject.reset` before `add_line`, dispatch after mod updates, auto-clear on idle frames); hardened `chef.spawn` with `Quaternion.identity` fallback and `World.time` reset cleanup; added behind-camera culling to `chef.world_to_screen`; and fixed `chef.camera()` basis/yaw/fov, `chef.unit_rotation()`, `chef.arc`, `chef.ray_box()`, and `chef.text` 5x7 scaling + missing `~` / punctuation glyphs.
   * **FPS & Stutter Elimination:** Added weak per-unit caches for `Unit.debug_name` / `unit_kind`, shared world scans across `chef.watch` handles, and deferred settings disk writes during active mod update hooks.
3. **Alt-Tab, Focus-Loss & Display Reset Recovery**
   * Automatically destroys and recreates `ScreenGui`s (`H.gui`, `H.tex_guis`, and `uml_world_guis`) on live worlds when window focus returns after Alt-Tabbing or leaving the game screen, when `Gui.resolution()` recovers from minimize (`0x0`) or changes, or if any `Gui` / `Material.set_texture` / `LineObject` call errors.
   * Added a `Window.has_focus(Window.get_main_window())` fallback and clamped out-of-range / `NaN` `dt` spikes (`> 0.5 s`) before invoking Chef `update(dt)` hooks.
4. **Helmet Headlamp 1.6.0 (`mods/patpatpatrick/helmet_headlamp`) Fixes**
   * Preserves `L` (`Toggle Headlamp`) and `N` (`Switch Headlamp Mode`) across game restarts and F9 live keybind updates without writing `mbm_imported=headlamp_toggle` or `=off` into `helmet_headlamp_debug_settings.txt` (and automatically heals existing config files on boot).
   * Enables Helmet Headlamp 1.6.0's pure-Lua wrist-animation chat guard (`__hh_chat_animation()`) when native memory reading is unavailable under post-7.2.0 EAC.
5. **CowboyBingus v19 & LuaJIT Forward-`goto` to Lua 5.1 Sanitizer**
   * Bumped `CowboyBingusModLoader.version = 19` and added `CowboyBingusModLoader.log_directory` (resolving initialization for **Warbond Desk 0.9.21**, **Vehicle Specified Seat Switch 0.4.5**, and **SEAF Artillery Loadout 2.0.0**).
   * Added a line-preserving `if <cond> then goto <label> end ... ::<label>::` sanitizer in `loadstring` so LuaJIT forward-`goto` scripts compile cleanly under Helldivers 2's vanilla Lua 5.1 VM.
   * Added a clear startup log diagnostic listing any pre-7.2.0 mods that rely on native process memory (`ffi` / `ReadProcessMemory`) blocked by Easy Anti-Cheat.

---

## [2.0.4] - 7 Foundational Domain APIs, Libra Menu & Keybind API & Standalone Thumbnail

### Highlights & Developer Platform Additions

1. **7 Foundational Domain APIs (`UML.*` & Scoped `mod.*`)**
   Refactored and expanded the UML v2 API into 7 clean domain namespaces available both globally on `UML` / `UniversalModLoader` and scoped to every `mod = UML.register(...)` handle, while retaining 100% backward compatibility with all top-level methods and legacy loaders:
   * **`UML.config`** — Structured options, clickable **Action Buttons** (`type = "button"` / `"action"` rendered as `[ EXECUTE ]` in F9/Compact), and recursive JSON object/array persistence (`save_data` / `load_data` with `hidden = true` / `type = "data"`).
   * **`UML.input`** — User-rebindable `F9` keybindings and raw keybind listeners, menu-allowed hotkeys (`allow_in_menu = true`), rising-edge latched polling (`is_down`, `is_pressed`, `consume_press`), and chat/focus/menu guards (`is_blocked`, `is_chat_open`, `is_window_focused`).
   * **`UML.ui`** *(aliases: `UML.menu`, `UML.hud`)* — Menu state & control (`is_open`, `is_fullscreen`, `is_compact`, `is_capturing`, `open`, `close`, `toggle`, `select_mod`, `set_external_open`, `on_change`, `off_change`), single-mod compact shortcuts (`register_compact_menu`), toast notifications (`notify`), and 2D Stingray HUD drawing helpers (`screen_size`, `scale`, `color`, `rect`, `text`).
   * **`UML.hooks`** — Lifecycle & throttled update loops (`on_init`, `on_update` with optional `interval_sec`, `on_shutdown`), non-blocking timers (`after`, `every`, `cancel_timer`), managed multi-mod function detour chains (`hook` / `unhook` with `pcall` fallback, 10-error circuit breaker, and `Ctrl+F5` hot-reload cleanup), and inter-mod event bus (`on`, `emit`).
   * **`UML.locales`** *(alias: `UML.i18n`)* — Preserves `#UML.locales == 14` array compatibility alongside `list`, `get`, `set`, `auto_detect`, `register`, `translate`, and `sanitize` / `transliterate`.
   * **`UML.audio`** *(+ `mod:play_sound`, `mod:stop_sound`)* — Crash-guarded Stingray `Wwise` / `WwiseWorld` playback (`world`, `play`, `stop`, `is_playing`, `set_parameter`).
   * **`UML.engine`** — Safe Stingray 3D queries & frame-safe math (`main_world`, `worlds`, `unit_alive`, `unit_position`, `world_to_screen`, `raycast`, `vec3`, `box_vec3`, `unbox_vec3`, `log`, `error`, `get_error_log`, `sort_dependencies`).

2. **Libra Collaboration: Menu State, Compact Mode & Uniformity 3.0 Interop**
   * Added `UML.menu` / `ModOptionsMenu.menu` public visibility and navigation controls (`open`, `close`, `toggle`, `select_mod`, `set_external_open`, `on_change`) plus single-mod **Compact Mini-Overlay** (`Right`/`Left`/`Center` layouts via `mod:register_compact_menu` or `spec.compact_menu`).
   * Added `allow_in_menu = true` and rising-edge latched `consume_press` / `is_pressed` polling so external menu toggles (such as Uniformity 3.0 `RShift`) coexist seamlessly with `F9` without key-repeat flicker or leaked keystrokes during key capture or multiplayer chat.
   * Restored and verified full backward compatibility with Uniformity `connect_native()` closure-upvalue detection.

3. **Standalone Optimized `thumbnail.png`**
   * Added a clean, custom `512x512` optimized `Universal Mod Loader` tile (`~48 KB`), keeping the full release archive compact (`~119 KB`).

---

## [2.0.3] - Universal Archive Lua Resource Enumeration & Community Suite Release
### Community Feedback & Direct Issue Resolutions

#### 1. Universal Archive Lua Resource Auto-Discovery & Full Community Suite Support
> **Quote from @Panther117:**  
> *"Just tried this universal version of yours, and it only apparently detected DriverHud, it didn't recognize Scope Zoom, Night Vision-Flashlight, Treare Radar, NarrowHud and Armor Transmog. Looking at log in Appdata it didn't give any errors booting them, it just seems like simply didn't notice them. Any suggestions?"*
>
> **Quote from @EndoKrine007:**  
> *"Does this actually work?"*
>
> **Quote from @PacketInc:**  
> *"When only using this not a single one of my lua mods work, Transmog doesn't load, mod loadout regulations, night vision etc"*
>
> * **Why it occurred:**  
>   1. **Comment-Header Gated Patch Scanning:** In prior versions, archive patch scanning strictly relied on explicit regex matching for `-- HD2-Addon:` or `-- HD2-Mod:` header comments. DriverHud succeeded because its archive had `-- HD2-Addon: mods/driverhud/driver_hud`. However, community mods like Scope Zoom (justVinargg), Treasure Radar (Chef), NarrowHud (luka189), Night Vision - Flashlight (azpider18), and Armor Transmog (RatInPlat) often ship without comment headers, or use namespaced subdirectories (`mods/chef/...`, `mods/luka189/...`, `mods/azpider18/...`) that weren't in the bootloader's initial candidate list.  
>   2. **Preload Shadowing on Transmog:** In `boot_loader.lua`, `rat_aliases` previously mapped `"mods/transmog"` and `"mods/transmog/transmog"` to the loader's own internal shim object. When the real Transmog mod loaded, `package.loaded["mods/transmog"]` already existed as a loader table, preventing the mod chunk from executing.  
>   3. **Missing Chef Interop Callbacks:** Several Chef mods expected helper methods (`register_option`, `register`, `listen`, `hook`, `add_hook`, `after_startup`, `warn`, `error`, `info`, `shared`) directly on the injected `chef` context.  
>
> * **What was done to fix it in v2.0.3:**  
>   1. **Universal Archive Lua Resource Enumeration:** The patch scanner now iterates through all mounted patches (`patch_0` through `patch_512`) and dynamically discovers **ANY** Lua script resource (`0xA14E8DFA2CD117E2`), whether header-commented, anonymous, or namespaced. It computes the 64-bit MurmurHash64 key, registers package preloads, and boots the mod chunk safely.  
>   2. **Comprehensive Community Preimage & Alias Catalog:** Added MurmurHash64 preimages and canonical aliases for the entire community suite:  
>      - **Treasure Radar:** `mods/chef/treasure_radar`, `mods/treasure_radar`, `mods/treasure_radar/main`, `treasure_radar`  
>      - **NarrowHud:** `mods/luka189/narrowhud`, `mods/narrow_hud`, `mods/narrowhud`, `mods/NarrowHUD`, `narrowhud`  
>      - **Night Vision - Flashlight:** `mods/azpider18/night_vision`, `mods/azpider18/night_vision_flashlight`, `mods/night_vision/night_vision`, `mods/night_vision`, `night_vision`  
>      - **Scope Zoom:** `mods/justvinargg/scope_zoom`, `mods/scope_zoom`, `mods/ScopeZoom`, `ScopeZoom`  
>      - **Armor Transmog:** `mods/rat/transmog`, `mods/armor_transmog`, `mods/transmog/main`, `transmog`, `armor_transmog`  
>      - **Loadout Regulations:** `mods/mod_loadout_regulations`, `mods/loadout_regulations`, `mod_loadout_regulations`  
>      - **Projectile Path Preview:** `mods/projectile_path_preview`, `projectile_path_preview`  
>      - **Uniformity:** `mods/uniformity`, `uniformity`  
>   3. **Preload Shadowing Elimination:** Removed `"mods/transmog"` from `rat_aliases` so it can never shadow the actual Armor Transmog module in `package.loaded`. Added `is_loader_obj` guard ensuring loader shims are never mistaken for loaded mods.  
>   4. **Full Chef Context Interop:** Expanded `create_chef_mod_context` with `register_option`, `register`, `listen`, `hook`, `add_hook`, `after_startup`, `warn`, `error`, `info`, and `shared`.  
>   5. **Dedicated In-Game F9 Sidebar Menus:** Every detected mod automatically gets its own titled sidebar item (e.g. `TREASURE RADAR`, `NARROW HUD`, `NIGHT VISION - FLASHLIGHT`, `SCOPE ZOOM`, `ARMOR TRANSMOG`, `LOADOUT REGULATIONS`) with multi-category fold support and zero options dumped into "GENERAL MODS".  

#### 2. Engine Hardening, Fuzzing & Resilience
* **Archive Scanner Bounds & DoS Prevention:** Header parser now bounds `count` based on actual file size (`math.min(count, math.floor((file_size - table_start) / 80), 8192)`), preventing unbounded loops on corrupted headers. Added bounds checks on envelope offsets and lengths (`body_len <= 32MB`), and strictly rejects precompiled bytecode (`\027Lua`).
* **Resilient JSON Tokenizer:** Replaced regex-based JSON parser with a quoted-string aware tokenizer supporting embedded commas, braces, and escape sequences (`\"`, `\\`, `\n`). Automatically writes `.bak` fallback if a settings file is corrupted.
* **Non-Finite Float Sanitization:** Stripped `NaN` (`v ~= v`) and Infinity (`math.huge`) from settings serialization, preventing non-compliant JSON.
* **Polymorphic RSL Dot & Colon Syntax:** Fixed `rat.register` and `rat.on` when invoked via dot notation by properly rebinding `self` to `rat_api`.
* **Nil Option ID Protection:** Guarded `get` / `set` across UML, Chef, and MOM stubs against nil or empty IDs.
* **Choice Option UI Fallback:** Guarded `spec.choices` in both F9 render and navigation, defaulting safely to `{"OFF", "ON"}` if choices are omitted.
* **Hot-Reload Hook Purging:** Implemented `unregister_mod_hooks` in Ctrl+F5 hot-reload to purge prior event and update hooks, preventing duplicate execution.

---

## [2.0.2] - Community UX & Hierarchical Menu Release
### Community Feedback & Direct Issue Resolutions

#### 1. Per-Mod Context Isolation & Hierarchical Category Folds
> **Quote from @Luvr117:**  
> *"I love this mod in theory but it seems like it just adds every mod configuration option under one big "general mod" list and seems to lose all the nesting that makes the options menu navigable in Chef Loader.*  
> *Installed mods were H2UML, Projectile Path Preview, Scope Zoom, Loadout Regulations, and Uniformity. All installed via Arsenal, UML at highest priority."*
>
> * **Why it occurred:**  
>   1. **Static Singleton Global Options Context:** In v2.0.1, `ChefSharedLoader` was exposed as a static global singleton table. When mods like Projectile Path Preview, Scope Zoom, Loadout Regulations, and Uniformity registered options without explicitly passing `spec.mod`, the loader could not attribute the options to the calling mod and dumped all options across all installed mods into a flattened `"GENERAL MODS"` submenu.  
>   2. **Missing Hierarchical Category Folds:** In the F9 menu, all options within a submenu were rendered flat with no category fold structure. Pressing the Right Arrow key on the first item immediately changed the option's value rather than expanding category sections.  
> * **What was done to fix it in v2.0.2:**  
>   1. **Per-Mod Chef Context Instance (`create_chef_mod_context`):** Implemented contextual proxy instances of `chef_api` automatically created for each mod during boot and preloading. Injects `spec.mod` automatically onto every option registered via `chef.option(...)`, `chef.options.register(...)`, `chef.group(...)`, and `chef.category(...)`.  
>   2. **Smart Calling Stack Resolution (`infer_caller_mod_name`):** Added a call-stack inspector using `debug.getinfo` (levels 2–8) that automatically extracts the calling mod's basename and attributes options even if registered outside standard boot loops.  
>   3. **Hierarchical Category Fold Navigation:** Implemented dynamic category parsing (`spec.category`, `spec.group`, `spec.folder`, `spec.section`, or slash/colon delimiters like `Category/Option`). Submenus with multiple categories render distinct Category Fold Headers with `[+]` / `[-]` indicators, item counts, and indented option rows.  
>   4. **Accident-Proof Input Handling:** Left/Right arrow keys on Category Fold Headers strictly expand and collapse folds without altering any underlying mod option values. Left/Right on option rows smoothly toggles or steps settings.  
>   5. **Single-Category Graceful Flat Render:** Mods with a single category (like UML Core, Eagle HUD, Sentry HUD) render options directly without extra fold headers, preserving fast single-click responsiveness.

#### 2. Robust Loose Script Path Resolution & CWD Hardening
* **Working Directory CWD Hardening:** Added `../mods/` and `../data/` support to `package.path` and `find_loose_file` candidates, ensuring mods in `<GameRoot>/mods/` are instantly resolved even when `helldivers2.exe` executes with working directory set to `<GameRoot>/bin/`.
* **Clean Path Normalization:** Fixed loose path candidate generator to strip `mods/` prefixes prior to candidate concatenation, preventing malformed paths like `mods/mods/...`.
* **Extended Archive Header Scanner:** Expanded patch scanner header matching to recognize `-- HD2-Mod:`, `-- @addon`, `-- Addon:`, and `-- Mod:` with full inline comment, quote, and `.lua` extension stripping.
* **Expanded Rat's Shared Loader Compatibility:** Hardened `RatsSharedLoader` to polymorphically support dot-notation (`rat.on(...)`), colon-notation (`rat:on(...)`), `hook`, `add_hook`, `listen`, `register`, `register_mod`, and registered all Transmog/Rat module aliases.

---

## [2.0.1] - Maintenance & Ecosystem Compatibility Release
### Community Feedback & Direct Issue Resolutions

#### 1. Loose Script Discovery & Community Addons (Transmog, Loadout Regulations, Night Vision)
> **Quote from @PacketInc:**  
> *"When only using this not a single one of my lua mods work, Transmog doesn't load, mod loadout regulations, night vision etc"*
>
> * **Why it occurred:**  
>   1. **Loose Script Resolution Failure:** In the game engine, `Application.can_get("lua", mod_name)` strictly checks compiled Stingray `.patch_X` archive bundles. If a user installed community mods as loose scripts in `<GameDir>/mods/*.lua` (the standard deployment for Armor Transmog, MoD Loadout Regulations, and Night Vision), `Application.can_get` returned `false`. UML marked them as "not installed" and skipped them.  
>   2. **Header Declaration Discarding:** Legacy mods compiled with `-- HD2-Boot:` or having `"boot"` in their path were omitted during dynamic archive parsing.  
>   3. **Rat's Shared Loader Event Dispatch:** `RatsSharedLoader:on("update", cb)` and `RatsSharedLoader:on("init", cb)` were not directly wired to the master update loop and `after_startup` callback queues.  
> * **What was done to fix it in v2.0.1:**  
>   1. **Active Filesystem Script Discovery:** Implemented multi-tier loose file discovery probing `mods/<name>.lua`, `<name>.lua`, and package search paths. Discovered loose scripts are compiled with UTF-8 BOM sanitization and executed with watchdog protection and vararg injection.  
>   2. **Live Hot-Reloading Registration:** Discovered loose mods are automatically tracked in `loose_mod_names`, enabling live in-game script reloading via **Ctrl+F5**.  
>   3. **Ecosystem Mod Coverage:** Added explicit candidate module definitions for Armor Transmog, MoD Loadout Regulations, and Night Vision, and enabled optional user-defined mod lists via `mods/mods.txt`.  
>   4. **RatsSharedLoader & HD2Runtime Interop:** Added full event bridging for `update`, `on_update`, and `init` events, plus `_G.HD2Runtime` package preloads.

---

#### 2. Complete Standalone Namespace Decoupling
* **Universal Logging & Settings:** Fully decoupled default diagnostic logging and settings persistence to `UniversalModLoader.log`, `uml_mod_settings.json`, and `uml_active_sentinel.txt` across `%APPDATA%/Arrowhead/Helldivers2/` and `%LOCALAPPDATA%/UniversalModLoader/`.
* **Zero Residual Defaults:** Purged legacy BingusSharedLoader path defaults from engine logging, F9 descriptions, and sentinel paths. Legacy identifiers are strictly retained solely as in-memory compatibility shims for third-party mods expecting them.
* **Dynamic Guest Boot Shield:** Hardened the secondary boot resource shield to inspect resource headers dynamically for `"Universal Mod Loader"` rather than relying on hardcoded patch index checks (`patch_0` / `patch_111`).
* **Resource Safety:** Hardened archive scanner file handle cleanup with wrapped `pcall` protections guaranteeing `f:close()` on malformed headers.

---

## [2.0.0] - Generational Update: The Indestructible Universal Runtime
### Community Feedback & Direct Issue Resolutions

Universal Mod Loader v2.0.0 addresses every community question, inquiry, and defect report directly. Below are the actual quotes from community members on Nexus Mods, along with the technical root cause analysis and the permanent fixes implemented in this release:

#### 1. Chef Shared Loader Hooking & Deactivation Defect
> **Quote from @Vindsv3ll3:**  
> *"You're not alone; I've been unable to make this function anywhere in my load order, and with or without Chefs Shared Loader. With it, CSL simply deactivates Universal Mod Loader; without CSL, none of the mods are hooked, and the CSL F9 menu is absent."*
>
> **Quote from @XCABAL:**  
> *"So I'm not sure what I did wrong. I load into the game fine, but nothing seems to be working. All of my CSL mods don't turn on except maybe one or two. Just to be clear. Where do I place it in a bottom priority load order? Cause I tried switching it around and nothing seems to work."*
>
> * **Why it didn't work in v1.0.1:**  
>   1. **Cooperative Handoff Surrender:** In v1.0.1, line 15 checked `Application.can_get('lua', 'mods/chef_shared_loader/core_1')` and deliberately exited via `return` if Chef Shared Loader was installed in any patch layer. This surrendered control completely to CSL, deactivating Universal Mod Loader by design.  
>   2. **Vararg Calling Parameter Mismatch:** In Lua 5.1, standard `require("mod_name")` passes the *name of the module* as `...`. All CSL mods start with `local chef = ...` expecting the `chef_api` table. Under v1.0.1, `chef` was assigned the string name of the mod instead of the table, causing `chef.on(...)` to fail with `attempt to index local 'chef' (a string value)`. Although our circuit breaker caught the error to prevent the game from crashing, the mod could not hook.
> * **What was done to fix it in v2.0.0:**  
>   1. **Permanent Deactivation Removal:** Removed the CSL cooperative handoff surrender entirely. Universal Mod Loader is now the sole engine authority and never deactivates itself.  
>   2. **True Vararg Chunk Injection:** Implemented direct bytecode chunk loading via `chunk(chef_api, mod_name)`. Now when any CSL mod runs `local chef = ...`, it receives the fully functional, live `chef_api` table. All CSL mods now hook seamlessly and execute without needing Chef Shared Loader installed at all!

---

#### 2. Settings Menu & In-Game Options (F9 Key)
> **Quote from @homehome:**  
> *"How do I change mod's settings ? F9 not working anymore."*
>
> **Quote from @Katzenwerfer99:**  
> *"Does this include a settings menu like Chef's?"*
>
> * **Why it didn't work in v1.0.1:**  
>   v1.0.1 was released headless to guarantee total crash immunity under Easy Anti-Cheat. In legacy loaders, F9 overlays frequently caused hard C++ desktop crashes during drop pod sequences or loading screens due to unmanaged font memory references.
> * **What was done to fix it in v2.0.0:**  
>   Introduced a native, **100% crash-proof 2-Pane Per-Mod Submenu Settings UI** accessed via **F9** (or **F2**).  
>   - **Left Sidebar (`MODS`) & Right Submenu (`MOD OPTIONS`):** Automatically groups every mod's options and keybindings into its own dedicated submenu so options are never jumbled together.  
>   - **Multi-Modal Navigation:** Use `Up`/`Down` or **Mouse Wheel** to browse, `Right Arrow`/`Space`/`Tab` to enter a mod's submenu, `Left`/`Right` to toggle/adjust values or rebind keys, `Backspace`/`Tab` to return to the mod list, `1`–`9` to quick-jump directly to a mod submenu, `[`/`]` to cycle mods, and `Delete` to reset an option to default.  
>   - **Engine-Independent 5x7 Pixel Font Renderer:** Drawn entirely via pure `Gui.rect` primitives inside a `pcall` shield—immune to missing C++ font resource or Unicode glyph crashes.  
>   - **Persistent Settings:** Automatically imports existing `ModOptionsMenu.values` profiles and saves all changes to `%LOCALAPPDATA%/CowboyBingus/Helldivers2/Logs/uml_mod_settings.json`.

---

#### 3. Rat's Shared Loader & Armor Transmog 1.1.2 Compatibility
> **Quote from @Pyrodyne:**  
> *"How does this play with Rat's Shared Loader for the Transmog mod?"*
>
> **Quote from @TeXchNo:**  
> *"It works with version 1.1.2 of the Armor Transmog mod; I mean, if I install this, do I no longer need to install Rat's Shared Loader?"*
>
> * **Why it didn't work in v1.0.1:**  
>   v1.0.1 unified CowboyBingus, Chef Shared Loader, Boot Mod Loader, and hd2rt, but had not yet emulated the proprietary `_G.RatsSharedLoader` table and manifest spec structure used by Armor Transmog 1.1.2.
> * **What was done to fix it in v2.0.0:**  
>   Integrated native support for **Rat's Shared Loader 1.1.2 ABI**. Universal Mod Loader now natively exposes `_G.RatsSharedLoader`, registers Transmog specs, and provides all necessary inventory and loadout sync hooks. Players no longer need Rat's Shared Loader installed separately.

---

#### 4. Hellforge Version of Bingus
> **Quote from @TerribleVennyBun:**  
> *"Does this provide support for hellforge version of bingus? (I believe it's an updated version.)"*
>
> * **Technical Clarification & Compatibility:**  
>   Hellforge was an external memory-injection tool built before Arrowhead enforced Easy Anti-Cheat (EAC). Under EAC, all external memory injectors and DLL loaders are actively terminated by the anti-cheat driver.  
>   However, Universal Mod Loader is a **100% pure-Lua archive patch (`patch_0`)** that runs entirely within the game's official Stingray engine sandbox without any external binaries or DLLs. Any Lua script mods created for Bingus or Hellforge will load and run natively inside Universal Mod Loader!

---

#### 5. Overdive Mod Compatibility
> **Quote from @MihaGun123:**  
> *"Maybe it is stupid question but is Overdive working correctly with this?"*
>
> * **Technical Clarification:**  
>   Overdive is an external C++ binary injector that hooked into the game executable before EAC was enabled. Because Easy Anti-Cheat terminates third-party native code injection, pure-Lua mod loaders cannot bypass EAC to run Overdive. Only the original author of Overdive can update their injector for compatibility with EAC. All pure-Lua mods, however, run flawlessly in Universal Mod Loader.

---

#### 6. MDL3 (Mod Dynamic Loader 3) Inquiries & Architectural Boundaries
> **Community Inquiry:**  
> *"Can Universal Mod Loader replace or bundle MDL3 (Mod Dynamic Loader 3)?"*
>
> * **Technical Clarification & Architectural Boundary:**  
>   Universal Mod Loader is deliberately built as an **EAC-safe, 100% pure Lua 5.1 Stingray archive patch (`patch_0`)**. It executes entirely within the game engine's sanctioned Lua VM and performs zero external process creation, zero Windows DLL hijacking (`version.dll`), and zero memory byte-patching.  
>   MDL3, conversely, is a native C++ proxy DLL that hooks into Windows process memory directly to enable low-level FFI memory scraping. Because UML adheres strictly to a pure-Lua design, it will never inject external DLLs into your game.  
>   However, **UML v2.0.0 is engineered to cleanly coexist alongside MDL3**: because UML operates at the Stingray patch level (`data/`) and provides non-crashing FFI mock interfaces and synthetic PE headers, players can run both frameworks concurrently without collisions!

---

### New Architecture & Engine Subsystems in v2.0.0
- **Clean-Install Directory Fallback & Settings Persistence:** Implements a 4-tier candidate path cascade across `open_log()`, `save_settings_to_disk()`, and crash sentinels targeting `%APPDATA%/Arrowhead/Helldivers2/` and `%LOCALAPPDATA%/`. Guarantees 100% reliable logging and persistent settings even on clean PCs where CowboyBingus was never installed.
- **2-Pane Per-Mod Submenu Settings Overlay (`F9`):** Groups mod options and keybindings by mod with `1`–`9` quick-jump shortcuts, `[`/`]` mod cycling, Mouse Wheel scrolling, and live keybinding capture.
- **Dynamic UI Scaling & Word-Wrapped Description Panel:** Dynamic scaling modes (`Auto`, `Compact`, `Medium`, `Large`) with live `[-]`/`[=]` hotkeys, fitting up to 28 options per page, plus a 3-line word-wrapped description box.
- **Automatic 14-Locale Language Detection & i18n Engine:** 4-tier auto-detection cascade (Game configs, live Steamworks API, appmanifest, Windows OS) supporting all 14 official Helldivers 2 locales (`en`, `en-GB`, `fr`, `de`, `it`, `es`, `es-419`, `pt-BR`, `pl`, `ru`, `ja`, `ko`, `zh-Hans`, `zh-Hant`) with zero-letter-loss UTF-8 diacritic and Cyrillic transliteration.
- **Native `UML` v2.0.0 Developer API:** Complete 60-second modder framework (`UML.register`, `:on_init`, `:on_update`, `:on_shutdown`, `:bind_key`, `:option`, `:notify`, `:translate`, `:log`, `:error`, `UML.on`, `UML.emit`, `UML.register_translations`).
- **Pure-Lua Fake DLL Bridge & Native FFI Preservation:** Preserves native engine `ffi` / `bit` / `package.loadlib` when present while falling back to EAC-safe mock interfaces when absent.
- **Topological Dependency Sorter (DAG):** Resolves `-- HD2-Requires:` / `needs` prerequisites before dependents, eliminating load order race conditions.
- **Infinite Loop & Hang Watchdog:** Uses `debug.sethook` with a 3.0s threshold to detect and terminate runaway `while` loops, preventing game thread freezes.
- **Chat & Window Focus Guard:** Gated input polling that checks `Window.has_focus()` and `Enter` chat box state, preventing accidental hotkey activations while typing in multiplayer chat or alt-tabbed.
- **Crash Sentinel & Auto-Quarantine:** Writes an active sentinel file during mod initialization. If an unmanaged C++ crash occurs, the faulted mod is auto-quarantined on the next launch so the game boots cleanly.
- **Rogue Guest Boot Shield:** Intercepts secondary `boot` resources (`0xf476df93691895fa`) shipped accidentally in third-party mod archives (e.g. SEAF Artillery 2.0.0) without overwriting the engine entrypoint.
- **Live Script Hot-Reloading (`Ctrl+F5` Dev Mode):** Re-executes loose scripts from `<GameDir>/mods/` on demand without restarting the game.
- **Font Glyph Sanitizer:** Automatically sanitizes and transliterates non-ASCII Unicode characters before rendering, preventing engine assertion failures.
- **Automatic Log Rotation:** Automatically rotates `BingusSharedLoader.log` to `.log.old` when exceeding 5 MB to prevent unbounded disk usage.

---

## [1.0.1] - Hotfix Release
### Fixed
- **Launch Freeze / Black Screen on Startup**: Eliminated `os.execute` child process spawning in `open_log()` which caused Easy Anti-Cheat (EAC EOS) to suspend the engine thread and hang indefinitely on startup when dependent mods requested log handles.
- **Mod Lifecycle Safety**: Streamlined `BingusRuntime.guard()` to prevent `_G.update` execution locks during early boot.
- **Filesystem Path Overhead**: Cleaned package search paths to eliminate unnecessary directory probing under anti-cheat.

## [1.0.0] - Initial Release
### Added
- **Multi-Standard Engine Bootloader**: Unified runtime providing native support for CowboyBingus (API 1, BingusRuntime v1), Chef Shared Loader (API Levels 1, 2, 3), Boot Mod Loader (VeganSquid API 1), and HD2 Lua Runtime (hd2rt 0.1.0).
- **Circuit-Breaker Fault Isolation**: Protected `pcall` execution sandbox for all mod loads and frame updates. Upstream syntax bugs or runtime typos in third-party mods are logged and isolated without crashing the game to desktop.
- **Native Stingray Hotkey Polling**: Direct engine `Keyboard.button` and `Keyboard.pressed` input polling so registered mod keybindings (such as radar/HUD toggles) function reliably in-game.
- **100% Pure Lua 5.1 & Anti-Cheat Compliance**: Completely eliminated native Win32 FFI memory writes and GetModuleHandle probing for 100% crash-free launches under Easy Anti-Cheat (EAC EOS).
- **Extended Archive & Loose Mod Discovery**: Scans archives up to `patch_256` across `data/` and `../data/`, and enables loose script loading from `<GameDir>/mods/`.
- **Standard Polyfills**: Embedded 32-bit signed bitwise engine (`bit` and `bit32`) and standard `utf8` library for full backward and forward mod compatibility.
