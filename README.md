# hyprland-liquid-glass

A Liquid Glass Hyprland session that sits next to an existing one, plus a matching SDDM login theme.
Based on [sudarshanmg/liquid-glass](https://github.com/sudarshanmg/liquid-glass) (commit e1dffd3, MIT).

Not affiliated with or endorsed by Apple. Apple, macOS, and Liquid Glass are trademarks of Apple Inc.

## Not in this repo

- Wallpaper: put one at `~/.config/wallpapers/wallpaper.jpg`, or change `config/hypr/modules/autostart.lua`.

## Requirements (Arch)

    sudo pacman -S --needed hyprland quickshell kitty starship awww hypridle hyprlock grim slurp \
      wl-clipboard wf-recorder jq brightnessctl btop python qt6-5compat shader-slang sddm

Also used: polkit-kde-agent, firefox, yazi. Env settings assume an NVIDIA GPU (`config/hypr/modules/env.lua`).

## Restore

Run from the repo root, on a machine with no `~/.config/liquid-glass-session` yet.

    G=~/.config/liquid-glass-session
    mkdir -p $G ~/.local/bin
    cp -r config/. $G/
    # everything else in ~/.config is shared with the normal session
    for e in ~/.config/*; do n=${e##*/}; [ -e $G/$n ] || [ $n = quickshell ] || ln -s $e $G/$n; done
    cp bin/* ~/.local/bin/
    mkdir -p ~/.local/share/fonts/quickshell
    cp config/quickshell/assets/fonts/*.ttf ~/.local/share/fonts/quickshell/
    fc-cache -f

Session entry (fix the home path in `Exec` first):

    sudo install -Dm644 session/hyprland-glass.desktop /usr/share/wayland-sessions/hyprland-glass.desktop

Login theme. Copy your wallpaper to `sddm/liquid-glass/background.jpg` first.

    sudo cp -r sddm/liquid-glass /usr/share/sddm/themes/
    sudo install -Dm644 sddm/10-liquid-glass-theme.conf /etc/sddm.conf.d/10-liquid-glass-theme.conf

If the login screen breaks: Ctrl+Alt+F3, then `sudo rm /etc/sddm.conf.d/10-liquid-glass-theme.conf && sudo systemctl restart sddm`.
