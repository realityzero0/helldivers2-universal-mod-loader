-- tests/test_v208_compat_and_folds.lua
-- Verifies UML v2.0.8 features:
--   1. Chef 1.5.4 Stingray crash guards (BAD_KINDS, stale world units, NEVER calls/tables, crash breadcrumb journal)
--      + Chef 1.5.4 APIs (despawn, budget, particles, stop_particles, link, unlink, read-only capabilities)
--   2. Collapsible F9 categories (spec.heading, spec.sub, spec.fold, blank-choice fallback dividers)
--   3. Objective Tracker guest-boot hosting (non-top-level setfenv + init/update/render/shutdown wiring)
--   4. Rat's Shared Loader 1.0.1 / hd2rt / Armor Transmog 1.1.5 interop (both UML-as-host and Rat-as-host)

local FAMILY = "9ba626afa44a3aa3"
local SANDBOX = "tests/tmp_v208"
os.execute('mkdir "tests\\tmp_v208\\Arrowhead\\Helldivers2" 2>nul')
os.execute('mkdir "tests\\tmp_v208\\UniversalModLoader" 2>nul')
os.execute('mkdir "data" 2>nul')

local real_getenv = os.getenv
os.getenv = function(k)
    if k == "APPDATA" or k == "LOCALAPPDATA" then return SANDBOX end
    return real_getenv(k)
end

local function u32(n)
    return string.char(n % 256, math.floor(n / 256) % 256, math.floor(n / 65536) % 256, math.floor(n / 16777216) % 256)
end
local LUA_TYPE = string.char(0xE2, 0x17, 0xD1, 0x2C, 0xFA, 0x8D, 0x4E, 0xA1)
local BOOT_HASH = string.char(0xFA, 0x95, 0x18, 0x69, 0x93, 0xDF, 0x76, 0xF4)

