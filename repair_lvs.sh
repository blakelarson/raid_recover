# Repair all 8 ext4 Logical Volumes in-place
for lv in lv_documents lv_pictures lv_home lv_music lv_videos lv_root lv_logs lv_backups_old; do
    echo "=== Checking ${lv} ==="
    sudo fsck.ext4 -y /dev/vg_main/${lv}
done

# Repair XFS lv_backups in-place
sudo xfs_repair -L /dev/vg_main/lv_backups
