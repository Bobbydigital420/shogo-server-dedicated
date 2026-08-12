FROM debian:bookworm-slim

# Prevent interactive prompts during image building
ENV DEBIAN_FRONTEND=noninteractive

# Install 32-bit architecture and only the bare minimum graphical/network translation tools
RUN dpkg --add-architecture i386 && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
    wine \
    wine32 \
    xvfb \
    fluxbox \
    x11vnc \
    novnc \
    websockify \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Set up the working application directories
WORKDIR /shogo
RUN mkdir -p /shogo/game

# Copy our automated entrypoint script into the image
COPY entrypoint.sh /shogo/entrypoint.sh

# Declare the environment variable for Unraid argument appending
ENV SERVER_ARGS=""

# Expose ports: 1234 (Shogo Game), 8080 (Web-based VNC Panel)
EXPOSE 1234/tcp \
       1234/udp \
       8080/tcp

# Use our script as the definitive container entrypoint
ENTRYPOINT ["/shogo/entrypoint.sh"]
