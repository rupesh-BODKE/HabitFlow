#!/bin/bash
# Check if Flutter is installed in common locations
FLUTTER_PATHS=(
  "/c/Users/91703/AppData/Local/Flutter/flutter/bin/flutter"
  "/c/Users/91703/AppData/Local/Programs/flutter/flutter/bin/flutter"
  "/opt/flutter/bin/flutter"
)

for PATH in "${FLUTTER_PATHS[@]}"; do
  if [[ -f "$PATH" ]]; then
    echo "Found Flutter at $PATH"
    export PATH="$PATH:\$PATH"
    flutter version
    return 0
  fi
done

# If not found, check environment variables
if [[ -n "$FLUTTER_HOME" ]]; then
  export PATH="$FLUTTER_HOME/bin:\$PATH"
  if command -v flutter &> /dev/null; then
    flutter version
    return 0
  fi
fi

# Final fallback: try to install Flutter if not present
if command -v curl &> /dev/null; then
  echo "Installing Flutter..."
  mkdir -p "${HOME}/flutter"
  curl -sSL https://storage.googleapis.com/flutter/releases/stable/windows/flutter_windows_3.35.0.zip -o /tmp/flutter.zip
  unzip /tmp/flutter.zip -d "${HOME}/flutter"
  export PATH="${HOME}/flutter/flutter/bin:\$PATH"
  flutter version
  return 0
fi

echo "Flutter not found. Please install Flutter from: https://flutter.dev/docs/get-started/install"
exit 1