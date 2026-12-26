#!/bin/bash
set -euo pipefail

PATCHTHEFILE=README.md
TEMPFILE=$(mktemp)
XL_SOFTWARE_LIST=$(mktemp)
X_SOFTWARE_LIST=$(mktemp)
trap 'rm -f "$TEMPFILE" "$XL_SOFTWARE_LIST" "$X_SOFTWARE_LIST"' EXIT

make_software_list() {
  local script="$1"
  local output="$2"

  grep '^:install-' "$script" \
    | sed 's#^:install-##g' \
    | tr '-' ' ' \
    | sed -r 's/(A-Z)/\L\1/g ; s/(\<[a-zA-Z])/\U\1/g' \
    | sort -u > "$output"
}

make_software_list softwareupdaterXL.bat "$XL_SOFTWARE_LIST"
make_software_list softwareupdaterX.bat "$X_SOFTWARE_LIST"

cat <<'EOF' > "$TEMPFILE"
# Software Updater Script 2
Is a script that the supported software can be updated via the task planning of windows

- to use the script, simply put the script in any folder.
- then put the *.exe of the firefox setup or the *.msp file from adobe reader dc in the same folder.
- then create task planning in windows (the task is best carried out as a system when the system is started)
- In this case the script installs an update of firefox and adobe reader dc and then deletes the setups used for this.
- The script also allows possibilities if you want to update more than just firefox and the adobe reader dc. (you have to write the parameters yourself if you want)

> [!IMPORTANT]
> It is not guaranteed that the script will continue to work for the software you want to install because there is a possibility that the manufacturer of the software listed below could change their installer, which means that the commands stored in the script for the silent installation of the desired software will not more work without an adjustment in the script.

## Out NOW - The XL variant
There is now the optional additional script softwareupdaterXL.bat.
- The difference is that the XL variant now installs more software than just firefox or the reader dc silent.

### Related scripts

| Script |
| --- |
| [Standard updater](./softwareupdaterX.bat) |
| [XL updater](./softwareupdaterXL.bat) |

### Supported Silent Install of Software

#### X variant
EOF

while IFS= read -r software; do
  printf -- '- %s\n' "$software" >> "$TEMPFILE"
done < "$X_SOFTWARE_LIST"

cat <<'EOF' >> "$TEMPFILE"

#### XL variant
EOF

while IFS= read -r software; do
  printf -- '- %s\n' "$software" >> "$TEMPFILE"
done < "$XL_SOFTWARE_LIST"

mv "$TEMPFILE" "$PATCHTHEFILE"
