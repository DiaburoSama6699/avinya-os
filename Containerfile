FROM ghcr.io/ublue-os/bazzite-deck:stable

COPY assets/avinya_wallpaper.svg /usr/share/wallpapers/Avinya/contents/images/1920x1080.svg
COPY build.sh /tmp/build.sh
RUN chmod +x /tmp/build.sh && /tmp/build.sh && rm -f /tmp/build.sh
