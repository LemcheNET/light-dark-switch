#!/bin/bash
# Runs color-mode against stand-ins for the KDE tools, in a scratch HOME. Changes no real setting.
set -uo pipefail
script="$(cd "$(dirname "$0")/.." && pwd)/package/contents/code/color-mode"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home" S="$tmp/state" PATH="$tmp/bin:$PATH"
export XDG_DATA_HOME="$HOME/.local/share" XDG_CONFIG_HOME="$HOME/.config" XDG_DATA_DIRS="$tmp/share" XDG_RUNTIME_DIR="$tmp/run"
mkdir -p "$tmp/bin" "$XDG_RUNTIME_DIR"

cat > "$tmp/bin/kreadconfig6" <<'X'
#!/bin/bash
while (( $# )); do case $1 in --key) key=$2; shift ;; --default) def=$2; shift ;; esac; shift; done
cat "$S/$key" 2>/dev/null || echo "$def"
X
cat > "$tmp/bin/plasma-apply-lookandfeel" <<'X'
#!/bin/bash
[[ ! -e $S/refuse-theme ]] || { echo 'no such theme'; exit 0; }
echo "$2" > "$S/LookAndFeelPackage"
case "${2,,}" in *dark*) echo prefer-dark ;; *) echo prefer-light ;; esac > "$S/color-scheme"
X
cat > "$tmp/bin/gsettings" <<'X'
#!/bin/bash
echo "'$(cat "$S/$3")'"
X
cat > "$tmp/bin/busctl" <<'X'
#!/bin/bash
[[ ! -e $S/no-gtkconfig ]] || exit 1
echo "${!#}" > "$S/gtk-theme"
sed -i "s/^gtk-theme-name=.*/gtk-theme-name=${!#}/" "$XDG_CONFIG_HOME/gtk-3.0/settings.ini"
X
printf '#!/bin/bash\n' > "$tmp/bin/sleep"
chmod +x "$tmp"/bin/*

reset() {  # dark, with global and GTK themes MyLight and MyDark, and GTK theme Breeze
    rm -rf "$S" "$HOME" "$tmp/share"
    mkdir -p "$S" "$XDG_CONFIG_HOME/gtk-3.0" "$XDG_DATA_HOME/themes/MyDark" "$XDG_DATA_HOME/themes/MyLight" "$tmp/share/themes/Breeze"
    echo MyLight > "$S/DefaultLightLookAndFeel"; echo MyDark > "$S/DefaultDarkLookAndFeel"
    echo MyDark > "$S/LookAndFeelPackage"; echo prefer-dark > "$S/color-scheme"; echo MyDark > "$S/gtk-theme"
    echo gtk-theme-name=MyDark > "$XDG_CONFIG_HOME/gtk-3.0/settings.ini"
}
fails=0
check() {  # name, expected, actual
    if [[ $2 == "$3" ]]; then echo "ok    $1"; else echo "FAIL  $1: expected '$2', got '$3'"; fails=$((fails + 1)); fi
}
run() { out="$("$script" "$@" 2>&1)"; rc=$?; }
now() { echo "$(<"$S/LookAndFeelPackage") $(<"$S/gtk-theme")"; }

reset; run state;           check 'state reads dark' 'dark 0' "$out $rc"
run light;                  check 'light sets both themes' 'MyLight MyLight 0' "$(now) $rc"
run state;                  check 'state reads light' 'light 0' "$out $rc"
run toggle;                 check 'toggle goes back to dark' 'MyDark MyDark 0' "$(now) $rc"
run dark;                   check 'dark when already dark' 'MyDark MyDark 0' "$(now) $rc"

reset; rm -r "$XDG_DATA_HOME/themes/MyLight"
run light;                  check 'without a GTK theme of that name: Breeze' 'MyLight Breeze 0' "$(now) $rc"
reset; mv "$XDG_DATA_HOME/themes/MyLight" "$tmp/share/themes/"
run light;                  check 'finds a system-wide GTK theme' 'MyLight MyLight 0' "$(now) $rc"
reset; rm -r "$XDG_DATA_HOME/themes/MyLight" "$tmp/share/themes/Breeze"
run light;                  check 'no usable GTK theme is an error' 1 "$rc"

reset; rm "$S"/Default*
run light;                  check 'without a setting: KDE'\''s Breeze' 'org.kde.breeze.desktop Breeze 0' "$(now) $rc"

reset; touch "$S/refuse-theme"
run light;                  check 'a theme that does not apply is an error' 'MyDark MyDark 1' "$(now) $rc"
reset; touch "$S/no-gtkconfig"
run light;                  check 'a missing gtkconfig module is an error' 1 "$rc"

reset; exec 8>"$XDG_RUNTIME_DIR/color-mode.lock"; flock 8
run light;                  check 'a second switch is refused' 'MyDark MyDark 1' "$(now) $rc"
exec 8>&-
run bogus;                  check 'an unknown argument is a usage error' 2 "$rc"

(( fails == 0 )) && echo 'all tests passed'
exit $(( fails > 0 ))
