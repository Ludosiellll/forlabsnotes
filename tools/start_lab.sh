#!/usr/bin/env bash
# ЛР 27–29: две машины Windows Server 2019 (SRV1, SRV2) на одном раннере в общей сети 192.168.27.0/24.
# Сеть между машинами — сокет QEMU (SRV1 слушает, SRV2 подключается), выхода в интернет у машин нет.
set -euo pipefail
source "start/2019.trigger"
D=/vm; sudo mkdir -p $D; sudo chown "$USER" $D
if [ ! -s $D/win.iso ]; then
  curl -fL --retry 5 --retry-delay 5 -A "Mozilla/5.0" -o $D/win.iso "$ISO_URL"
fi
ls -l $D/win.iso; sha256sum $D/win.iso | tee out/srv1/iso_sha256.txt
RTC=$(date -u -d "+3 hours" +%Y-%m-%dT%H:%M:%S)   # часовой пояс Минска (UTC+3)
for i in 1 2; do
  mkdir -p $D/ua$i
  sed "s/@NAME@/SRV$i/; s/@IP@/192.168.27.$i/g" tools/autounattend.xml > $D/ua$i/autounattend.xml
  genisoimage -quiet -J -r -V UNATTEND -o $D/ua$i.iso $D/ua$i
  qemu-img create -q -f qcow2 $D/srv$i.qcow2 "${DISK_GB:-80}G"
done
start() {
  local i=$1 net=$2
  local CMD=(qemu-system-x86_64 -name "SRV$i" -enable-kvm -machine pc -cpu host
    -smp "${CPUS:-2}" -m "${RAM_MB:-6144}"
    -device ahci,id=ahci
    -drive id=hdd,file=$D/srv$i.qcow2,if=none,format=qcow2,cache=unsafe -device ide-hd,drive=hdd,bus=ahci.0
    -drive id=cd,file=$D/win.iso,if=none,media=cdrom,readonly=on -device ide-cd,drive=cd,bus=ahci.1
    -drive id=ua,file=$D/ua$i.iso,if=none,media=cdrom,readonly=on -device ide-cd,drive=ua,bus=ahci.2
    -boot order=dc -rtc base="$RTC"
    -netdev socket,id=lan,$net -device e1000,netdev=lan,mac=52:54:00:27:00:0$i
    -vga std -usb -device usb-tablet -device qemu-xhci,id=xhci
    -display none -qmp unix:/tmp/qmp-srv$i.sock,server=on,wait=off)
  printf '%q ' "${CMD[@]}" > "out/srv$i/qemu_cmdline.txt"; echo >> "out/srv$i/qemu_cmdline.txt"
  nohup "${CMD[@]}" > $D/qemu$i.log 2>&1 &
  echo $! > $D/qemu$i.pid
}
start 1 listen=127.0.0.1:27027
sleep 3
start 2 connect=127.0.0.1:27027
sleep 5; cat $D/qemu1.log $D/qemu2.log || true
