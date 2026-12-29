# 1. Start from a working KDE Plasma + Gamescope gaming base (x86_64)
FROM ghcr.io/ublue-os/bazzite-deck:stable

# 2. Copy our setup script into a temporary folder inside the OS image
COPY build.sh /tmp/build.sh

# 3. Make the script executable, run it, then delete the temporary script
RUN chmod +x /tmp/build.sh && /tmp/build.sh && rm -f /tmp/build.sh

# 4. Verify the final OS image is valid and bootable
RUN bootc container lint
