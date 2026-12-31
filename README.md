# hyprland-liquid-glass

![Lock screen with a glass clock over the included wallpaper](docs/lockscreen.png)

A Liquid Glass Hyprland session you can choose alongside your existing one, plus an optional SDDM login theme that applies to the whole machine.
Based on [sudarshanmg/liquid-glass](https://github.com/sudarshanmg/liquid-glass) (commit e1dffd3, MIT).

Not affiliated with or endorsed by Apple. Apple, macOS, and Liquid Glass are trademarks of Apple Inc.

## Wallpaper

`wallpapers/wallpaper.png` is an original 3440x1440 gradient, included here. To use another, change `config/hypr/modules/autostart.lua`.

## Keys

| Keys | Action |
|---|---|
| Super+Space | app launcher |
| Super+Q / Super+E | terminal / file manager |
| Super+F | Firefox |
| Super+C / Super+V | close window / toggle floating |
| Super+H J K L, or arrows | move focus |
| Super+Shift+H / L | swap window left / right |
| Super+Alt+H / L | split 1/4-3/4 / 3/4-1/4 |
| Super+T / Super+Alt+P | toggle split / pseudo-tile |
| Super+1-0 | switch workspace (add Shift to move the window) |
| Super+S | scratchpad (add Shift to send the window) |
| Super+P | screenshot to clipboard |
| Super+Alt+R (+Shift) | record a region (the whole screen) |
| Super+I | Control Center |
| Super+Escape | lock |
| Super+Shift+M | log out |

## Requirements (Arch)

    sudo pacman -S --needed hyprland quickshell kitty starship awww hypridle hyprlock grim slurp \
      wl-clipboard wf-recorder jq brightnessctl btop python qt6-5compat shader-slang sddm \
      polkit-kde-agent firefox yazi playerctl libnotify wireplumber

Env settings assume an NVIDIA GPU (`config/hypr/modules/env.lua`).

## Install with Claude Code

Clone the repo, open Claude Code in it and ask: *"Install this setup by following the README."*

**Notes for agents**

- Back up `~/.config` before writing, and don't overwrite the existing Hyprland config.
- Check the GPU. Without an NVIDIA card, remove the NVIDIA lines from `config/hypr/modules/env.lua`.
- Give the user the `sudo` commands to run.
- Before the user logs out, run `Hyprland --verify-config -c ~/.config/liquid-glass-session/hypr/hyprland.lua`.
- Install the login theme only if the user asks, and give them the recovery command first.

## Restore

Run from the repo root, on a machine with no `~/.config/liquid-glass-session` yet.

    G=~/.config/liquid-glass-session
    mkdir -p $G ~/.local/bin
    cp -r config/. $G/
    # everything else in ~/.config is shared with the normal session
    for e in ~/.config/*; do n=${e##*/}; [ -e $G/$n ] || [ $n = quickshell ] || ln -s $e $G/$n; done
    cp bin/record_*.sh ~/.local/bin/
    mkdir -p ~/.config/wallpapers
    cp -n wallpapers/wallpaper.png ~/.config/wallpapers/
    mkdir -p ~/.local/share/fonts/quickshell
    cp config/quickshell/assets/fonts/*.ttf ~/.local/share/fonts/quickshell/
    fc-cache -f

Session launcher and entry:

    sudo install -Dm755 bin/hypr-glass /usr/local/bin/hypr-glass
    sudo install -Dm644 session/hyprland-glass.desktop /usr/share/wayland-sessions/hyprland-glass.desktop

Login theme. Copy the wallpaper in first: `cp wallpapers/wallpaper.png sddm/liquid-glass/background.png`.

    sudo cp -r sddm/liquid-glass /usr/share/sddm/themes/
    sudo install -Dm644 sddm/10-liquid-glass-theme.conf /etc/sddm.conf.d/10-liquid-glass-theme.conf

If the login screen breaks: Ctrl+Alt+F3, then `sudo rm /etc/sddm.conf.d/10-liquid-glass-theme.conf && sudo systemctl restart sddm`.

## Prompt

To use the themed starship prompt in this session only, add to `~/.bashrc`:

    [ -n "$XDG_CONFIG_HOME" ] && [ -f "$XDG_CONFIG_HOME/starship/theme.toml" ] && export STARSHIP_CONFIG="$XDG_CONFIG_HOME/starship/theme.toml"
    eval "$(starship init bash)"
