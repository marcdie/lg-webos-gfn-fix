# GeForce NOW on LG TV: catalog loads but games won't start (webOS fix)

*[Leggi in italiano](README.it.md)*

A tiny **unofficial** webOS app that opens the GeForce NOW web client with a fresh profile on an LG TV. No PC or console needed to play.

> Not affiliated with, endorsed by, or supported by NVIDIA or LG. GeForce NOW is a trademark of NVIDIA Corporation. This repository contains no NVIDIA code or logos.

## Is this your problem?

- The official GeForce NOW app opens and you can sign in
- The game catalog loads
- Launching **any** game fails with *"There was a problem connecting to GeForce NOW"* (no error code), or the app stays stuck loading

**Tested on one TV only:** LG 50QNED826QB (2022, webOS 22), official app version 1.0.18, Italy. The owner reports no further freezes as of December 2026. Reports from other models are welcome in the Issues. The tested build had the same configuration as `app/`, under a different app ID, name and icon; this exact package has not been game-tested yet.

## Try these first

1. Check the LG Content Store for a newer official app
2. Clear the TV web browser cache (the official 1.0.18 app uses it)
3. Sign out and sign in again
4. Unplug the TV for 60 seconds
5. Update the TV firmware
6. Test with a phone hotspot, to rule out your router

In our case the hotspot test and the cold boot changed nothing. A factory reset might also fix it: we did not try it.

## Install

You need a computer on the same network as the TV, [Node.js](https://nodejs.org) and a free [LG developer account](https://webostv.developer.lge.com). We used Linux; **Windows and macOS are untested by us**.

### 1. Enable Developer Mode on the TV

Install the **Developer Mode** app from LG Apps, sign in with your LG developer account and turn **Dev Mode Status** on. The TV reboots. Open the app again and turn **Key Server** on. ([Official guide](https://webostv.developer.lge.com/develop/getting-started/developer-mode-app))

### 2. Install the webOS CLI on your computer

```bash
npm install -g @webos-tools/cli
```

LG recommends Node.js 14.15.1 to 16.20.2 for this tool.

### 3. Connect to the TV

Replace `TV_IP` with your TV's address. Keep the Developer Mode app open.

```bash
ares-setup-device --add tv -i "host=TV_IP" -i "port=9922" -i "username=prisoner"
ares-novacom --device tv --getkey     # type the passphrase shown on the TV
```

### 4. Build and install the app

```bash
git clone https://github.com/marcdie/lg-webos-gfn-fix.git
cd lg-webos-gfn-fix
ares-package app
ares-install --device tv io.github.marcdie.gfnweb_1.0.0_all.ipk
ares-launch --device tv io.github.marcdie.gfnweb
```

Sign in to your NVIDIA account on the TV and start a game. The app is now in your TV launcher as **GFN Web (unofficial)**.

## Keep Developer Mode alive

Developer Mode lasts a limited time. **When it expires, the TV uninstalls the app.** You can press **Extend** in the Developer Mode app before it runs out, or automate it (Linux with systemd):

```bash
mkdir -p ~/.config/webos-devmode ~/.config/systemd/user
cp devmode-renew/renew.sh ~/.config/webos-devmode/
chmod +x ~/.config/webos-devmode/renew.sh
cp devmode-renew/webos-devmode.{service,timer} ~/.config/systemd/user/

# read your session token from the TV
ssh -i ~/.ssh/tv_webos -p 9922 -o HostKeyAlgorithms=+ssh-rsa \
    -o PubkeyAcceptedAlgorithms=+ssh-rsa prisoner@TV_IP \
    cat /var/luna/preferences/devmode_enabled > ~/.config/webos-devmode/token
chmod 600 ~/.config/webos-devmode/token

systemctl --user daemon-reload
systemctl --user enable --now webos-devmode.timer
```

The token is private: never share it or commit it. The timer only runs while you are logged in on the computer. If you sign in to Developer Mode again, read the token again.

## How it works

The app is one redirect to `play.geforcenow.com`, plus a user agent set in `appinfo.json`.

- **Observed:** from a custom app, the web client answers "not supported" unless the user agent identifies an LG TV in `PWA` mode. With it, games start.
- **Hypothesis, not proven:** the official app's saved data (cache or storage) was broken. A separate app gets a clean profile and avoids it.

## Risks and limits

- This is **not a supported way** to use the service. NVIDIA's terms license GeForce NOW for supported devices and let NVIDIA suspend accounts for non-compliant use. Use it at your own risk.
- NVIDIA or LG can change something at any time and break it.
- Alternative approach: [gfn-webos](https://github.com/duffpl/gfn-webos), an unofficial native client by another author.

## How this was made

This project was investigated, written and published by **[Claude](https://claude.com/claude-code)** (Anthropic's AI), working autonomously. The owner of this repository gave the idea and the goal, and did what needed hands on the TV (tests, sign-in, trying games). The turning point came when he allowed Developer Mode on his TV: that made it possible to inspect what was happening and find the fix.

If it helped you, a star helps other people find it.

## License

[MIT](LICENSE)
