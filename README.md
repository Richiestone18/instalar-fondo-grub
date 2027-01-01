# instalar-fondo-grub

Pone la imagen `deskset` como fondo a **pantalla completa** del menu de GRUB
(tema gfxmenu, sin bandas negras). La imagen va embebida en base64 dentro del
propio script, asi que no hay que pasar ninguna ruta; el script detecta solo la
resolucion del monitor. Probado en Debian 13 (trixie).

Funciona en Debian/Ubuntu/Mint y familia (GRUB 2, `/boot/grub` o `/boot/grub2`).
Necesita `grub-mkfont`, ImageMagick y `python3`; si faltan, los instala con
`apt-get`.

## Que hace

- Genera el tema `deskset` en `/boot/grub/themes/deskset` (fuente `.pf2` con
  `grub-mkfont` y `bg.png` a la resolucion del monitor).
- Escribe `GRUB_THEME`, `GRUB_GFXMODE` en `/etc/default/grub` y regenera
  `grub.cfg` con `update-grub`.
- Antes de tocar nada guarda un respaldo en
  `/boot/grub/themes/deskset-respaldos/<fecha>/` (`default-grub.bak` y
  `grub.cfg.bak`).
- Si aun no lo tienes, primero se instala como comando en
  `/usr/local/sbin/instalar-fondo-grub` (opcional, ver abajo).

## Como usar estos comandos

- Cada bloque es un comando completo: se copia y se pega tal cual.
- Corre el script como `sudo` (te lo recuerda; si ya eres root, aplica directo).
- Si no hay `curl`, cambia `curl -fsSL` por `wget -qO-` en el mismo comando.
- Por SSH, si `sudo` te pide contrasena, entra con `ssh -t usuario@equipo`.
- El script **no tiene `--probar` ni `--si`**: aplica en cuanto lo corres y pide
  confirmacion solo si hay terminal interactiva. Para deshacerlo usa
  `--restaurar`.
- Funciona igual desde archivo (`bash instalar-fondo-grub.sh`) que por tuberia
  (`curl ... | sudo bash -s --`): si detecta que no puede releer el script desde
  la entrada, baja una copia completa del repo a un temporal y se re-ejecuta desde
  archivo (asi puede leer la imagen embebida y la ayuda). Necesita `curl` o `wget`.

## Aplicar el fondo (resolucion automatica)

Detecta el monitor (xrandr en sesion grafica; `/sys/class/drm` en TTY) y deja
la imagen a pantalla completa con el ajuste `estirar` (defecto).

```bash
curl -fsSL https://raw.githubusercontent.com/Richiestone18/instalar-fondo-grub/main/instalar-fondo-grub.sh | sudo bash -s --
```

## Fijar la resolucion a mano

Util cuando GRUB elige una resolucion distinta a la del escritorio o en un
equipo con dos monitores.

```bash
curl -fsSL https://raw.githubusercontent.com/Richiestone18/instalar-fondo-grub/main/instalar-fondo-grub.sh | sudo bash -s -- --res 1920x1080
```

## Cambiar el ajuste de la imagen

`estirar` (defecto), `recortar` (llena y corta lo que sobra) o `bordes`
(deja franjas del color `#0e1011`).

```bash
curl -fsSL https://raw.githubusercontent.com/Richiestone18/instalar-fondo-grub/main/instalar-fondo-grub.sh | sudo bash -s -- --ajuste recortar
```

## Combinar resolucion y ajuste

```bash
curl -fsSL https://raw.githubusercontent.com/Richiestone18/instalar-fondo-grub/main/instalar-fondo-grub.sh | sudo bash -s -- --res 2560x1080 --ajuste bordes
```

## Usar una imagen propia en lugar de la embebida

Solo funciona con el script en disco (`sudo bash instalar-fondo-grub.sh`); la
ruta de la imagen va como ultimo argumento.

```bash
sudo bash instalar-fondo-grub.sh /ruta/a/mi-fondo.jpg --res 1920x1080
```

## Deshacer (restaurar el menu de antes)

Regresa el `default-grub.bak` mas reciente a `/etc/default/grub` y corre
`update-grub`.

```bash
curl -fsSL https://raw.githubusercontent.com/Richiestone18/instalar-fondo-grub/main/instalar-fondo-grub.sh | sudo bash -s -- --restaurar
```

## Ver la ayuda del script

```bash
curl -fsSL https://raw.githubusercontent.com/Richiestone18/instalar-fondo-grub/main/instalar-fondo-grub.sh | bash -s -- --help
```

## Instalar como comando

Deja el script en `/usr/local/sbin/instalar-fondo-grub` (sin aplicarlo todavia).

```bash
curl -fsSL https://raw.githubusercontent.com/Richiestone18/instalar-fondo-grub/main/install-instalar-fondo-grub.sh | sudo bash
```

Ya instalado, estos son los comandos:

```bash
sudo instalar-fondo-grub
```

```bash
sudo instalar-fondo-grub --res 1920x1080 --ajuste recortar
```

```bash
sudo instalar-fondo-grub --restaurar
```

## Notas

- Reinicia la computadora para verlo en el arranque real.
- Si `GRUB_TIMEOUT=0` (o `GRUB_TIMEOUT_STYLE=hidden`), el menu no aparece al
  arrancar; el script te avisa. Pon `GRUB_TIMEOUT=5` en `/etc/default/grub` si
  quieres ver el fondo.
- El tema pone el menu en `left=38%`, `top=11%`, `width=54%`, `height=44%` del
  area de la imagen, con el pie de ayuda abajo al centro.
- Fuentes: usa Lato si esta; si no, Noto, DejaVu, Liberation, Ubuntu o FreeSans,
  o lo que devuelva `fc-match`.
- El respaldo por fecha vive en `/boot/grub/themes/deskset-respaldos/`; si
  corres el script varias veces, `--restaurar` toma el mas reciente.

## Problemas comunes

### `sudo: a terminal is required to read the password`

El script detecto que no eres root y pidio `sudo` por TTY. Corre el comando
dentro de una terminal interactiva, o entra por `ssh -t usuario@equipo`.

### `no encuentro /boot/grub ni /boot/grub2`

GRUB no esta instalado en esa maquina o usa otra ruta. Revisa

```bash
ls -d /boot/grub /boot/grub2 /boot/efi 2>/dev/null
```

### `no encuentro /etc/default/grub`

Es un sistema que no configura GRUB por `/etc/default/grub` (RHEL/Fedora usan
`/etc/sysconfig/grub`; el script tambien lo busca).

### `no pude instalar grub-common` o `imagemagick`

No hay red o repositorios activos. Instalalos a mano y vuelve a correr:

```bash
sudo apt-get update && sudo apt-get install -y grub-common imagemagick python3
```

### `GRUB_TIMEOUT=0 ... el menu no aparece al arrancar`

Edita `/etc/default/grub` y pon `GRUB_TIMEOUT=5` y quita
`GRUB_TIMEOUT_STYLE=hidden`, luego

```bash
sudo update-grub
```

### Quiero ver que hay en el tema

```bash
ls -la /boot/grub/themes/deskset /boot/grub/themes/deskset-respaldos
```

### El fondo no se ve en el arranque real

Revisa que `grub.cfg` apunte al tema:

```bash
grep -E '^set theme=|theme=' /boot/grub/grub.cfg | head
```
