# 1. Mount root and /boot (note: check whether md126 is partitioned as md126p1 or unpartitioned md126)
sudo mkdir -p /mnt/target
sudo mount /dev/vg_main/lv_root /mnt/target
sudo mount /dev/md126p1 /mnt/target/boot 2>/dev/null || sudo mount /dev/md126 /mnt/target/boot

# 2. Check /etc/fstab, existing mdadm.conf, and EFI/boot UUIDs
cat /mnt/target/etc/fstab
cat /mnt/target/etc/mdadm/mdadm.conf
sudo blkid /dev/sda1 /dev/sdb1 /dev/sdc1 /dev/sdd1 /dev/sde1 /dev/md126*
