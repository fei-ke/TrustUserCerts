#!/system/bin/sh

MODDIR=${0%/*}
USER_CERTS=/data/misc/user/0/cacerts-added

[ -d "$USER_CERTS" ] || exit 0
for cert in "$USER_CERTS"/*; do
  [ -f "$cert" ] && break
done
[ -f "$cert" ] || exit 0

KSUD=
MOUNTED=0
if [ "$KSU" = "true" ]; then
  KSUD=$(command -v ksud 2>/dev/null)
  if [ -z "$KSUD" ] && [ -x /data/adb/ksud ]; then
    KSUD=/data/adb/ksud
  fi
fi

set_perm() {
  chown "$2:$3" "$1" || return 1
  chmod "$4" "$1" || return 1
  chcon "${5:-u:object_r:system_file:s0}" "$1" || return 1
}

set_perm_recursive() {
  find "$1" -type d 2>/dev/null | while IFS= read -r dir; do
    set_perm "$dir" "$2" "$3" "$4" "$6" || exit 1
  done || return 1
  find "$1" -type f -o -type l 2>/dev/null | while IFS= read -r file; do
    set_perm "$file" "$2" "$3" "$5" "$6" || exit 1
  done
}

mount_cacerts() {
  target_dir=$1
  tmp_dir=$2
  owner=$3
  group=$4

  [ -d "$target_dir" ] || return 0
  mkdir -p "$tmp_dir" || return 1
  rm -rf "$tmp_dir"/* || return 1
  cp -f "$target_dir"/* "$tmp_dir/" || return 1
  cp -f "$USER_CERTS"/* "$tmp_dir/" || return 1
  set_perm_recursive "$tmp_dir" "$owner" "$group" 755 644 u:object_r:system_security_cacerts_file:s0 || return 1

  if mount --bind "$tmp_dir" "$target_dir"; then
    MOUNTED=1
    if [ -n "$KSUD" ]; then
      "$KSUD" kernel umount add "$target_dir" -f 2 2>/dev/null || true
    fi
  fi
}

mount_cacerts /apex/com.android.conscrypt/cacerts "$MODDIR/conscrypt_cacerts" root shell
mount_cacerts /system/etc/security/cacerts "$MODDIR/etc_cacerts" root root

if [ "$MOUNTED" = 1 ] && [ -n "$KSUD" ]; then
  "$KSUD" kernel notify-module-mounted 2>/dev/null || true
fi
