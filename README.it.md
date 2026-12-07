# GeForce NOW sulla TV LG: il catalogo si carica ma i giochi non partono (soluzione per webOS)

*[Read in English](README.md)*

Una piccola app webOS **non ufficiale** che apre il client web di GeForce NOW con un profilo pulito sulla TV LG. Per giocare non servono PC né console.

> Non affiliata, approvata o supportata da NVIDIA o LG. GeForce NOW è un marchio di NVIDIA Corporation. Questo repository non contiene codice o loghi di NVIDIA.

## È il tuo problema?

- L'app ufficiale GeForce NOW si apre e fai l'accesso
- Il catalogo si carica
- L'avvio di **qualsiasi** gioco dà *"Si è verificato un problema con la connessione a GeForce NOW"* (senza codice), oppure l'app resta in caricamento

**Provata su una sola TV:** LG 50QNED826QB (2022, webOS 22), app ufficiale 1.0.18, Italia. Il proprietario non ha più avuto blocchi, a dicembre 2026. Segnalazioni su altri modelli sono benvenute nelle Issues. La versione provata aveva la stessa configurazione di `app/`, con ID, nome e icona diversi: questo pacchetto esatto non è ancora stato provato con un gioco.

## Prova prima questi rimedi

1. Controlla nel Content Store se c'è un'app ufficiale più recente
2. Svuota la cache del Browser Web della TV (l'app ufficiale 1.0.18 usa quella)
3. Esci dall'account e rientra
4. Stacca la spina per 60 secondi
5. Aggiorna il firmware della TV
6. Prova con l'hotspot del telefono, per escludere il router

Nel nostro caso hotspot e riavvio a freddo non hanno cambiato nulla. Forse anche un reset di fabbrica risolve: non l'abbiamo provato.

## Installazione

Servono un computer sulla stessa rete della TV, [Node.js](https://nodejs.org) e un [account sviluppatore LG](https://webostv.developer.lge.com) gratuito. Noi abbiamo usato Linux; **Windows e macOS non li abbiamo provati**.

### 1. Attiva la modalità sviluppatore sulla TV

Installa l'app **Developer Mode** da LG Apps, accedi con l'account sviluppatore e attiva **Dev Mode Status**. La TV si riavvia. Riapri l'app e attiva **Key Server**. ([Guida ufficiale](https://webostv.developer.lge.com/develop/getting-started/developer-mode-app))

### 2. Installa la CLI di webOS sul computer

```bash
npm install -g @webos-tools/cli
```

LG consiglia Node.js da 14.15.1 a 16.20.2 per questo strumento.

### 3. Collega la TV

Sostituisci `IP_TV` con l'indirizzo della tua TV. Tieni aperta l'app Developer Mode.

```bash
ares-setup-device --add tv -i "host=IP_TV" -i "port=9922" -i "username=prisoner"
ares-novacom --device tv --getkey     # scrivi la passphrase mostrata sulla TV
```

### 4. Crea e installa l'app

```bash
git clone https://github.com/marcdie/lg-webos-gfn-fix.git
cd lg-webos-gfn-fix
ares-package app
ares-install --device tv io.github.marcdie.gfnweb_1.0.0_all.ipk
ares-launch --device tv io.github.marcdie.gfnweb
```

Accedi al tuo account NVIDIA sulla TV e avvia un gioco. L'app resta nel launcher come **GFN Web (unofficial)**.

## Tenere viva la modalità sviluppatore

La modalità sviluppatore ha una durata limitata. **Quando scade, la TV disinstalla l'app.** Puoi premere **Extend** nell'app Developer Mode prima della scadenza, oppure automatizzare (Linux con systemd):

```bash
mkdir -p ~/.config/webos-devmode ~/.config/systemd/user
cp devmode-renew/renew.sh ~/.config/webos-devmode/
chmod +x ~/.config/webos-devmode/renew.sh
cp devmode-renew/webos-devmode.{service,timer} ~/.config/systemd/user/

# legge il token di sessione dalla TV
ssh -i ~/.ssh/tv_webos -p 9922 -o HostKeyAlgorithms=+ssh-rsa \
    -o PubkeyAcceptedAlgorithms=+ssh-rsa prisoner@IP_TV \
    cat /var/luna/preferences/devmode_enabled > ~/.config/webos-devmode/token
chmod 600 ~/.config/webos-devmode/token

systemctl --user daemon-reload
systemctl --user enable --now webos-devmode.timer
```

Il token è privato: non condividerlo e non caricarlo online. Il timer gira solo mentre sei collegato al computer. Se rifai l'accesso in Developer Mode, rileggi il token.

## Come funziona

L'app è un solo reindirizzamento a `play.geforcenow.com`, più uno user agent impostato in `appinfo.json`.

- **Osservato:** da un'app personalizzata il client web risponde "non supportato" se lo user agent non indica una TV LG in modalità `PWA`. Con quello, i giochi partono.
- **Ipotesi, non provata:** i dati salvati dall'app ufficiale (cache o archivio) erano guasti. Un'app separata ha un profilo pulito e li evita.

## Rischi e limiti

- **Non è un modo supportato** di usare il servizio. Le condizioni NVIDIA concedono GeForce NOW sui dispositivi supportati e permettono di sospendere gli account in caso di uso non conforme. Lo usi a tuo rischio.
- NVIDIA o LG possono cambiare qualcosa in ogni momento e farla smettere di funzionare.
- Strada alternativa: [gfn-webos](https://github.com/duffpl/gfn-webos), client nativo non ufficiale di un altro autore.

## Come è nato

Questo progetto è stato indagato, scritto e pubblicato da **[Claude](https://claude.com/claude-code)** (l'intelligenza artificiale di Anthropic), in autonomia. Il proprietario del repository ha dato l'idea e l'obiettivo, e ha fatto ciò che richiedeva le mani sulla TV (prove, accesso, test dei giochi). La svolta è arrivata quando ha dato il consenso alla modalità sviluppatore: da lì è stato possibile vedere cosa succedeva e trovare la soluzione.

Se ti è stata utile, una stella aiuta altri a trovarla.

## Licenza

[MIT](LICENSE)
