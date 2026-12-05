# Tomato64 – Real-time Network Quality & Speedtest Dashboard

A modern, GL.iNet-inspired **Network Quality** and **Multi-Thread Live Speedtest** dashboard integrated directly under **Status → Network Quality** in **Tomato64** (co-created with AI & tested on Tomato64 2026.4).

## Features
* **Overall Network Quality Score (0–100):** Dynamically rated (**Rock Solid**, **Good**, or **Poor**) based on latency, jitter, and packet loss.
* **Response Score Card:** Live tracking for **WAN Gateway Ping**, **Internet Latency** (`1.1.1.1`), and **DNS Lookup** (`google.com`) with 30-segment rolling history bars, hover tooltips (timestamp + exact ms), and **Typical / Worst / Jitter** stats.
* **Reliable Score Card:** Tracks connection **Status** (`Responsive` / `Unstable`) and **Packet Loss (%)** across a persistent 30-sample rolling timeline.
* **Live WAN Rate Card:** Real-time **Download / Upload** throughput (KB/s) from `/sys/class/net/<wan>/statistics` with a live dual-line HTML5 Canvas chart.
* **Multi-Thread Live Speedtest:** Progressive real-time Download (6 threads), Upload (8 threads), and Ping test powered by Cloudflare Edge (`1+ Gbps` capable).
* **Customizable Targets:** Click directly on `1.1.1.1` or `google.com` in the UI to change monitoring targets (saved natively in Tomato64 NVRAM).
* **Light & Dark Theme Support:** Adapts automatically to Tomato64 CSS variables.

---

## Quick Installation

### Step 1: Install the Web UI (One-Line SSH Command)
Run this command on your Tomato64 router via SSH:

```bash
wget -qO- https://githubusercontent.com | sh
```

*(To persist across reboots/firmware upgrades, add the line above to **USB and NAS → USB Support → Run after mounting**).*

### Step 2: Start the Background Collector via Docker (`Administration → Docker`)
Create a new stack in **Administration → Docker** (set **Start: After WAN**), paste the `compose.yaml` below, and click **Deploy / Start**:

```yaml
services:
  network-quality:
    image: alpine:latest
    container_name: tomato-network-quality
    restart: unless-stopped
    network_mode: host
    volumes:
      - /www:/host_www
      - /opt/www:/host_opt_www
    environment:
      - PING_TARGET=1.1.1.1
      - DNS_TARGET=google.com
    command:
      - /bin/sh
      - -c
      - |
        apk add --no-cache iproute2 bind-tools >/dev/null 2>&1
        while true; do
          GW=\[(ip route \vert{} awk '/default/ {print\]3; exit}')
          [ -z "\[GW" ] && GW="127.0.0.1" GW_AVG=\](ping -c 2 -W 1 "\[GW" 2>/dev/null \vert{} awk -F'/' 'END{print (\]5=="" ? 1 : int(\[5+0.5))}')            INET_OUT=\](ping -c 3 -W 1 "\[PING_TARGET" 2>/dev/null) LOSS=\](echo "\[INET_OUT" \vert{} awk -F', ' '/packet loss/ {gsub(/\%.*/,"",\]3); print int(\[3+0)}') [ -z "\]LOSS" ] && LOSS=0
          MIN=\[(echo "\]INET_OUT" | awk -F'/' 'END{print (\[4=="" ? 8 : int(\]4+0.5))}')
          AVG=\[(echo "\]INET_OUT" | awk -F'/' 'END{print (\[5=="" ? 10 : int(\]5+0.5))}')
          MAX=\[(echo "\]INET_OUT" | awk -F'/' 'END{print (\[6=="" ? 12 : int(\]6+0.5))}')
          JITTER=\[((MAX - MIN)) [ \]JITTER -lt 0 ] && JITTER=0

          T_DNS1=\[(date +\%s\%3N 2>/dev/null) nslookup "\]DNS_TARGET" 127.0.0.1 >/dev/null 2>&1
          T_DNS2=\[(date +\%s\%3N 2>/dev/null) DNS_MS=\]((T_DNS2 - T_DNS1))
          [ -z "\[DNS_MS" ] \vert{}\vert{} [ \]DNS_MS -le 0 ] && DNS_MS=4

          WAN_IF=\[(ip route \vert{} awk '/default/ {print\]5; exit}')
          RX=\[(cat /sys/class/net/"\]WAN_IF"/statistics/rx_bytes 2>/dev/null || echo 0)
          TX=\[(cat /sys/class/net/"\]WAN_IF"/statistics/tx_bytes 2>/dev/null || echo 0)

          RESP_SCORE=\[((100 - AVG/3 - JITTER/2)) [\]RESP_SCORE -gt 100 ] && RESP_SCORE=100
          [ \[RESP_SCORE -lt 0 ] && RESP_SCORE=0 REL_SCORE=\]((100 - LOSS * 2))
          [ \[REL_SCORE -lt 0 ] && REL_SCORE=0 TOTAL_SCORE=\](( (RESP_SCORE + REL_SCORE) / 2 ))

          JS_DATA="window.NQ_DATA = {\"score\":\[TOTAL_SCORE,\"resp_score\":\]RESP_SCORE,\"rel_score\":\[REL_SCORE,\"gw_ms\":\]GW_AVG,\"inet_ms\":\[AVG,\"dns_ms\":\]DNS_MS,\"typical\":\[MIN,\"worst\":\]MAX,\"jitter\":\[JITTER,\"loss\":\]LOSS,\"rx\":\[RX,\"tx\":\]TX,\"ping_target\":\"\[PING_TARGET\",\"dns_target\":\"\]DNS_TARGET\"};"
          echo "\[JS_DATA" > /host_www/nq_data.js [ -d /host_opt_www ] && echo "\]JS_DATA" > /host_opt_www/nq_data.js
          sleep 3
        done
```

Hard-refresh (`Ctrl + Shift + R`) the Tomato64 web UI and open **Status → Network Quality**.
