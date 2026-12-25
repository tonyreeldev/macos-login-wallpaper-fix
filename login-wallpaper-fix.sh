#!/bin/sh
# Lets the macOS login window read the exported copy of your wallpaper.
# Permite que la pantalla de inicio de sesión lea la copia de tu fondo.
#
#   sudo sh login-wallpaper-fix.sh check   diagnose only / solo diagnosticar
#   sudo sh login-wallpaper-fix.sh apply   add read-only access / dar lectura
#   sudo sh login-wallpaper-fix.sh undo    remove that access / deshacer
#
# check exit codes: 0 readable, 1 problem found, 2 cannot tell
PATH=/usr/bin:/bin:/usr/sbin:/sbin
WHO=_securityagent
DIR=${WP_DIR:-/private/var/db/Wallpapers}
DIR_ACE="user:$WHO allow list,search,readattr,readextattr,readsecurity,directory_inherit"
NEW_ACE="user:$WHO allow read,readattr,readextattr,readsecurity,file_inherit,only_inherit"
FILE_ACE="user:$WHO allow read,readattr,readextattr,readsecurity"

[ "$(id -u)" = 0 ] || { echo "Run with sudo / Ejecuta con sudo"; exit 2; }
[ -d "$DIR" ] && [ ! -L "$DIR" ] || { echo "Not found / No existe: $DIR"; exit 2; }

can_read() { sudo -n -u "$WHO" /bin/test -r "$1"; }

check() {
  found=0; bad=0
  for f in "$DIR"/*/Wallpaper.png; do
    [ -f "$f" ] || continue
    found=1
    if can_read "$f"; then echo "OK       $f"; else echo "BLOCKED  $f"; bad=1; fi
  done
  [ $found = 1 ] || { echo "No exported wallpaper: set your wallpaper again / No hay copia: vuelve a elegir tu fondo"; return 2; }
  return $bad
}

# Removes every ACL entry that names $WHO from one item.
strip_acl() {
  while n=$(ls -lde "$1" | sed -nE "s/^ ([0-9]+): user:$WHO .*/\1/p" | head -1); [ -n "$n" ]; do
    chmod -a# "$n" "$1" || return 1
  done
}

undo() {
  find "$DIR" \( -type d -o -type f \) -print | while IFS= read -r p; do strip_acl "$p" || exit 1; done
}

apply() {
  undo || return 1
  find "$DIR" -type d -exec chmod +a "$DIR_ACE" {} \; -exec chmod +a "$NEW_ACE" {} \; &&
  find "$DIR" -type f -exec chmod +a "$FILE_ACE" {} \;
}

case "$1" in
  check) check ;;
  apply)
    check; r=$?
    [ $r = 1 ] || { echo "Nothing to fix / Nada que arreglar"; exit $r; }
    apply && check && echo "Done: restart to see it / Listo: reinicia para verlo" ;;
  undo) undo && echo "Undone / Deshecho" ;;
  *) sed -n '2,10p' "$0"; exit 2 ;;
esac
