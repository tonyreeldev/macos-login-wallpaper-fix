# Arreglo del fondo en el inicio de sesión de macOS

[English](README.md)

Al reiniciar, la pantalla de inicio de sesión muestra el fondo por defecto de macOS en vez del tuyo, aunque el escritorio esté bien.

**Estado:** diagnosticado en una Mac (macOS Tahoe 26.7.5, hackintosh AMD, FileVault apagado). Confirmado ahí tras reiniciar.

## Causa que corrige

Da igual en qué carpeta esté tu imagen original. macOS guarda una copia de tu fondo en `/var/db/Wallpapers/<UUID del usuario>/Wallpaper.png`. La pantalla de inicio funciona con la cuenta `_securityagent`. Si solo `root` puede leer esa carpeta, se usa el fondo por defecto. No se sabe por qué la carpeta queda así.

## Uso

```sh
sudo sh login-wallpaper-fix.sh check   # diagnostica, no cambia nada
sudo sh login-wallpaper-fix.sh apply   # después, reinicia
sudo sh login-wallpaper-fix.sh undo    # quita el permiso
```

`apply` no hace nada si `check` no indica `BLOCKED`. Si indica `OK`, tu problema tiene otra causa.

## Qué cambia

Añade una ACL de solo lectura para `_securityagent` en esa carpeta. El dueño y los permisos normales no cambian, y las demás cuentas siguen sin poder leerla. `apply` y `undo` quitan cualquier ACL que `_securityagent` ya tuviera ahí.

## Límites

- El permiso se mantiene al cambiar de fondo (probado una vez): la copia nueva lo hereda. Tras una actualización de macOS está sin probar; usa `check` si vuelve el fondo por defecto.
- Con FileVault activado, la pantalla de desbloqueo al arrancar es otra. Sin probar.
