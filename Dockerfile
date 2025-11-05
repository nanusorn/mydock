FROM ubuntu:24.04

# Set environment variables
ENV DEBIAN_FRONTEND=noninteractive \
    VNC_PORT=5901 \
    NO_VNC_PORT=6901 \
    DISPLAY=:1 \
    VNC_COL_DEPTH=24 \
    VNC_RESOLUTION=1280x720 \
    VNC_PW=password1234 \
    USER=scraper \
    HOME=/home/scraper

# Install dependencies
RUN apt-get update && apt-get install -y \
    wget \
    curl \
    supervisor \
    net-tools \
    xfce4 \
    xfce4-terminal \
    dbus-x11 \
    x11vnc \
    xvfb \
    tigervnc-standalone-server \
    tigervnc-common \
    novnc \
    python3 \
    python3-numpy \
    fonts-liberation \
    libappindicator3-1 \
    libasound2t64 \
    libatk-bridge2.0-0 \
    libatk1.0-0 \
    libcups2t64 \
    libdbus-1-3 \
    libdrm2 \
    libgbm1 \
    libgtk-3-0 \
    libnspr4 \
    libnss3 \
    libxcomposite1 \
    libxdamage1 \
    libxfixes3 \
    libxkbcommon0 \
    libxrandr2 \
    xdg-utils \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Install Google Chrome
RUN wget -q -O /tmp/google-chrome-stable_current_amd64.deb https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb \
    && apt-get update \
    && apt-get install -y /tmp/google-chrome-stable_current_amd64.deb \
    && rm /tmp/google-chrome-stable_current_amd64.deb \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Create user 'scraper' with password 'password1234'
RUN useradd -m -s /bin/bash -G sudo ${USER} \
    && echo "${USER}:${VNC_PW}" | chpasswd

# Create necessary directories
RUN mkdir -p ${HOME}/.vnc ${HOME}/.config/chrome

# Set VNC password
RUN echo "${VNC_PW}" | vncpasswd -f > ${HOME}/.vnc/passwd \
    && chmod 600 ${HOME}/.vnc/passwd

# Create VNC startup script
RUN echo '#!/bin/bash' > ${HOME}/.vnc/xstartup \
    && echo 'unset SESSION_MANAGER' >> ${HOME}/.vnc/xstartup \
    && echo 'unset DBUS_SESSION_BUS_ADDRESS' >> ${HOME}/.vnc/xstartup \
    && echo 'exec startxfce4' >> ${HOME}/.vnc/xstartup \
    && chmod +x ${HOME}/.vnc/xstartup

# Create supervisord configuration
RUN mkdir -p /etc/supervisor/conf.d
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf

# Create startup script
COPY start.sh /start.sh
RUN chmod +x /start.sh

# Set ownership
RUN chown -R ${USER}:${USER} ${HOME}

# Expose ports
# 5901: VNC
# 6901: noVNC
# 9223: Chrome remote debugging (forwarded from internal 9222)
EXPOSE ${VNC_PORT} ${NO_VNC_PORT} 9223

USER ${USER}
WORKDIR ${HOME}

CMD ["/start.sh"]
