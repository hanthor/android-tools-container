rebuild-run: 
    just build-container run-container

run-container:
    #!/bin/env bash
    set -euo pipefail

    # Let the user select a USB device from the list
    DEVICE_INFO=$(lsusb | gum choose --header "Select a device to connect to")

    # Exit if no device was selected (e.g., user pressed Esc)
    if [ -z "$DEVICE_INFO" ]; then
        echo "No device selected. Exiting."
        exit 1
    fi

    # Parse the bus and device numbers from the selected line.
    # Example lsusb line: "Bus 003 Device 030: ID 18d1:4ee1 Google Inc. ..."
    BUS=$(echo "$DEVICE_INFO" | awk '{print $2}')
    DEVICE=$(echo "$DEVICE_INFO" | awk '{print $4}' | tr -d ':')

    DEVICE_PATH="/dev/bus/usb/$BUS/$DEVICE"

    echo "Attempting to connect to device at: $DEVICE_PATH"

    # Run the container with the selected device mounted.
    podman run -it --rm --privileged \
          --mount type=bind,source=/dev/bus/usb,target=/dev/bus/usb \
          --volume /sys/class/:/sys/class/ \
          --volume "$(pwd)/images:/home/androiduser/images" \
          --device "$DEVICE_PATH":"$DEVICE_PATH" \
          android-adb-fastboot:latest


build-container:
    podman build -t android-adb-fastboot:latest .
