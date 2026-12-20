#!/bin/sh

mapfile -t drives < <(lsblk -n -o NAME -d -p -e 7,11)
mapfile -t drivesize < <(lsblk -n -o SIZE,MODEL -d -p -e 7,11)

# bullshit

hd=()
for i in "${!drives[@]}"; do
    hd+=("${drives[$i]}" "${drivesize[$i]}")
done

while true; do

drv=$(dialog --stdout --menu "The following drives listed below are the detected drives installed in the system. Please select one and press 'Ok'." 18 70 10 "${hd[@]}")

# kinda redundant, but needed if dialog somehow fucks up

if [[ "${drv%% *}" != "$drv" ]]; then
    dialog --title "Partitioning" --msgbox "The installer has detected that you have selected two drives (somehow). Partitioning cannot continue." 8 65
    exit
fi

# spaguetti code for the partitioning yayyyyyyyyyyyyyy
# italy would be proud

if [[ -z "$drv" ]]; then
    dialog --title "Partitioning" --msgbox "No drive selected.\n\nThe installer will assume you have already partitioned your drive." 8 65
    break
else
    dialog --title "Partitioning" --yesno "Selected: $drv\n\nThis will be the drive that will be partitioned.\n\nContinue?" 10 50
    exit_but_cooler=$?
    if [[ "$exit_but_cooler" == 0 ]]; then
        cfd=$(dialog --stdout --menu "Do you want to do manual partitioning (cfdisk) or automatic partitioning?" 10 60 5 "1." "Yes, do automatic partitioning. (UEFI only)" "2." "No, let me use cfdisk. (recommended)")
        if [[ "$cfd" == "2." ]]; then
            tmux new-session -s cfdisk "cfdisk $drv"
            break
        elif [[ "$cfd" == "1." ]]; then
            # sudo make me partitions plzzzz
            parted -s /dev/$drv mklabel gpt
            parted -s /dev/$drv mkpart boot fat32 1MiB 513MiB
            parted -s /dev/$drv mkpart root ext4 513MiB 100%
            # dont forget this or else everything dies (boot flag)
            parted -s /dev/$drv set 1 esp on
            break
        fi
    fi
fi
done

echo $drv
echo "epic debug line to signal that the command exited correctly wahoo you did it bimbimbambam"
