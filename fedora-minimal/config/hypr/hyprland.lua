local path = os.getenv('HOME') .. '/.local/share/fedora-minimal/bin/'
hl.config({ general = { gaps_in = 4, gaps_out = 6, border_size = 1, layout = 'dwindle' }, decoration = { rounding = 10, blur = { enabled = false } }, input = { kb_layout = 'fr', touchpad = { natural_scroll = true } }, misc = { disable_hyprland_logo = true, disable_splash_rendering = true } })
hl.on('hyprland.start', function() hl.exec_cmd(path .. 'session') end)
local function cmd(key, command) hl.bind(key, hl.dsp.exec_cmd(command)) end
cmd('SUPER + RETURN', path .. 'action terminal')
cmd('SUPER + SPACE', path .. 'action launcher')
cmd('SUPER + TAB', path .. 'action overview')
cmd('SUPER + L', 'hyprlock')
cmd('SUPER + E', 'nautilus')
cmd('SUPER + SHIFT + S', path .. 'action screenshot')
-- hyprctl's legacy dispatch interface may be unavailable on later releases.
hl.bind('SUPER + Q', hl.dsp.window.close())
hl.bind('SUPER + F', hl.dsp.window.fullscreen({ mode = 'fullscreen' }))
hl.bind('SUPER + SHIFT + ESCAPE', hl.dsp.exit())
for k,d in pairs({ H='l',J='d',K='u',L='r' }) do
 hl.bind('ALT + '..k, hl.dsp.focus({ direction = d }))
 hl.bind('ALT + SHIFT + '..k, hl.dsp.window.move({ direction = d }))
end
for i=1,9 do
 hl.bind('ALT + '..i, hl.dsp.focus({ workspace = tostring(i) }))
 hl.bind('ALT + SHIFT + '..i, hl.dsp.window.move({ workspace = tostring(i) }))
end
cmd('XF86AudioRaiseVolume','wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+')
cmd('XF86AudioLowerVolume','wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-')
cmd('XF86AudioMute','wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle')
cmd('XF86MonBrightnessUp','brightnessctl set +5%')
cmd('XF86MonBrightnessDown','brightnessctl set 5%-')
