(use-modules (gnu home)
             (gnu home services)
             (gnu home services shells)
             (gnu packages)
             (gnu services)
             (guix gexp)
             (guix transformations))

;; Make GL applications use the NVIDIA driver instead of Mesa
(define with-nvidia
  (options->transformation '((with-graft . "mesa=nvda@595"))))

(define %nvidia-packages
  (map (compose with-nvidia specification->package)
       '("mpv"
         "librewolf"
         "ungoogled-chromium")))

(define %emacs-packages
  (specifications->packages
   '("emacs"
     "emacs-company"
     "emacs-magit"
     "emacs-markdown-mode"
     "emacs-vterm"
     "emacs-yasnippet")))

(define %desktop-packages
  (specifications->packages
   '("deluge"
     "feh"
     "flameshot"
     "gimp"
     "google-chrome-stable"
     "nicotine+"
     "orage"
     "pcmanfm"
     "rhythmbox"
     "setxkbmap"
     "steam"
     ;; Wayland
     "grim"
     "slurp"
     "swaybg"
     "wl-clipboard")))

(define %cli-packages
  (specifications->packages
   '("btop"
     "git"
     "glibc"
     "gnupg"
     "htop"
     "imagemagick"
     "nvidia-htop"
     "opencode"
     "opencode-desktop"
     "patchelf"
     "python"
     "ripgrep"
     "vim")))

(define %fonts
  (specifications->packages
   '("font-aporetic"
     "font-gnu-unifont"
     "font-google-noto")))

(home-environment
 (packages (append %nvidia-packages
                   %emacs-packages
                   %desktop-packages
                   %cli-packages
                   %fonts))
 (services
  (append
   (list
    (service home-bash-service-type
             (home-bash-configuration
              (aliases
               '(("btop" . "LD_LIBRARY_PATH=/run/current-system/profile/lib btop")))
              (bashrc
               (list (plain-file "bashrc"
                                 "export PATH=\"$HOME/.local/bin:$PATH\"\n")))
              (bash-profile
               (list (plain-file "bash-profile"
                                 "# Prepend privileged programs.
export PATH=/run/privileged/bin:$PATH\n"))))))
   %base-home-services)))
