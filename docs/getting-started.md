# How to get started

## Prerequisites

- A Raspberry Pi with **Raspberry Pi OS Lite** installed
- Network access (LAN/Wi‑Fi)
- A display connected to the Pi

## Install
!!! note "Terminal access"
    You’ll need terminal access to the Pi for the steps below — either connect a keyboard for a local terminal, or SSH into the Pi from another machine.


Run the following command to download and install everything automatically:

```sh
curl -sSL https://raw.githubusercontent.com/Daniel-Gia/raspberry-pi-chromium-kiosk/main/setup/install.sh | sudo bash
```

By default the installer looks up the latest release. To install a specific
[release](https://github.com/Daniel-Gia/raspberry-pi-chromium-kiosk/releases),
pass its exact tag, including the leading `v` where present. For example, to
install `v1.1.0`, run this command **instead of** the one above.

```sh
curl -fsSL https://raw.githubusercontent.com/Daniel-Gia/raspberry-pi-chromium-kiosk/main/setup/install.sh | sudo bash -s -- --version v1.1.0
```

The installer uses that release for both the project files and the admin panel
Docker image. If the requested release cannot be found, installation stops.

Admin credentials are created in the browser after installation.

Once the script finishes, reboot.
```sh
sudo reboot
```

## After reboot
- The **kiosk browser** should start automatically.
- The **admin panel** runs via Docker Compose.

## Open the admin panel
From any device on the same network, open:

- `http://<pi-ip>`
- Example: `http://192.168.1.50`

If you don’t know the Pi’s IP address, the kiosk will display a **local page showing the Pi’s IP addresses** at the beginning (before any kiosk URL is configured). Use one of those IPs in the URL above.

## Change the kiosk URL
To change the kiosk URL, open the **admin panel**, log in, and update the URL there.

## Troubleshooting (quick)
- If the admin panel isn’t reachable, ensure the Pi and your device are on the same network.
- If Chromium doesn’t start, verify the kiosk service is enabled and check system logs (`systemctl status kiosk-browser`).
