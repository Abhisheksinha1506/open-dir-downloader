#!/bin/bash
# Interactive file-type downloader (bash version)
# Fixes vs. original: quoted variables, fixed tar/rar typo, real PS3 prompt,
# per-download site prompt, sane recursion depth, --no-clobber, polite wait.

set -u

PS3="Please enter your choice: "

options=("pictures" "music" "video" "ebooks" "software" "custom" "Quit")

download() {
    local dirpre="$1"
    local accept="$2"

    read -r -p "Enter a website to download from: " website
    if [ -z "$website" ]; then
        echo "No URL entered, returning to menu."
        return
    fi

    wget --directory-prefix="$dirpre" \
         --recursive --level=5 --no-clobber \
         --wait=1 --random-wait \
         --accept "$accept" \
         "$website"
}

select opt in "${options[@]}"; do
    case "$opt" in
        "pictures")
            download "pictures" "jpg,gif,png,jpeg"
            ;;
        "music")
            download "music" "mp3,wav,ac3,ogg,flac,wma,m4a"
            ;;
        "video")
            download "video" "mkv,mp4,avi,mov,mpg,wmv"
            ;;
        "ebooks")
            download "ebooks" "pdf,mobi,cbz,cbr,epub,rtf,doc,docx"
            ;;
        "software")
            download "software" "exe,iso,tar,rar,zip,apk"
            ;;
        "custom")
            read -r -p "Enter a custom extension list (comma separated, e.g. pdf,txt): " custom
            download "custom" "$custom"
            ;;
        "Quit")
            echo "Bye!"
            break
            ;;
        *)
            echo "Invalid option, try again."
            ;;
    esac
done
