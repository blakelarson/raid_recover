# 1. Unlock the 4 partitions for writing
sudo blockdev --setrw /dev/sda4 /dev/sde4 /dev/sdb5 /dev/sdd5

# 2. Stop any stale array if udev auto-grabbed a member when the overlay was removed
sudo mdadm --stop /dev/md1 2>/dev/null || true
sudo mdadm --stop /dev/md127 2>/dev/null || true

# 3. Write the clean 4KB RAID5 superblock (does NOT overwrite data at 129MB+ or resync parity)
sudo mdadm --create /dev/md1 \
    --level=5 \
    --raid-devices=4 \
    --layout=left-symmetric \
    --chunk=64 \
    --data-offset=264192s \
    --assume-clean \
    /dev/sda4 /dev/sde4 /dev/sdb5 /dev/sdd5

# 4. Verify md1 shows [4/4] [UUUU] and resync is NOT running
cat /proc/mdstat
