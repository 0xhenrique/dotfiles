#!/bin/bash

sudo pacman -Syu --noconfirm
sudo pacman -S --needed --noconfirm base-devel git
# --- Install yay (AUR helper) ---
git clone https://aur.archlinux.org/yay.git
cd yay/
makepkg -si --noconfirm
cd ..
sudo rm -rd yay

sudo sed -i 's/^#\[multilib\]/[multilib]/' /etc/pacman.conf

# --- Packages ---
sudo pacman -S --noconfirm neofetch emacs vim ripgrep noto-fonts noto-fonts-extra noto-fonts-emoji noto-fonts-cjk gimp imagemagick orage

yay -S --noconfirm nicotine-plus-git deluge-git feh ttf-aporetic librewolf-bin btop htop nicotine picom mpv nvitop steam ttf-unifontex-mono

# --- Configs ---
setxkbmap -layout 'us,br' -option 'grp:win_space_toggle'

-;; Kensington Orbit scroll utility - change the '11' to the actual ID from 'xinput list' command
-;; You can also use 'xev | grep ButtonPress' to know identify the buttons
-;(start-process-shell-command
-; "xinput" nil "xinput set-prop 12 'libinput Middle Emulation Enabled' 1")
-;(start-process-shell-command
-; "xinput" nil "xinput set-prop 12 'libinput Scroll Method Enabled' 0 0 1")
-
-;; Disable top buttons in Kensington Expert (2 and 8), keep bottom buttons (1 and 3)
-;; (start-process-shell-command
-;;  "xinput" nil "xinput set-button-map 12 1 0 3 0 0 0 0 0")
