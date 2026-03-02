#!/bin/bash

# ADSX Thumbnailer uninstaller for GNOME.

# Paths
SCRIPT_NAME="adsx-thumbnailer.sh"
THUMBNAILER_FILE_NAME="adsx.thumbnailer"
MIME_XML_FILE="application-x-adsx.xml"

TARGET_SCRIPT="/usr/bin/${SCRIPT_NAME}"
TARGET_THUMBNAILER_FILE="$HOME/.local/share/thumbnailers/${THUMBNAILER_FILE_NAME}"
TARGET_MIME_XML="$HOME/.local/share/mime/packages/${MIME_XML_FILE}"

echo "Uninstalling ADSX Thumbnailer..."

# 1. Remove the thumbnailer script from /usr/bin/ (requires sudo)
if [ -f "${TARGET_SCRIPT}" ]; then
  echo "Removing ${TARGET_SCRIPT} (requires sudo)..."
  sudo rm -f "${TARGET_SCRIPT}"
  if [ $? -ne 0 ]; then
    echo "Error: failed to remove ${TARGET_SCRIPT}." >&2
  fi
else
  echo "${TARGET_SCRIPT} not found."
fi

# 2. Remove the .thumbnailer file from the user directory
if [ -f "${TARGET_THUMBNAILER_FILE}" ]; then
  echo "Removing ${TARGET_THUMBNAILER_FILE}..."
  rm -f "${TARGET_THUMBNAILER_FILE}"
  if [ $? -ne 0 ]; then
    echo "Error: failed to remove ${TARGET_THUMBNAILER_FILE}." >&2
  fi
else
  echo "${TARGET_THUMBNAILER_FILE} not found."
fi

# 3. Remove the custom MIME type definition
if [ -f "${TARGET_MIME_XML}" ]; then
  echo "Removing custom MIME type definition ${TARGET_MIME_XML}..."
  rm -f "${TARGET_MIME_XML}"
  if [ $? -ne 0 ]; then
    echo "Error: failed to remove ${TARGET_MIME_XML}." >&2
  fi
  update-mime-database "$HOME/.local/share/mime" 2>/dev/null
else
  echo "${TARGET_MIME_XML} not found."
fi

echo ""
echo "Uninstallation completed."
echo ""
echo "To fully apply changes, clear the thumbnail cache and restart Nautilus:"
echo "  rm -rf ~/.cache/thumbnails/*"
echo "  nautilus -q"

exit 0
