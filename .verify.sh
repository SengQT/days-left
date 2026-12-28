set -euo pipefail
test -x install.sh
bash -n install.sh
luac -p app/hypr.lua
/usr/lib/qt6/bin/qmllint app/dates.mjs
test/test-dates.mjs
test/test-saving
test/test-popup
