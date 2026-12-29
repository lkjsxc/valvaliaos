#!/bin/bash
set -euo pipefail
work=$1

require() {
    if ! command -v "$1" >/dev/null; then
        echo "$1 is needed for $file." >&2
        exit 1
    fi
}

verified() {
    [[ -f $1 && ! -L $1 ]] && [[ $(sha256sum < "$1" | cut -d' ' -f1) == "$2" ]]
}

download() {
    if ! curl --disable --fail --location --silent --show-error --retry 2 \
            --proto '=https' --proto-redir '=https' --output "$work/$2" "$1"; then
        echo "$file could not be downloaded." >&2
        exit 1
    fi
}

check_download() {
    if ! verified "$work/$1" "$2"; then
        echo "The download for $file does not match its digest. It was not saved." >&2
        exit 1
    fi
}

if [[ ! -s $work/inputs ]]; then
    echo 'No downloads are declared.'
    exit 0
fi
while read -r file digest; do
    [[ $file == target/jq-linux-amd64 || $file == target/busybox ]]
    [[ $digest =~ ^[0-9a-f]{64}$ ]]
    if [[ -e $file || -L $file ]]; then
        if ! verified "$file" "$digest"; then
            echo "$file does not match its digest and was not replaced. Move it, then try again." >&2
            exit 1
        fi
        echo "Kept $file, digest matches"
        continue
    fi
    require curl
    case "$file" in
        target/jq-linux-amd64)
            download https://github.com/jqlang/jq/releases/download/jq-1.8.1/jq-linux-amd64 jq-linux-amd64
            ;;
        target/busybox)
            require dpkg-deb
            require tar
            download https://archive.ubuntu.com/ubuntu/pool/main/b/busybox/busybox-static_1.36.1-6ubuntu3.1_amd64.deb busybox.deb
            check_download busybox.deb 944b2728f53ceb3916cec2c962873c9951e612408099601751db2a0a5d81e0ed
            if ! dpkg-deb --fsys-tarfile "$work/busybox.deb" |
                    tar -xOf - ./usr/bin/busybox > "$work/busybox"; then
                echo "$file could not be unpacked from its package." >&2
                exit 1
            fi
            ;;
    esac
    check_download "${file##*/}" "$digest"
    ln -T -- "$work/${file##*/}" "$file"
    echo "Downloaded $file, digest matches"
done < "$work/inputs"
