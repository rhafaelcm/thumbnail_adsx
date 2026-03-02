#!/bin/bash

# ADSX Thumbnailer installer for GNOME.
# The thumbnailer script goes to /usr/bin/ (requires sudo) because GNOME 43+
# runs thumbnailers inside a bwrap sandbox that only mounts /usr, /lib, /lib64.
# The .thumbnailer config goes to ~/.local/share/thumbnailers/ (no sudo needed).
# A custom MIME type (application/x-adsx) is registered so the thumbnailer
# only triggers for .adsx files and not for all ZIP archives.

# Check dependencies
if ! command -v unzip &> /dev/null; then
  echo "Error: 'unzip' is not installed. Install with: sudo apt install unzip" >&2
  exit 1
fi

# Paths
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT_NAME="adsx-thumbnailer.sh"
THUMBNAILER_FILE_NAME="adsx.thumbnailer"

TARGET_SCRIPT_DIR="/usr/bin"
TARGET_THUMBNAILER_DIR="$HOME/.local/share/thumbnailers"
TARGET_MIME_DIR="$HOME/.local/share/mime/packages"
MIME_XML_FILE="application-x-adsx.xml"

SOURCE_SCRIPT="${SCRIPT_DIR}/${SCRIPT_NAME}"
SOURCE_THUMBNAILER_FILE="${SCRIPT_DIR}/${THUMBNAILER_FILE_NAME}"

TARGET_SCRIPT="${TARGET_SCRIPT_DIR}/${SCRIPT_NAME}"
TARGET_THUMBNAILER_FILE="${TARGET_THUMBNAILER_DIR}/${THUMBNAILER_FILE_NAME}"
TARGET_MIME_XML="${TARGET_MIME_DIR}/${MIME_XML_FILE}"

echo "Installing ADSX Thumbnailer..."

# 1. Register custom MIME type for .adsx files
echo "Registering MIME type application/x-adsx for .adsx files..."
mkdir -p "${TARGET_MIME_DIR}"
cat > "${TARGET_MIME_XML}" << 'MIME_EOF'
<?xml version="1.0" encoding="UTF-8"?>
<mime-info xmlns="http://www.freedesktop.org/standards/shared-mime-info">
  <mime-type type="application/x-adsx">
    <comment>ADSX Design File</comment>
    <sub-class-of type="application/zip"/>
    <glob pattern="*.adsx"/>
  </mime-type>
</mime-info>
MIME_EOF

if [ $? -ne 0 ]; then
  echo "Error: failed to create MIME type definition. Installation aborted." >&2
  exit 1
fi

update-mime-database "$HOME/.local/share/mime"
if [ $? -ne 0 ]; then
  echo "Warning: failed to update MIME database. Thumbnails may not work correctly." >&2
fi

# 2. Copy the thumbnailer script to /usr/bin/ (requires sudo)
echo "Copying ${SCRIPT_NAME} to ${TARGET_SCRIPT_DIR}/ (requires sudo)..."
sudo cp "${SOURCE_SCRIPT}" "${TARGET_SCRIPT_DIR}/"
if [ $? -ne 0 ]; then
  echo "Error: failed to copy ${SCRIPT_NAME}. Installation aborted." >&2
  exit 1
fi

# 3. Make the script executable
echo "Making ${TARGET_SCRIPT} executable..."
sudo chmod +x "${TARGET_SCRIPT}"
if [ $? -ne 0 ]; then
  echo "Error: failed to make ${TARGET_SCRIPT} executable. Installation aborted." >&2
  exit 1
fi

# 4. Create user thumbnailers directory and copy the .thumbnailer file
mkdir -p "${TARGET_THUMBNAILER_DIR}"
echo "Copying ${THUMBNAILER_FILE_NAME} to ${TARGET_THUMBNAILER_DIR}/..."
cp "${SOURCE_THUMBNAILER_FILE}" "${TARGET_THUMBNAILER_FILE}"
if [ $? -ne 0 ]; then
  echo "Error: failed to copy ${THUMBNAILER_FILE_NAME}. Installation aborted." >&2
  sudo rm -f "${TARGET_SCRIPT}"
  exit 1
fi

# 5. Update paths in the .thumbnailer file
echo "Updating paths in ${TARGET_THUMBNAILER_FILE}..."
sed -i "s|^TryExec=.*|TryExec=${TARGET_SCRIPT}|" "${TARGET_THUMBNAILER_FILE}"
sed -i "s|^Exec=.*|Exec=${TARGET_SCRIPT} %i %o %s|" "${TARGET_THUMBNAILER_FILE}"
if [ $? -ne 0 ]; then
  echo "Error: failed to update paths in ${TARGET_THUMBNAILER_FILE}. Installation may be incomplete." >&2
  sudo rm -f "${TARGET_SCRIPT}"
  rm -f "${TARGET_THUMBNAILER_FILE}"
  exit 1
fi

echo ""
echo "Installation completed successfully!"
echo ""
echo "To apply changes, clear the thumbnail cache and restart Nautilus:"
echo "  rm -rf ~/.cache/thumbnails/fail/*"
echo "  nautilus -q"

exit 0
