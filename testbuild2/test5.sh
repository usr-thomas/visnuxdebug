#!/bin/sh

mapfile -t drives < <(lsblk -n -o NAME -d -p -e 7,11)
mapfile -t drivesize < <(lsblk -n -o SIZE,MODEL -d -p -e 7,11)

hd=()
for i in "${!drives[@]}"; do
    hd+=("${drives[$i]}" "${drivesize[$i]}")
done

while true; do
drv=$(dialog --stdout --menu "The following drives listed below are the detected drives installed in the system. Please select one and press 'Ok'." 18 70 10 "${hd[@]}")
exit=$?

if [[ "${drv%% *}" != "$drv" ]]; then
    dialog --title "Partitioning" --msgbox "The installer has detected that you have selected two drives (somehow). Partitioning cannot continue." 8 65
    exit
fi

if [[ -z "$drv" ]]; then
    dialog --title "Partitioning" --msgbox "No drive selected.\n\nThe installer will assume you have already partitioned your drive." 8 65
else
    dialog --title "Partitioning" --yesno "Selected: $drv\n\nThis will be the drive that will be partitioned.\n\nContinue?" 10 50
    exit=$?
        if [[ "$exit" == 0 ]]; then
            tmux new-session -s cfdisk "echo 'cfdisk $drv' && sleep 5"
            break
        fi
fi
done

echo $exit
echo $drv
