#!/bin/bash

# adsx-thumbnailer.sh: Extracts a thumbnail from an ADSX file.
# ADSX files are ZIP archives containing an embedded thumbnail at "file.jpg".

INPUT_FILE="$1"
OUTPUT_FILE="$2"
SIZE="$3"

log_error() {
    echo "Error: $1" >&2
}

cleanup_and_exit() {
    local exit_code="$1"
    if [ -d "$TEMP_DIR" ] && [ -n "$TEMP_DIR" ]; then
        rm -rf "$TEMP_DIR"
    fi
    exit "$exit_code"
}

# --- Input validation ---
if [ -z "$INPUT_FILE" ]; then
    log_error "Input ADSX file not specified."
    exit 1
fi

if [ -z "$OUTPUT_FILE" ]; then
    log_error "Output file path not specified."
    exit 1
fi

if [ ! -f "$INPUT_FILE" ]; then
    log_error "Input file '$INPUT_FILE' does not exist or is not a regular file."
    exit 1
fi

if [[ "${INPUT_FILE,,}" != *.adsx ]]; then
    log_error "Input file '$INPUT_FILE' does not appear to be an ADSX file (expected .adsx extension)."
    exit 1
fi

# --- Thumbnail extraction ---
TEMP_DIR=$(mktemp -d)
if [ ! -d "$TEMP_DIR" ]; then
    log_error "Failed to create temporary directory."
    exit 1
fi

THUMBNAIL_PATH="file.jpg"

if ! unzip -q "$INPUT_FILE" "$THUMBNAIL_PATH" -d "$TEMP_DIR" > /dev/null 2>&1; then
    log_error "No thumbnail found in '$INPUT_FILE'. Expected internal path: $THUMBNAIL_PATH"
    cleanup_and_exit 1
fi

EXTRACTED_THUMBNAIL="${TEMP_DIR}/${THUMBNAIL_PATH}"

if [ ! -f "$EXTRACTED_THUMBNAIL" ]; then
    log_error "Extraction succeeded but thumbnail file not found at '$EXTRACTED_THUMBNAIL'."
    cleanup_and_exit 1
fi

OUTPUT_DIR=$(dirname "$OUTPUT_FILE")
if [ ! -d "$OUTPUT_DIR" ]; then
    mkdir -p "$OUTPUT_DIR"
    if [ $? -ne 0 ]; then
        log_error "Failed to create output directory '$OUTPUT_DIR'."
        cleanup_and_exit 1
    fi
fi

if [ -n "$SIZE" ] && command -v convert &> /dev/null; then
    convert "$EXTRACTED_THUMBNAIL" -thumbnail "${SIZE}x${SIZE}" "$OUTPUT_FILE"
else
    cp "$EXTRACTED_THUMBNAIL" "$OUTPUT_FILE"
fi

if [ $? -eq 0 ]; then
    cleanup_and_exit 0
else
    log_error "Failed to write thumbnail to '$OUTPUT_FILE'."
    cleanup_and_exit 1
fi
