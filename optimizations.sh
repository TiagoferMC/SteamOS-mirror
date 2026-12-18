#!/usr/bin/env bash

# Source: https://medium.com/@a.b.t./here-are-some-possibly-useful-tweaks-for-steamos-on-the-steam-deck-fcb6b571b577#ad14

# CPU Performance Governor
cat << EOF | sudo tee /etc/systemd/system/cpu_performance.service
[Unit]
Description=CPU performance governor
[Service]
Type=oneshot
ExecStart=/usr/bin/cpupower frequency-set -g performance
[Install]
WantedBy=multi-user.target
EOF
sudo systemctl daemon-reload
sudo systemctl enable cpu_performance.service

# MGLRU
cat << EOF | sudo tee /etc/tmpfiles.d/mglru.conf
w /sys/kernel/mm/lru_gen/enabled - - - - 7
w /sys/kernel/mm/lru_gen/min_ttl_ms - - - - 0
EOF

# Watchdog
sudo sed -i 's/\bGRUB_CMDLINE_LINUX_DEFAULT="\b/&nowatchdog nmi_watchdog=0 /' \
         /etc/default/grub
sudo grub-mkconfig -o /boot/efi/EFI/steamos/grub.cfg

# Memlock
cat << EOF | sudo tee /etc/security/limits.d/memlock.conf
* hard memlock 2147484
* soft memlock 2147484
EOF

# I/O Scheduler
# cat << EOF | sudo tee /etc/udev/rules.d/64-ioschedulers.rules
# ACTION=="add|change", KERNEL=="nvme[0-9]*", ATTR{queue/scheduler}="kyber"
# ACTION=="add|change", KERNEL=="sd[a-z]|mmcblk[0-9]*", \
# ATTR{queue/rotational}=="0", ATTR{queue/scheduler}="kyber"
# EOF

# File Access Times
sudo sed -i -e '/home/s/\bdefaults\b/&,noatime/' /etc/fstab

# CPU Security Flaw Mitigations (SECURITY RISK!)
# sudo sed -i 's/\bGRUB_CMDLINE_LINUX_DEFAULT="\b/&mitigations=off /' \
#          /etc/default/grub
# sudo grub-mkconfig -o /boot/efi/EFI/steamos/grub.cfg


###### Undo Commands ######

# CPU Performance Governor
# sudo systemctl disable cpu_performance.service

# MGLRU
# sudo rm /etc/tmpfiles.d/mglru.conf

# Watchdog
# sudo sed -i -e 's/nowatchdog nmi_watchdog=0 //' /etc/default/grub
# sudo grub-mkconfig -o /boot/efi/EFI/steamos/grub.cfg

# Memlock
# sudo rm /etc/security/limits.d/memlock.conf

# I/O Scheduler
# sudo rm /etc/udev/rules.d/64-ioschedulers.rules

# File Access Times
# sudo sed -i -e 's/,noatime//' /etc/fstab

# CPU Security Flaw Mitigations
# sudo sed -i -e 's/mitigations=off nowatchdog nmi_watchdog=0 //' \
#          /etc/default/grub
# sudo grub-mkconfig -o /boot/efi/EFI/steamos/grub.cfg

