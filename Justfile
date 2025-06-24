rebuild-run: 
    just build-container run-container

run-container:
    podman run -it --privileged \
          --mount type=bind,source=/dev/bus/usb,target=/dev/bus/usb \
          --volume /sys/class/:/sys/class/ \
          --volume $(pwd)/images:/home/androiduser/images \
          --device /dev/bus/usb/003/027:/dev/bus/usb/003/027 \
          android-adb-fastboot


build-container:
    podman build -t android-adb-fastboot .

