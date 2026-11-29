# 1. Mount lv_root, /boot, and /boot/efi onto /mnt/target
sudo mkdir -p /mnt/target
sudo mount /dev/vg_main/lv_root /mnt/target
sudo mount /dev/md126p1 /mnt/target/boot
sudo mount /dev/sda1 /mnt/target/boot/efi

# 2. Clean up duplicate ARRAY lines in /mnt/target/etc/mdadm/mdadm.conf
sudo sed -i '/^[[:space:]]*ARRAY /d' /mnt/target/etc/mdadm/mdadm.conf
sudo mdadm --detail --scan | sudo tee -a /mnt/target/etc/mdadm/mdadm.conf

echo "=== Active lines in mdadm.conf ==="
grep -v '^#' /mnt/target/etc/mdadm/mdadm.conf | grep -v '^$'

# 3. Bind system directories and rebuild initramfs + GRUB
for dir in /dev /dev/pts /proc /sys /run; do sudo mount --bind $dir /mnt/target$dir; done

sudo chroot /mnt/target /usr/bin/env PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin bash -c '
if command -v update-initramfs >/dev/null 2>&1; then
    update-initramfs -u -k all
elif command -v mkinitcpio >/dev/null 2>&1; then
    mkinitcpio -P
elif command -v dracut >/dev/null 2>&1; then
    dracut --regenerate-all --force
fi

if command -v update-grub >/dev/null 2>&1; then
    update-grub
elif command -v grub-mkconfig >/dev/null 2>&1; then
    grub-mkconfig -o /boot/grub/grub.cfg
fi
'

# 4. Unmount everything cleanly
for dir in /run /sys /proc /dev/pts /dev /boot/efi /boot; do sudo umount /mnt/target$dir; done
sudo umount /mnt/target
sync
