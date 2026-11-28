# 1. Switch md125 and md126 from read-only to read-write
sudo mdadm --readwrite /dev/md125
sudo mdadm --readwrite /dev/md126
cat /proc/mdstat

# 2. Now repair lv_backups_old and lv_backups cleanly
sudo fsck.ext4 -y /dev/vg_main/lv_backups_old
sudo xfs_repair -L /dev/vg_main/lv_backups
