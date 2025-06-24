rebuild-run: 
    just build-container run-container

run-container:
    podman run -it --privileged \
          --mount type=bind,source=/dev/bus/usb,target=/dev/bus/usb \
          --volume /sys/class/:/sys/class/ \
          --device /dev/bus/usb/003/019:/dev/bus/usb/003/019 \
          android-adb-fastboot


build-container:
    podman build -t android-adb-fastboot .

