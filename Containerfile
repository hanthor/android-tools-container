# Use a base image with a recent version of Linux.
# Ubuntu is a good choice as it has good package support for development tools.
FROM ubuntu:latest

# Set environment variables to avoid interactive prompts during installation
ENV DEBIAN_FRONTEND=noninteractive

# Update package lists and install necessary tools:
#   - adb: Android Debug Bridge
#   - fastboot: Tool for flashing Android devices
#   - udev: For managing device permissions (important for recognizing Android devices)
#   - usbutils: Provides 'lsusb' for verifying USB connections
#   - nano: A simple text editor for quick edits (optional, but helpful)
RUN apt-get update && apt-get install -y \
    adb \
    fastboot \
    udev \
    usbutils \
    nano \
    && rm -rf /var/lib/apt/lists/*

# Create a directory for mounting the Android device.
# This is a convention; you can choose another path if you prefer.
RUN mkdir -p /mnt/android

# Configure udev rules for Android devices.
# This allows non-root users within the container to access the device.
# You might need to adjust these rules based on specific device vendor IDs (VIDs)
# and product IDs (PIDs). The example below includes common ones.
# You can find your device's VID/PID using `lsusb` on the host machine.
COPY 99-android.rules /etc/udev/rules.d/

# Add a non-root user for security best practices.
# Using 'root' for day-to-day operations is generally not recommended.
RUN useradd -ms /bin/bash androiduser

# IMPORTANT CHANGE HERE: Add the androiduser to the plugdev group
RUN usermod -aG plugdev androiduser

USER androiduser
WORKDIR /home/androiduser/images

# Set the default command to bash, so you get a shell when you run the container.
CMD ["/bin/bash"]