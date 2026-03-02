# ADSX Thumbnail (Audaces) Generator for GNOME

Thumbnailer for the GNOME desktop environment that displays thumbnails for ADSX (`.adsx`) files in the file manager (Nautilus/Files).

ADSX files are ZIP archives that contain an embedded JPEG thumbnail at the internal path `file.jpg`. This tool extracts that image and provides it to GNOME as the file thumbnail.

## Features

- Extracts the embedded `file.jpg` thumbnail from `.adsx` files.
- Optionally resizes the thumbnail to the requested size if ImageMagick is installed.
- Registers a custom MIME type (`application/x-adsx`) so the thumbnailer only targets `.adsx` files (not all ZIP archives).
- Integrates with GNOME to display thumbnails in the file manager.

## Dependencies

- **Bash**: Script interpreter.
- **unzip**: To extract the thumbnail from the `.adsx` file. Install with `sudo apt install unzip` if needed.
- **GNOME Desktop Environment**: Required for thumbnailer integration (Nautilus/Files).
- **ImageMagick** (optional): To resize thumbnails. Install with `sudo apt install imagemagick`.

## Installation

First, make the scripts executable:

```bash
chmod +x install.sh uninstall.sh
```

Then run the installer:

```bash
./install.sh
```

The script will:
1. Register a custom MIME type (`application/x-adsx`) for `.adsx` files at `~/.local/share/mime/packages/`.
2. Copy `adsx-thumbnailer.sh` to `/usr/bin/` and make it executable (requires `sudo`).
3. Copy `adsx.thumbnailer` to `~/.local/share/thumbnailers/`.
4. Update the paths in the `.thumbnailer` file.

> **Note:** The thumbnailer script must be installed in `/usr/bin/` because GNOME 43+ runs thumbnailers inside a bubblewrap (bwrap) sandbox that only has access to `/usr`, `/lib`, and `/lib64`. Scripts in `~/.local/bin/` are not accessible inside the sandbox.

After installation, clear the thumbnail cache and restart Nautilus:

```bash
rm -rf ~/.cache/thumbnails/*
nautilus -q
```

## Uninstallation

```bash
./uninstall.sh
```

After uninstalling, clear the cache and restart Nautilus:

```bash
rm -rf ~/.cache/thumbnails/*
nautilus -q
```

## Manual Installation

If you prefer to install manually:

1. Register the custom MIME type:

```bash
mkdir -p ~/.local/share/mime/packages
cat > ~/.local/share/mime/packages/application-x-adsx.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<mime-info xmlns="http://www.freedesktop.org/standards/shared-mime-info">
  <mime-type type="application/x-adsx">
    <comment>ADSX Design File</comment>
    <sub-class-of type="application/zip"/>
    <glob pattern="*.adsx"/>
  </mime-type>
</mime-info>
EOF
update-mime-database ~/.local/share/mime
```

2. Copy the script to `/usr/bin/` and make it executable:

```bash
sudo cp adsx-thumbnailer.sh /usr/bin/
sudo chmod +x /usr/bin/adsx-thumbnailer.sh
```

3. Create the thumbnailers directory (if it doesn't exist) and copy the configuration file:

```bash
mkdir -p ~/.local/share/thumbnailers
cp adsx.thumbnailer ~/.local/share/thumbnailers/
```

4. Update the paths in the `.thumbnailer` file:

```bash
sed -i "s|^TryExec=.*|TryExec=/usr/bin/adsx-thumbnailer.sh|" ~/.local/share/thumbnailers/adsx.thumbnailer
sed -i "s|^Exec=.*|Exec=/usr/bin/adsx-thumbnailer.sh %i %o %s|" ~/.local/share/thumbnailers/adsx.thumbnailer
```

5. Clear the cache and restart Nautilus:

```bash
rm -rf ~/.cache/thumbnails/*
nautilus -q
```

## How It Works

GNOME uses `.thumbnailer` files in `~/.local/share/thumbnailers/` (user-level) or `/usr/share/thumbnailers/` (system-level) to generate thumbnails.

The `adsx.thumbnailer` file specifies:
- **MimeType**: The custom MIME type `application/x-adsx` registered for `.adsx` files.
- **TryExec**: Path to the script. The system checks if it exists before using it.
- **Exec**: Command executed by GNOME. `%i` = input file, `%o` = output file, `%s` = requested size.

Since `.adsx` files are detected as `application/zip` by default, the installer registers a custom MIME type (`application/x-adsx`) as a subclass of `application/zip` with a glob pattern for `*.adsx`. This ensures the thumbnailer only triggers for `.adsx` files and not for all ZIP archives.

The `adsx-thumbnailer.sh` script receives these arguments, extracts `file.jpg` from the `.adsx` (ZIP) archive, and optionally resizes it with ImageMagick.

GNOME 43+ runs external thumbnailers inside a bubblewrap (bwrap) sandbox for security. The sandbox only mounts `/usr`, `/lib`, and `/lib64` as read-only, which is why the script must be installed in `/usr/bin/`.

## Troubleshooting

- **Thumbnails not showing:**
  - Check that `unzip` is installed: `which unzip`
  - Verify the MIME type is registered: `xdg-mime query filetype yourfile.adsx` (should return `application/x-adsx`)
  - Verify the paths in `~/.local/share/thumbnailers/adsx.thumbnailer` are correct.
  - Check that `adsx-thumbnailer.sh` is executable: `ls -la /usr/bin/adsx-thumbnailer.sh`
  - Clear the cache: `rm -rf ~/.cache/thumbnails/*` and restart: `nautilus -q`
  - Check logs: `journalctl --user -b | grep -i thumb`

- **Manual script test:**

```bash
/usr/bin/adsx-thumbnailer.sh /path/to/file.adsx /tmp/test.jpg 256
```

## Contributing

Feel free to open issues or pull requests if you find problems or have suggestions.
