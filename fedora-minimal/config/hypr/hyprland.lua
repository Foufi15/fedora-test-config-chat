local home = os.getenv('HOME')
local action = home .. '/.local/share/fedora-minimal/bin/action '
local active, inactive = 'rgba(777777ff)', 'rgba(303030ff)'

hl.monitor({ output = '', mode = 'preferred', position = 'auto', scale = 1 })
hl.config({
 general = { gaps_in = 4, gaps_out = 6, border_size = 1, layout = 'dwindle', resize_on_border = true, col = { active_border = active, inactive_border = inactive } },
 dwindle = { preserve_split = true },
 -- Groups play the role of AeroSpace's accordion: moving the focus walks through them.
 binds = { movefocus_cycles_groupfirst = true },
 group = { col = { border_active = active, border_inactive = inactive }, groupbar = { col = { active = active, inactive = inactive } } },
 decoration = { rounding = 10, blur = { enabled = true, size = 6, passes = 2 } },
 input = { kb_layout = 'fr', touchpad = { natural_scroll = true } },
 misc = { disable_hyprland_logo = true, disable_splash_rendering = true, background_color = 'rgb(1b1d21)' },
})
hl.curve('smooth', { type = 'bezier', points = { { 0.2, 0.8 }, { 0.2, 1.0 } } })
hl.animation({ leaf = 'windows', enabled = true, speed = 2, bezier = 'smooth' })
hl.animation({ leaf = 'workspaces', enabled = true, speed = 2, bezier = 'smooth' })
hl.gesture({ fingers = 3, direction = 'horizontal', action = 'workspace' })
hl.layer_rule({ match = { namespace = '^(dms:.*)$' }, blur = true, ignore_alpha = 0.5 })
hl.on('hyprland.start', function() hl.exec_cmd(home .. '/.local/share/fedora-minimal/bin/session') end)

mod = 'SUPER'
dofile(home .. '/.config/fedora-minimal/user.lua')

local function run(key, name, opts) hl.bind(key, hl.dsp.exec_cmd(action .. name), opts) end
run(mod .. ' + RETURN', 'terminal')
run(mod .. ' + SPACE', 'launcher')
run(mod .. ' + TAB', 'overview')
run(mod .. ' + C', 'control')
run(mod .. ' + N', 'notifications')
run('SUPER + L', 'lock')
run(mod .. ' + ESCAPE', 'power')
run(mod .. ' + SHIFT + S', 'screenshot')
hl.bind(mod .. ' + E', hl.dsp.exec_cmd('nautilus'))
hl.bind(mod .. ' + Q', hl.dsp.window.close())
hl.bind(mod .. ' + F', hl.dsp.window.fullscreen({ mode = 'fullscreen' }))
hl.bind(mod .. ' + SHIFT + ESCAPE', hl.dsp.exit())
hl.bind('ALT + SHIFT + SPACE', hl.dsp.window.float({ action = 'toggle' }))

for k, d in pairs({ H = 'l', J = 'd', K = 'u', L = 'r' }) do
 hl.bind('ALT + ' .. k, hl.dsp.focus({ direction = d }))
 hl.bind('ALT + SHIFT + ' .. k, hl.dsp.window.move({ direction = d, group_aware = true }))
end

-- code:N is a physical key, so these work on AZERTY and QWERTY alike.
-- US positions: - = resize, / split direction, comma group, ` previous workspace, 1-9 workspaces.
hl.bind('ALT + code:20', hl.dsp.window.resize({ x = -50, y = 0, relative = true }), { repeating = true })
hl.bind('ALT + code:21', hl.dsp.window.resize({ x = 50, y = 0, relative = true }), { repeating = true })
hl.bind('ALT + SHIFT + code:20', hl.dsp.window.resize({ x = 0, y = -50, relative = true }), { repeating = true })
hl.bind('ALT + SHIFT + code:21', hl.dsp.window.resize({ x = 0, y = 50, relative = true }), { repeating = true })
hl.bind('ALT + code:61', hl.dsp.layout('togglesplit'))
hl.bind('ALT + code:59', hl.dsp.group.toggle())
hl.bind('ALT + code:49', hl.dsp.focus({ workspace = 'previous' }))
for i = 1, 9 do
 hl.bind('ALT + code:' .. (i + 9), hl.dsp.focus({ workspace = tostring(i) }))
 hl.bind('ALT + SHIFT + code:' .. (i + 9), hl.dsp.window.move({ workspace = tostring(i) }))
end

hl.bind('ALT + SHIFT + TAB', hl.dsp.workspace.move({ monitor = '+1' }))
hl.bind('ALT + CTRL + H', hl.dsp.window.move({ monitor = 'l' }))
hl.bind('ALT + CTRL + L', hl.dsp.window.move({ monitor = 'r' }))
hl.bind(mod .. ' + mouse:272', hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. ' + mouse:273', hl.dsp.window.resize(), { mouse = true })

run('XF86AudioRaiseVolume', 'volume-up', { locked = true, repeating = true })
run('XF86AudioLowerVolume', 'volume-down', { locked = true, repeating = true })
run('XF86AudioMute', 'volume-mute', { locked = true })
run('XF86MonBrightnessUp', 'brightness-up', { locked = true, repeating = true })
run('XF86MonBrightnessDown', 'brightness-down', { locked = true, repeating = true })
