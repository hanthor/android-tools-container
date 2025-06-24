# Android Tools Container
This allows for mounting Android phones and running `fastboot` and `adb` against them.

I got this working for my Pixel 3 but we will need a more complete list:

# TODO:

- [] Make a complete udev rule list
- [x] Make a script to detect the android device bus/ address to put in the podman run command


Right now you need to run `lsusb` and change the `--device` parameter to match the output

For example:

```
lsusb

Bus 003 Device 030: ID 18d1:4ee1 Google Inc. Nexus/Pixel Device (MTP)

```

So I would cahnge the podman run command to use `--device /dev/bus/usb/003/030`


```
    podman run -it --privileged \
          --mount type=bind,source=/dev/bus/usb,target=/dev/bus/usb \
          --volume /sys/class/:/sys/class/ \
          --volume $(pwd)/images:/home/androiduser/images \
          --device /dev/bus/usb/003/030:/dev/bus/usb/003/030 \
          android-adb-fastboot
```

from here you can use adm and fastboot as normal. put any thing you want to flash in the images directory and it will be there mounted.