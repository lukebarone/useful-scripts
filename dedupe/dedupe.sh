#!/usr/bin/env bash
# Goal: get the md5sum (or sha256sum) of the files in a directory, then
#   eliminate the duplicate files
# (C) 2026 by Luke Barone (https://github.com/lukebarone)

TMPFILE=$(mktemp)
cleanup() {
    rm -f "${TMPFILE:?}"
}
trap cleanup EXIT

print_usage() {
    cat << EOF
Usage:
    $0 -d /path/to/folder [-x [-c { y | n }]] [ -h { md5 | sha256 }] [-q]

    -d /path/to/folder
        Exact or relative path to directory to check for dupes. Path must exist and be a directory.
    -x
        Enable duplicates deletion. It considers the first match to be the master file (not deleted), based on the sorted path/filename.
    -c { y | n }
        Enables deletion confirmation. Use with care, there is no warning when set to no confirmation. Defaults to "y" to prompt
    -h { md5 | sha256 }
        Select the hashing algorithm to use when comparing like files. Defaults to 'md5'. Whatever option is chosen, the resuling *sum command needs to be available.
    -q
        Enables quiet mode; will not list ALL files with their hashes.
EOF
}
# Set default options, overridden by arguements
QUIET=0
ALGO=md5
CONFIRM=1
DELETE=0
DIR="${PWD}"

while getopts "d:xc:h:q" opt; do
    case "$opt" in
        d)
            DIR="${OPTARG}"
            ;;
        x)
            DELETE=1
            ;;
        c)
            if [[ "${OPTARG,,}" == "y" ]]; then
                CONFIRM=1
            else
                CONFIRM=0
            fi
            ;;
        h)
            ALGO="${OPTARG}"
            ;;
        q)
            QUIET=1
            ;;
        *)
            print_usage
            exit 1
            ;;
    esac
done

# Check that $ALGO-sum program exists
if ! command -v "${ALGO}sum" > /dev/null 2>&1 >/dev/null ; then
    printf "%s does not exist; aborting" "${ALGO}sum"
    exit 2
fi

# List the files, get their checksums, output to verification file
find "${DIR}" -type f -exec "${ALGO}sum" {} \; > "${TMPFILE}"

if [[ $QUIET == 0 ]]; then
    echo "  Reading hashes..."
    sort "${TMPFILE}"
fi

declare -A FILE_HASHES
echo "  Checking dupes... (format: new_file and first_file, sorted)"

while read -r hash filename; do
    if [[ -n "${FILE_HASHES[$hash]}" ]]; then
        # File hash seen already
        printf "\e[0;33mDuplicate hash found - %s and %s\n" "${filename}" "${FILE_HASHES[$hash]}"
        if [[ $DELETE == 1 ]]; then
        # should delete filename, as it is the second time seeing this has
            if [[ $CONFIRM == 1 ]]; then
                # Extra printf to set colour...
                printf "\e[1;31m"
                read -r -n 1 -p "Remove ${filename}? [y/N] " answer < /dev/tty
                printf "\e[0m"
                # Below case, only check what the answer is converted to lowercase
                case "${answer,,}" in
                    y)
                        printf "\n\e[0;31m  Removing %s...\e[0m\n" "${filename}"
                        rm --preserve-root=all --one-file-system --interactive=never "${filename}"
                        ;;
                    *)
                        printf "\n\e[0;32m  Skipping %s...\e[0m\n" "${filename}"
                        ;;
                esac
            else
                printf "\n\e[1;31m  Removing %s...\e[0m\n" "${filename}"
                rm --preserve-root=all --one-file-system --interactive=never "${filename}"

            fi
        fi
    else
        FILE_HASHES[$hash]="${filename}"
    fi
done < <(sort "${TMPFILE}")