local function build_patch(key_bytes, src)
    local header = u32(0xF0000011) .. u32(1) .. u32(1) .. string.rep("\0", 60)
    local type_tbl = string.rep("\0", 8) .. LUA_TYPE .. string.rep("\0", 16)
    local off = 72 + 32 + 80
    local body = u32(#src) .. u32(2) .. src
    local row = key_bytes .. LUA_TYPE .. u32(off) .. u32(0) .. string.rep("\0", 32) .. u32(#body) .. string.rep("\0", 20)
    return header .. type_tbl .. row .. body
end

local written = {}
local function put_patch(n, key_bytes, src)
    local p = "data/" .. FAMILY .. ".patch_" .. n
    local f = assert(io.open(p, "wb")); f:write(build_patch(key_bytes, src)); f:close()
    written[#written + 1] = p
end

local function cleanup_patches()
    for _, p in ipairs(written) do os.remove(p) end
    written = {}
end

local passed, failed = 0, 0
local function check(name, cond, detail)
    if cond then
        passed = passed + 1
        print("  [PASS] " .. name)
    else
        failed = failed + 1
        print("  [FAIL] " .. name .. (detail and (" (" .. tostring(detail) .. ")") or ""))
    end
end

-- Seed an unmatched breadcrumb in uml_crash_trace.txt to verify crash journal skips it on boot!
do
    local tf = assert(io.open(SANDBOX .. "\\Arrowhead\\Helldivers2\\uml_crash_trace.txt", "w"))
    tf:write("# uml_crash_trace 2.0.8\n")
    tf:write("> mods/v208/btm_probe|Unit.world_position|dead_kind\n")
    tf:close()
end

-- Patch 480: B&TM-like Chef 1.5.4 probe
put_patch(480, string.rep(string.char(0xD1), 8), [[
-- HD2-Addon: mods/v208/btm_probe
local chef = ...
local M = {
    guarded_ok = (type(chef.despawn) == 'function' and type(chef.budget) == 'function'),
    has_folds = chef.has('option_folds') == true,
    has_guard = chef.has('crash_guard') == true,
    log_dir = chef.log_directory,
    budget_def = chef.budget(),
    budget_set = chef.budget(6.5),
    chef = chef
}
chef.title('HUDdle Fold Probe')
chef.option('opt_a1', { type = 'toggle', default = true, label = 'Alpha One', heading = 'Alpha Section', fold = false })
chef.option('opt_a2', { type = 'toggle', default = false, label = 'Alpha Two' })
chef.option('opt_b1', { type = 'toggle', default = true, label = 'Beta One', heading = 'Beta Section', fold = true })
chef.option('opt_b2', { type = 'toggle', default = false, label = 'Beta Two' })
chef.option('cat_gamma', { type = 'choice', label = 'Gamma Fallback', choices = { ' ', '  ' }, default = 1 })
chef.option('gap_spacer', { type = 'choice', label = ' ', choices = { ' ', '  ' }, default = 1 })
chef.option('opt_g1', { type = 'toggle', default = true, label = 'Gamma One' })
rawset(_G, 'V208_BTM_PROBE', M)
return M
]])

-- Patch 481: Mock Objective Tracker Loader boot resource (0xF476DF93691895FA)
put_patch(481, BOOT_HASH, [[
-- Objective Tracker Loader 0.2.6 (mock)
local top_level = rawequal(getfenv(1), getfenv(0))
rawset(_G, 'OBJECTIVE_TRACKER_LOADER', '0.2.6')
rawset(_G, 'V208_OT_STATE', { top_level = top_level, inits = 0, updates = 0, renders = 0, shuts = 0 })
function init() _G.V208_OT_STATE.inits = _G.V208_OT_STATE.inits + 1 end
function update(dt) _G.V208_OT_STATE.updates = _G.V208_OT_STATE.updates + 1 end
function render() _G.V208_OT_STATE.renders = _G.V208_OT_STATE.renders + 1 end
function shutdown() _G.V208_OT_STATE.shuts = _G.V208_OT_STATE.shuts + 1 end
]])

-- Patch 482 & 483 & 484: Rat's Shared Loader 1.0.1 hd2rt/core + Transmog + NativeNotification (-- @after ordering!)
-- Deliberately place dependents at LOWER patch numbers than mods/hd2rt/core to verify topological sorting!
put_patch(482, string.rep(string.char(0xD2), 8), [[
-- HD2-Addon: mods/hd2tm/transmog
-- @loader rat
-- @requires mods/hd2rt/core
local rt = require('hd2rt')
local order = rawget(_G, 'V208_RAT_ORDER') or {}
order[#order + 1] = 'transmog:' .. tostring(rt and rt.real_hd2rt)
rawset(_G, 'V208_RAT_ORDER', order)
return true
]])

put_patch(483, string.rep(string.char(0xD3), 8), [[
-- HD2-Addon: mods/native_notification/core
-- @loader rat
-- @after mods/hd2rt/core
local rt = rawget(_G, 'HD2Runtime')
local order = rawget(_G, 'V208_RAT_ORDER') or {}
order[#order + 1] = 'native_notif:' .. tostring(rt and rt.real_hd2rt)
rawset(_G, 'V208_RAT_ORDER', order)
return true
]])

put_patch(484, string.rep(string.char(0xD4), 8), [[
-- HD2-Addon: mods/hd2rt/core
-- @loader rat
local L = rawget(_G, 'SharedLoader')
local loader = L and type(L.mod) == 'function' and L.mod()
assert(loader, 'SharedLoader.mod() missing!')
local public = { real_hd2rt = true, version = '0.1.1', ticks = 0 }
package.loaded['hd2rt'] = public
rawset(_G, 'HD2Runtime', public)
loader.on('update', function(dt) public.ticks = public.ticks + 1 end)
local order = rawget(_G, 'V208_RAT_ORDER') or {}
order[#order + 1] = 'hd2rt_core'
rawset(_G, 'V208_RAT_ORDER', order)
return public
]])

-- Mock Stingray engine
local main_world = { id = "world_1" }
local wtime = 0
local destroyed_units = {}
local destroyed_particles = {}
local linked = {}
local next_p = 1
local Vector3 = setmetatable({ to_elements = function(v) return v.x, v.y, v.z end }, {
    __call = function(_, x, y, z) return { x = x, y = y, z = z } end
})
local good_unit = { id = "good", alive = true, name = "#ID[1111111111111111]" }
local bad_unit  = { id = "bad",  alive = true, name = "#ID[46cab355bd8d4d37]" }
local stale_unit = { id = "stale", alive = true, name = "#ID[2222222222222222]" }

_G.stingray = {
    Application = {
        main_world = function() return main_world end,
        worlds = function() return { main_world } end,
        user_setting = function() return nil end
    },
    World = {
        time = function() return wtime end,
        num_units = function() return 6000 end,
        units = function() return { good_unit, bad_unit, stale_unit } end,
        units_by_resource = function() return { good_unit } end,
        spawn_unit = function(w, id, pos) return { id = "spawned_" .. tostring(id), alive = true, name = "#ID[3333333333333333]" } end,
        destroy_unit = function(w, u) destroyed_units[u] = true; u.alive = false end,
        create_particles = function(w, id, pos) local h = next_p; next_p = next_p + 1; return h end,
        are_particles_playing = function(w, h) return not destroyed_particles[h] end,
        destroy_particles = function(w, h) destroyed_particles[h] = true end,
        link_unit = function(w, c, cn, p, pn) linked[c] = p end,
        unlink_unit = function(w, c) linked[c] = nil end,
        create_screen_gui = function(w) return { world = w } end,
        destroy_gui = function() end
    },
    Unit = {
        alive = function(u) return type(u) == "table" and u.alive == true end,
        debug_name = function(u) return u.name end,
        world_position = function(u, n) return Vector3(1, 2, 3) end,
        has_node = function(u, nm) return nm == "root" end,
        node = function(u, nm) return 1 end
    },
    IdString64 = { from_hex = function(h) return "id64:" .. tostring(h) end },
    Vector3 = Vector3,
    Quaternion = { identity = function() return { 0, 0, 0, 1 } end },
    Localizer = { lookup = function() error("should never be called!") end },
    AI = { find_intersecting_units = function() error("should never be called!") end },
    Gui = { resolution = function() return 1920, 1080 end, rect = function() end, text = function() end },
    Keyboard = { button_id = function() return nil end, pressed = function() return false end, button = function() return 0 end },
    Mouse = { button_id = function() return nil end, pressed = function() return false end, button = function() return 0 end },
    Window = { has_focus = function() return true end }
}

print("=== Running UML v2.0.8 Compatibility & Collapsible Folds Tests ===")
do
    local bf = assert(io.open("src/boot_loader.lua", "rb"))
    local bsrc = bf:read("*a")
    bf:close()
    check("boot_loader.lua has no literal 'Objective Tracker Loader' (so OT host_boot chains into UML)",
        bsrc:find("Objective Tracker " .. "Loader", 1, true) == nil)
end
local ok_boot, err_boot = pcall(dofile, "src/boot_loader.lua")
check("boot_loader.lua loads cleanly without hitting 200-local limit", ok_boot, err_boot)

if ok_boot then
    -- 1. B&TM / Chef 1.5.4 checks
    local btm = rawget(_G, "V208_BTM_PROBE")
    check("B&TM startup guard passes (despawn + budget present)", btm and btm.guarded_ok == true)
    check("chef.has('option_folds') & chef.has('crash_guard') true", btm and btm.has_folds and btm.has_guard)
    check("chef.budget() default 4.0 and setter 6.5", btm and btm.budget_def == 4.0 and btm.budget_set == 6.5)
    local ok_cap_write = pcall(function() btm.chef.capabilities.foo = true end)
    check("chef.capabilities is read-only", not ok_cap_write)

    -- Unsettled world (< 3s) refuses Unit.world_position
    update(0.1)
    local upos_unsettled, uerr_unsettled = btm.chef.call("Unit.world_position", good_unit, 1)
    check("Unsettled world (<3s) refuses Unit.world_position", upos_unsettled == nil and tostring(uerr_unsettled):find("settled", 1, true) ~= nil, uerr_unsettled)

    -- Settle world (>= 3s)
    for _ = 1, 10 do wtime = wtime + 0.4; update(0.4) end

    -- Good unit succeeds
    local pos_ok = btm.chef.call("Unit.world_position", good_unit, 1)
    check("Settled world allows Unit.world_position on good unit", type(pos_ok) == "table" and pos_ok.x == 1)

    -- BAD_KINDS (46cab355bd8d4d37) refused!
    local bad_pos, bad_err = btm.chef.call("Unit.world_position", bad_unit, 1)
    check("BAD_KINDS 46cab355bd8d4d37 refused on Unit.world_position", bad_pos == nil and tostring(bad_err):find("46cab355bd8d4d37", 1, true) ~= nil, bad_err)

    -- NEVER tables / calls refused!
    local loc_v, loc_err = btm.chef.call("Localizer.lookup", "abc")
    check("Localizer.lookup refused", loc_v == nil and tostring(loc_err):find("not available", 1, true) ~= nil, loc_err)
    local ai_v, ai_err = btm.chef.call("AI.find_intersecting_units")
    check("AI.find_intersecting_units refused", ai_v == nil and tostring(ai_err):find("not available", 1, true) ~= nil, ai_err)

    -- Crash journal skipped previously crashed call_kind
    local sk_v, sk_err = btm.chef.call_kind("Unit.world_position", "dead_kind", good_unit, 1)
    check("Crash journal skips unmatched '>' key from previous launch", sk_v == nil and sk_err == "skipped", sk_err)

    -- Spawn + despawn + particles + stop_particles + link + unlink
    local sp_u = btm.chef.spawn("deadbeef", 1, 2, 3)
    check("chef.spawn creates unit", sp_u ~= nil and sp_u.alive == true)
    local ok_link = btm.chef.link(sp_u, good_unit, "root", 1)
    check("chef.link links unit", ok_link == true and linked[sp_u] == good_unit)
    local ok_unlink = btm.chef.unlink(sp_u)
    check("chef.unlink unlinks unit", ok_unlink == true and linked[sp_u] == nil)
    local ok_desp = btm.chef.despawn(sp_u)
    check("chef.despawn destroys spawned unit", ok_desp == true and destroyed_units[sp_u] == true)
    local ph = btm.chef.particles("cafebabe", 1, 2, 3)
    check("chef.particles creates particle handle", type(ph) == "number")
    local ok_stop_p = btm.chef.stop_particles(ph)
    check("chef.stop_particles destroys particle handle", ok_stop_p == true and destroyed_particles[ph] == true)

    -- Stale unit from previous world refused after world change
    btm.chef.call("Unit.world_position", stale_unit, 1) -- stamp in world 1
    main_world = { id = "world_2" }
    wtime = 0
    for _ = 1, 10 do wtime = wtime + 0.4; update(0.4) end
    local st_v, st_err = btm.chef.call("Unit.world_position", stale_unit, 1)
    check("Stale unit from previous world refused", st_v == nil and tostring(st_err):find("previous world", 1, true) ~= nil, st_err)

    -- 2. Collapsible F9 categories (spec.heading, spec.fold, blank-choice divider)
    local mom = rawget(_G, "ModOptionsMenu")
    check("ModOptionsMenu present for fold verification", type(mom) == "table")
    local reg = mom.registered
    check("spec.heading & spec.fold preserved on registered option", reg and reg["opt_b1"] and reg["opt_b1"].heading == "Beta Section" and reg["opt_b1"].fold == true)

    -- 3. Objective Tracker guest-boot hosting
    local ot_st = rawget(_G, "V208_OT_STATE")
    check("Objective Tracker ran in non-top-level setfenv", ot_st and ot_st.top_level == false)
    check("Objective Tracker update hook ran", ot_st and ot_st.updates > 0)
    render()
    check("Objective Tracker render hook ran", ot_st and ot_st.renders > 0)

    -- 4. Rat's Shared Loader 1.0.1 / hd2rt / Transmog 1.1.5 interop
    local r_order = rawget(_G, "V208_RAT_ORDER") or {}
    check("mods/hd2rt/core ran BEFORE transmog & native_notification (-- @requires & -- @after)",
        r_order[1] == "hd2rt_core" and #r_order == 3, table.concat(r_order, ", "))
    check("Transmog & NativeNotification received real HD2Runtime",
        (r_order[2] == "transmog:true" or r_order[3] == "transmog:true") and
        (r_order[2] == "native_notif:true" or r_order[3] == "native_notif:true"),
        table.concat(r_order, ", "))
    check("Real HD2Runtime update hook ticked via SharedLoader.mod().on('update')",
        _G.HD2Runtime and _G.HD2Runtime.real_hd2rt == true and _G.HD2Runtime.ticks > 0)

    shutdown()
    check("Objective Tracker shutdown hook ran", ot_st and ot_st.shuts == 1)
    local tf_chk = io.open(SANDBOX .. "\\Arrowhead\\Helldivers2\\uml_crash_trace.txt", "r")
    local tf_txt = tf_chk and tf_chk:read("*a") or ""
    if tf_chk then tf_chk:close() end
    check("Crash journal wrote 'clean' on shutdown", tf_txt:find("clean", 1, true) ~= nil)
end

cleanup_patches()
os.execute('rmdir /s /q "tests\\tmp_v208" 2>nul')
print(string.format("RESULTS: %d passed, %d failed", passed, failed))
if failed > 0 then os.exit(1) end
