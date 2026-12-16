-- GTA VI Native-Style Minimalist Speedometer (VISE Luau)
-- Only visible while inside a vehicle. Zero gameplay/story changes.
-- Hotkeys:
--   F12       : Toggle speedometer on/off
--   Shift+F12 : Switch KM/H <-> MPH

local function load_bool(key: string, fallback: boolean): boolean
    local v = vise.storage.get(key)
    return if type(v) == "boolean" then v else fallback
end

local show_hud: boolean = load_bool("speedo_show", true)
local use_mph: boolean = load_bool("speedo_mph", false)

local in_vehicle: boolean = false
local speed_kmh: number = 0.0
local smooth_kmh: number = 0.0

local font_big: number? = nil
local font_unit: number? = nil

vise.log("speedometer.luau: GTA VI HUD style loaded (F12 toggle, Shift+F12 KM/H-MPH)")

vise.on_tick(function(dt: number)
    if vise.input.just_pressed("F12") then
        if vise.input.is_down("SHIFT") then
            use_mph = not use_mph
            vise.storage.set("speedo_mph", use_mph)
        else
            show_hud = not show_hud
            vise.storage.set("speedo_show", show_hud)
        end
    end

    if not vise.native.available() then
        in_vehicle = false
        speed_kmh = 0.0
        return
    end

    local ok_ped, ped = pcall(vise.native.call, "PLAYER::PLAYER_PED_ID", "->h")
    if not ok_ped or not vise.native.handle_valid(ped) then
        in_vehicle = false
        speed_kmh = 0.0
        return
    end

    local ok_veh, veh = pcall(vise.native.call, "PED::GET_VEHICLE_PED_IS_USING", "h,b->h", ped, false)
    local valid_veh = false
    if ok_veh and vise.native.handle_valid(veh) then
        local ok_ex, exists = pcall(vise.native.call, "ENTITY::DOES_ENTITY_EXIST", "h->b", veh)
        valid_veh = ok_ex and exists == true
    end

    if not valid_veh then
        in_vehicle = false
        speed_kmh = 0.0
        smooth_kmh = 0.0
        return
    end

    in_vehicle = true
    local ok_spd, speed_mps = pcall(vise.native.call, "ENTITY::GET_ENTITY_SPEED", "h->f32", veh)
    if ok_spd and type(speed_mps) == "number" then
        speed_kmh = math.max(0.0, speed_mps * 3.6)
        local alpha = math.clamp((if dt > 0.0 and dt < 0.25 then dt else 0.016) * 14.0, 0.15, 1.0)
        smooth_kmh = smooth_kmh + (speed_kmh - smooth_kmh) * alpha
    end
end)

vise.ui.on_hud(function()
    if not show_hud or not in_vehicle then
        return
    end

    if font_big == nil then
        font_big = vise.ui.load_font("fonts/bahnschrift.ttf", 44)
    end
    if font_unit == nil then
        font_unit = vise.ui.load_font("fonts/bahnschrift.ttf", 14)
    end

    -- Bottom-right anchor (aligned with minimap baseline)
    local right_x = 2006
    local bottom_y = 1118
    local bar_w = 158
    local x0 = right_x - bar_w

    -- Subtle translucent backing so digits stay crisp over bright roads
    vise.ui.draw_rect(x0 - 14, bottom_y - 64, bar_w + 26, 70, 0.04, 0.05, 0.07, 0.42, 4.0)

    local display_val = if use_mph then smooth_kmh * 0.621371 else smooth_kmh
    local unit_str = if use_mph then "MPH" else "KM/H"
    local num_str = tostring(math.floor(display_val + 0.5))

    local unit_w, _ = vise.ui.measure_text(unit_str, font_unit)
    local num_w, _ = vise.ui.measure_text(num_str, font_big)

    local unit_x = right_x - unit_w
    local unit_y = bottom_y - 32
    local num_x = unit_x - num_w - 8
    local num_y = bottom_y - 57

    -- Soft drop shadows + crisp white digits
    vise.ui.draw_text(num_x + 2, num_y + 2, num_str, 0.0, 0.0, 0.0, 0.72, font_big)
    vise.ui.draw_text(num_x, num_y, num_str, 0.98, 0.98, 1.0, 0.98, font_big)

    vise.ui.draw_text(unit_x + 1, unit_y + 1, unit_str, 0.0, 0.0, 0.0, 0.65, font_unit)
    vise.ui.draw_text(unit_x, unit_y, unit_str, 0.78, 0.82, 0.88, 0.90, font_unit)

    -- Segmented GTA VI-style speed bar (16 ticks: white -> cyan -> coral-pink)
    local segs = 16
    local gap = 3
    local seg_w = (bar_w - gap * (segs - 1)) / segs
    local bar_y = bottom_y - 10
    local bar_h = 4
    local filled = math.clamp(smooth_kmh / 240.0, 0.0, 1.0) * segs

    for i = 0, segs - 1 do
        local sx = x0 + i * (seg_w + gap)
        if i + 0.35 <= filled then
            local t = i / (segs - 1)
            local r, g, b = 0.96, 0.97, 1.0
            if t > 0.75 then
                -- Vice City coral-pink at high speed
                r, g, b = 0.98, 0.36, 0.56
            elseif t > 0.45 then
                -- Subtle cyan-white transition (matches stamina HUD)
                r, g, b = 0.52, 0.92, 0.90
            end
            vise.ui.draw_rect(sx, bar_y, seg_w, bar_h, r, g, b, 0.95, 1.0)
        else
            vise.ui.draw_rect(sx, bar_y, seg_w, bar_h, 0.85, 0.88, 0.95, 0.18, 1.0)
        end
    end
end)
