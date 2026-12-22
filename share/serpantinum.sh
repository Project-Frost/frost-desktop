#!/bin/bash
# Put Serpantinum in a root folder, or in / when it is installed again.
set -euo pipefail
root=${1:?target root}
[[ -d $root/usr/bin ]] || exit 2
cache=${2:?source cache}
mkdir -p "$cache"
fetch() {
    local file="$cache/$1" hash=$2 url=$3
    if ! echo "$hash  $file" | sha256sum --status -c - 2>/dev/null; then
        curl -fLsS --retry 3 "$url" -o "$file.part"
        echo "$hash  $file.part" | sha256sum -c -
        mv "$file.part" "$file"
    fi
}
rev=f38e7992a03dbaf0946152387ddec36f300153c6
fetch serp.tar.gz 975ca771ec31166046a2dfb9270e91e1ebcaf43dffd4dab64c9e1580e3d4ccc1 \
    "https://codeload.github.com/ilyamiro/serpantinum/tar.gz/$rev"
dest=$root/usr/share/serpantinum
mkdir -p "$dest"
tar -xzf "$cache/serp.tar.gz" --no-same-owner --strip-components=1 -C "$dest" \
    "serpantinum-$rev"/{bin,src,config,compositors,version.txt,LICENSE.md}
install -Dm644 "$cache/serp.tar.gz" "$root/usr/share/licenses/serpantinum/source.tar.gz"
install -Dm644 "$dest/LICENSE.md" "$root/usr/share/licenses/serpantinum/LICENSE.md"
printf 'pacman\n' >"$dest/package-managed"
chmod 755 "$dest"/bin/*
find "$dest/src" -type f \( -name '*.sh' -o -name '*.py' \) -exec chmod 755 {} +
for cmd in serpantinum serpantinumd; do
    ln -sfn "../share/serpantinum/bin/$cmd" "$root/usr/bin/$cmd"
done
install -Dm644 /dev/stdin "$root/etc/pam.d/serpantinum" <<'PAM'
auth include system-auth
account include system-auth
PAM
helper() {
    local name=serpantinum-$1 v=$2
    fetch "$name.tgz" "$3" "https://github.com/ilyamiro/$name/releases/download/v$v/$name-$v-x86_64-linux.tar.gz"
    tar -xzf "$cache/$name.tgz" --no-same-owner --no-overwrite-dir -C "$root" usr
    test -x "$root/usr/bin/$name"
}
helper core 0.12.0 a9e4824c72742fef992517d269eff292c9d26f1e7f9f45dee49203b3a9985d3a
helper audio 0.4.2 f7088df94572338631697394c255360ac0e2b3254e984011c0627334ccc9bbd1
helper gamma 0.7.1 55e52fcb891f26c33795d7c84a8f8cb3a609f78a2682fc0ccbc0c1d6ca6baf7f
