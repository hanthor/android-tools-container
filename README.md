# How to Build and Run the Container:

    Save the files: Save the Containerfile and 99-android.rules in the same directory (e.g., android_adb_container).

    Build the image: Open your terminal, navigate to the directory where you saved the files, and run:
    Bash
```
podman build -t android-adb-fastboot .
```

## Or for Docker:
```
docker build -t android-adb-fastboot .
```
This will build a container image named android-adb-fastboot.

Run the container: This is the crucial part for device access. You need to pass the USB devices from your host to the container.

# Using Podman (recommended for better rootless support and security):
```bash

podman run -it --privileged \
    -v /dev/bus/usb:/dev/bus/usb \
    --mount type=bind,source=/dev/bus/usb,target=/dev/bus/usb \
    --volume /sys/class/android_usb:/sys/class/android_usb \
    android-adb-fastboot
```

    `--privileged`: Grants the container extended privileges, necessary for direct hardware access and udev to function properly within the container. Use with caution.
    `-v /dev/bus/usb:/dev/bus/usb`: Mounts the host's USB bus into the container, allowing the container to see USB devices.
    `--volume /sys/class/android_usb:/sys/class/android_usb`: (Optional, but often helpful) Mounts the Android USB sysfs path, which can sometimes aid in device detection.

# Using Docker:
```bash

docker run -it --privileged \
    -v /dev/bus/usb:/dev/bus/usb \
    android-adb-fastboot
```
**Note**: Docker's --privileged often provides enough access, but if you encounter issues, you might need to add specific --device flags or udev rules on the host.

Explanation of flags:

    `-it`: Runs the container in interactive mode and allocates a pseudo-TTY, so you can interact with the shell.
    `--privileged`: Gives the container all capabilities, and it lifts all the limitations enforced by the device cgroup controller. This is often necessary for direct hardware access like USB. Be aware of the security implications of using --privileged in production environments.
    `-v /dev/bus/usb:/dev/bus/usb`: Mounts the host's USB device directory into the container. This is essential for the container to "see" your connected Android device.

# Inside the Container:

Once inside the container, connect your Android device to your host machine. Make sure USB debugging is enabled on your device.

You should now be able to run adb and fastboot commands:
```bash

adb devices
```

You might see a prompt on your phone to "Allow USB debugging." Accept it.

```bash

    fastboot devices
```

    For fastboot to detect your device, the device usually needs to be in bootloader mode.

### Important Considerations and Troubleshooting:

    Host Udev Rules: Even with udev rules inside the container, sometimes host-level udev rules can interfere or be necessary. Ensure your host system also has appropriate udev rules for Android devices (usually found in /etc/udev/rules.d/51-android.rules or similar). After modifying host udev rules, you typically need to run sudo udevadm control --reload-rules && sudo udevadm trigger and replug your device.
    USB Debugging: Always ensure USB debugging is enabled on your Android device (Developer options -> USB debugging).
    MTP/PTP Mode: When connecting your phone, sometimes it defaults to MTP (Media Transfer Protocol) or PTP (Picture Transfer Protocol). Ensure it's in a mode that allows ADB connection (often just "Charging" or "File Transfer" will allow ADB, but if you have issues, try different modes on your phone).
    Rootless Podman: If you are using Podman rootless, ensure your user has permissions to access /dev/bus/usb. You might need to be part of the plugdev group on your host system.
    Kernel Modules: Ensure your host system has the necessary kernel modules loaded for USB and Android devices (e.g., usb_storage, android_usb).
    Security: The --privileged flag gives the container almost full access to the host. For production or sensitive environments, consider a more fine-grained approach with --device flags or SELinux/AppArmor profiles if you understand the risks. For personal development use, it's generally acceptable.
    SELinux/AppArmor: If you are on a system with SELinux or AppArmor enabled, they might prevent container access to USB devices. You might need to adjust their policies or run the container in an unconfined mode (e.g., docker run --security-opt apparmor=unconfined ...).

This setup should provide a robust environment for interacting with your Android device using ADB and Fastboot within a containerized environment.