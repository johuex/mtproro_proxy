#!/bin/bash
set -e

: '
ENV
    INT_PORT -> API for getting stat
    EXT_PORT -> PORT for TG Clients
    UPDATE_INTERVAL -> interval for updating config (in seconds)
'

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"
}

start_proxy() {
    log "External port: $EXT_PORT"
    log "Internal port: $INT_PORT"
    
    ./mtproto-proxy \
        -u nobody \
        -p $INT_PORT \
        -H $EXT_PORT \
        $(cat $SECRET_FILE | tr ',' '\n' | sed 's/^/-S /' | tr '\n' ' ') \
        --aes-pwd proxy-secret proxy-multi.conf \
        -M 1 \
        -T 10 \
        -W 65536
}

update_config() {
    log "Updating proxy configuration..."
    curl -s https://core.telegram.org/getProxySecret -o /proxy-secret
    curl -s https://core.telegram.org/getProxyConfig -o /proxy-multi.conf
    chmod 644 /proxy-secret /proxy-multi.conf

    log "Configuration updated"
}

export INT_PORT=${INT_PORT:-8888}
export EXT_PORT=${EXT_PORT:-443}
SECRET_FILE="/etc/secrets/client_secret"
UPDATE_INTERVAL=${UPDATE_INTERVAL:-86400}

# Основной цикл
while true; do
    log "Starting MTProxy"
    
    update_config
    start_proxy &
    PROXY_PID=$!
    sleep $UPDATE_INTERVAL &
    SLEEP_PID=$!
    
    wait -n $PROXY_PID $SLEEP_PID
    
    if kill -0 $PROXY_PID 2>/dev/null; then
        # proxy work, timer is done
        log "Daily restart triggered"
        kill $PROXY_PID
        wait $PROXY_PID 2>/dev/null || true
    else
        # proxy finished by itself, hmm...
        log "Proxy process ended unexpectedly, restarting..."
    fi
done