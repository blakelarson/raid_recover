# 1. Restore clean mdadm.conf from backup and append the 3 ARRAY lines ONCE
sudo cp /mnt/target/etc/mdadm/mdadm.conf.bak /mnt/target/etc/mdadm/mdadm.conf
sudo sed -i '/^[[:space:]]*ARRAY /d' /mnt/target/etc/mdadm/mdadm.conf
sudo mdadm --detail --scan | sudo tee -a /mnt/target/etc/mdadm/mdadm.conf

# Verify only 3 active ARRAY lines exist
grep -v '^#' /mnt/target/etc/mdadm/mdadm.conf | grep -v '^$'

# 2. Check which distro is installed on /mnt/target and rebuild initramfs + GRUB
cat /mnt/target/etc/os-release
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
