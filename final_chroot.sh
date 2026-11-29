# 1. Back up the old mdadm.conf and write the updated ARRAY lines for md1, md125, and md126
sudo cp /mnt/target/etc/mdadm/mdadm.conf /mnt/target/etc/mdadm/mdadm.conf.bak

sudo sed -i '/^ARRAY /d' /mnt/target/etc/mdadm/mdadm.conf
sudo mdadm --detail --scan | sudo tee -a /mnt/target/etc/mdadm/mdadm.conf

# Verify the updated mdadm.conf
tail -n 10 /mnt/target/etc/mdadm/mdadm.conf

# 2. Mount /boot/efi and bind system pseudo-filesystems for chroot
sudo mkdir -p /mnt/target/boot/efi
sudo mount /dev/sda1 /mnt/target/boot/efi
for dir in /dev /dev/pts /proc /sys /run; do sudo mount --bind $dir /mnt/target$dir; done

# 3. Rebuild initramfs and update GRUB inside your installed Ubuntu
sudo chroot /mnt/target update-initramfs -u -k all
sudo chroot /mnt/target update-grub

# 4. Unmount everything cleanly and reboot
for dir in /run /sys /proc /dev/pts /dev /boot/efi /boot; do sudo umount /mnt/target$dir; done
sudo umount /mnt/target
sync
