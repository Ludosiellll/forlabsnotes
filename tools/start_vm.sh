#!/usr/bin/env bash
# Запуск машины QEMU/KVM на раннере. Параметры — из start/$VM.trigger (ISO_URL, RAM_MB, CPUS, DISK_GB).
set -euo pipefail
source "start/$VM.trigger"
D=/vm; sudo mkdir -p $D; sudo chown "$USER" $D
if [ ! -s $D/win.iso ]; then
  curl -fL --retry 5 --retry-delay 5 -A "Mozilla/5.0" -o $D/win.iso "$ISO_URL"
fi
ls -l $D/win.iso; sha256sum $D/win.iso | tee "out/$VM/iso_sha256.txt"
qemu-img create -f qcow2 $D/disk.qcow2 "${DISK_GB:-160}G"
RTC=$(date -u -d "+3 hours" +%Y-%m-%dT%H:%M:%S)   # часовой пояс Минска (UTC+3)
CMDLINE=(qemu-system-x86_64 -name "WinServer$VM" -enable-kvm -machine pc -cpu host
  -smp "${CPUS:-4}" -m "${RAM_MB:-8192}"
  -device ahci,id=ahci
  -drive id=hdd,file=$D/disk.qcow2,if=none,format=qcow2,cache=unsafe -device ide-hd,drive=hdd,bus=ahci.0
  -drive id=cd,file=$D/win.iso,if=none,media=cdrom,readonly=on -device ide-cd,drive=cd,bus=ahci.1
  -boot order=dc -rtc base="$RTC"
  -nic user,model=e1000,restrict=on
  -vga std -usb -device usb-tablet
  -display none -qmp unix:/tmp/qmp.sock,server=on,wait=off)
printf '%q ' "${CMDLINE[@]}" > "out/$VM/qemu_cmdline.txt"; echo >> "out/$VM/qemu_cmdline.txt"
nohup "${CMDLINE[@]}" > $D/qemu.log 2>&1 &
echo $! > $D/qemu.pid
sleep 3; cat $D/qemu.log || true
