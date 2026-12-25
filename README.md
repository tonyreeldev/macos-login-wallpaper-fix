# macOS login wallpaper fix

[Español](README.es.md)

After a restart, the login screen shows the default macOS wallpaper instead of yours, although the desktop is right.

**Status:** diagnosed on one Mac (macOS Tahoe 26.7.5, AMD hackintosh, FileVault off). Confirmed there after a restart.

## Cause this fixes

It does not matter where your original image is stored. macOS exports your wallpaper to `/var/db/Wallpapers/<user UUID>/Wallpaper.png`. The login window runs as `_securityagent`. If only `root` can read that folder, it falls back to the default wallpaper. Why the folder ends up that way is unknown.

## Use

```sh
sudo sh login-wallpaper-fix.sh check   # diagnose, changes nothing
sudo sh login-wallpaper-fix.sh apply   # then restart
sudo sh login-wallpaper-fix.sh undo    # remove the access
```

`apply` does nothing unless `check` reports `BLOCKED`. If it reports `OK`, your problem has another cause.

## What it changes

It adds a read-only ACL for `_securityagent` on that folder. Owners and modes stay the same, and other accounts still cannot read it. `apply` and `undo` remove any ACL entries `_securityagent` already had there.

## Limits

- The access survives a wallpaper change (tested once): the new copy inherits it. After a macOS update it is untested; run `check` if the default wallpaper comes back.
- With FileVault on, the unlock screen at startup is a different screen. Not tested.
