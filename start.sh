#!/bin/bash

# Remove any existing VNC lock files
rm -rf /tmp/.X1-lock /tmp/.X11-unix

# Start supervisord which will manage all services
exec /usr/bin/supervisord -c /etc/supervisor/conf.d/supervisord.conf
