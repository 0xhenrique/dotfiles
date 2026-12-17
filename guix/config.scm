(use-modules (gnu)
             (gnu packages base)
             (gnu packages linux)
             (nongnu packages linux)
             (nongnu packages nvidia)
             (nongnu system linux-initrd)
             (nonguix transformations))

(use-service-modules cups desktop networking ssh xorg sddm samba
                     virtualization)

(define %childhurd-os
  (operating-system
   (inherit %hurd-vm-operating-system)
   (services
    (modify-services (operating-system-user-services
                      %hurd-vm-operating-system)
                     (openssh-service-type
                      config => (openssh-configuration
                                 (inherit config)
                                 (authorized-keys
                                  `(("root"
                                     ,(local-file
                                       "/home/0xhenrique/.ssh/id_ed25519.pub"))))))))))

(define %arisu-os
  (operating-system
   (locale "en_GB.utf8")
   (timezone "Europe/Lisbon")
   (keyboard-layout (keyboard-layout "us"))
   (host-name "wired")

   (kernel-arguments '("modprobe.blacklist=nouveau"))
   (kernel linux)
   (initrd microcode-initrd)
   (firmware (list linux-firmware))

   (packages %base-packages)

   (users (cons* (user-account
                  (name "0xhenrique")
                  (comment "0xhenrique")
                  (group "users")
                  (home-directory "/home/0xhenrique")
                  (supplementary-groups '("wheel" "netdev" "audio" "video")))
                 (user-account
                  (name "lwyz")
                  (comment "lwyz")
                  (group "users")
                  (home-directory "/home/lwyz"))
                 %base-user-accounts))

   (services
    (append
     (list (service xfce-desktop-service-type)
           (service sddm-service-type
                    (sddm-configuration
                     (remember-last-session? #f)
                     (sessions-directory "")
                     (xorg-configuration
                      (xorg-configuration
                       (keyboard-layout keyboard-layout)
                       (drivers '("nvidia"))))))
           (service openssh-service-type)
           ;; 64-bit childhurd: ssh -p 10022 root@localhost
           (service hurd-vm-service-type
                    (hurd-vm-configuration
                     (os %childhurd-os)
                     (type 'hurd64-qcow2)
                     (disk-size (* 20 (expt 2 30)))   ;20 GiB
                     (memory-size 4096)))
           ;; 32-bit childhurd: ssh -p 11022 root@localhost
           (service hurd-vm-service-type
                    (hurd-vm-configuration
                     (os %childhurd-os)
                     (id 1)
                     (secret-root "/etc/childhurd1")
                     (disk-size (* 20 (expt 2 30)))   ;20 GiB
                     (memory-size 2048)))
           (service cups-service-type)
           (simple-service 'load-nvidia-drm activation-service-type
                           #~(system* #$(file-append kmod "/bin/modprobe")
                                      "nvidia-drm"))
           (extra-special-file "/lib64/ld-linux-x86-64.so.2"
                               (file-append glibc "/lib/ld-linux-x86-64.so.2"))
           (service samba-service-type
                    (samba-configuration
                     (enable-smbd? #t)
                     (config-file
                      (plain-file "smb.conf" "
[global]
map to guest = Bad User
logging = syslog@1
server string = hack me
workgroup = WORKGROUP

[hdd1]
comment = Primary Drive
browsable = yes
path = /public/hdd1
read only = no
guest ok = yes
create mask = 0644
directory mask = 0755
")))))
     (modify-services %desktop-services
                      (delete gdm-service-type)
                      (guix-service-type config =>
                                         (guix-configuration
                                          (inherit config)
                                          (substitute-urls
                                           (append (list "https://substitutes.nonguix.org")
                                                   %default-substitute-urls))
                                          (authorized-keys
                                           (append (list (local-file "/etc/nonguix.pub"))
                                                   %default-authorized-guix-keys)))))))

   (bootloader (bootloader-configuration
                (bootloader grub-efi-bootloader)
                (targets (list "/boot/efi"))
                (keyboard-layout keyboard-layout)))

   (swap-devices (list (swap-space
                        (target (uuid
                                 "4d2f5f05-9ff6-4e91-80dc-b93e2e9f37df")))))

   (file-systems (cons* (file-system
                         (mount-point "/boot/efi")
                         (device (uuid "2189-F3A9" 'fat32))
                         (type "vfat"))

                        (file-system
                         (mount-point "/")
                         (device (uuid "5c883923-e68e-493d-9073-8061095025a7" 'ext4))
                         (type "ext4"))

                        (file-system
                         (mount-point "/public/hdd1")
                         (device (uuid "bf91bd86-c9ea-4675-95a8-cc172afdec29" 'ext4))
                         (type "ext4")
                         (flags '(no-atime))
                         (needed-for-boot? #f)
                         (skip-check-if-clean? #t)
                         (create-mount-point? #t))
                        %base-file-systems))))

(define %nvidia-os
  ((nonguix-transformation-nvidia
    #:driver nvda-595
    #:open-source-kernel-module? #t
    #:configure-xorg? sddm-service-type)
   %arisu-os))

(operating-system
 (inherit %nvidia-os)
 (transformation
  (let ((transform (operating-system-transformation %nvidia-os)))
    (lambda (obj)
      (if (operating-system? obj)
          obj
          (transform obj))))))
