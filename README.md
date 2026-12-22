# sdobrau-overlay

My Gentoo overlay.

## Enable the overlay

Copy or move this directory somewhere readable by Portage, for example:

```sh
sudo mkdir -p /var/lib/overlay
sudo cp -a sdobrau-overlay /var/lib/overlay/sdobrau-overlay
```

Create `/etc/portage/repos.conf/sdobrau-overlay.conf`:

```ini
[sdobrau-overlay]
location = /var/lib/overlay/sdobrau-overlay
masters = gentoo
auto-sync = yes
```

Portage will use the overlay on the next `emerge`. If you copy the overlay
somewhere else, update `location`.
