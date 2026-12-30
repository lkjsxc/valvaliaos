# Never format an attached drive. Require a separate disk made with desktop/new-work.
for n in $(seq 100); do
    test ! -b /dev/vdb || break
    sleep .05
done
if [ ! -b /dev/vdb ] || [ "$(dd if=/dev/vdb bs=16 count=1 2>/dev/null)" != VVA-PLASMA-WORK1 ]; then
    echo 'valvalia: missing work disk'
    exit 1
fi
/sbin/modprobe ext4
mkdir -p /work
mount -t ext4 -o rw,sync,nosuid,nodev,noatime /dev/vdb /work
test "$(stat -c '%u:%g' /work)" = 1000:1000
echo 'valvalia: work disk mounted at /work'
