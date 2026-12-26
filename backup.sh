#!/usr/bin/env bash
#
# backup.sh - Timestamped backup function for Bash
# Version: 1.0.0
#
# This file is intended to be sourced from ~/.bashrc.
#

now() {
    date '+%Y%m%d_%H%M%S'
}

backup() {
    local default_dir="${BACKUP_DIR:-$HOME/Backups}"
    local destination=""
    local source=""
    local mode="same"
    local version="1.0.0"
    local filename
    local target

    if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
        cat <<EOF
backup - timestamped file and directory backups

Usage:
  backup [OPTIONS] SOURCE

Options:
  -d, --default       Save in the default backup directory
  -s, --save-dir DIR  Save in a custom directory
  -h, --help          Show this help
  -v, --version       Show version

Examples:
  backup ~/.bashrc
  backup -d ~/.bashrc
  backup -s "$HOME/Backups/new" ~/.bashrc
  backup ~/.bashrc -s "$HOME/Backups/new"

Default behavior:
  Save beside the source, in the same directory.

Default backup directory:
  ${default_dir}

Backup name:
  SOURCE_NAME_YYYYMMDD_HHMMSS
EOF
        return 0
    fi

    if [[ "${1:-}" == "-v" || "${1:-}" == "--version" ]]; then
        printf 'backup %s\n' "$version"
        return 0
    fi

    while (($#)); do
        case "$1" in
            -h|--help)
                # Allow help to appear after other arguments too.
                backup --help
                return $?
                ;;
            -v|--version)
                printf 'backup %s\n' "$version"
                return 0
                ;;
            -d|--default)
                if [[ "$mode" != "same" ]]; then
                    printf 'Error: choose only one destination option.\n' >&2
                    return 2
                fi
                mode="default"
                shift
                ;;
            -s|--save-dir)
                if [[ "$mode" != "same" ]]; then
                    printf 'Error: choose only one destination option.\n' >&2
                    return 2
                fi
                if (($# < 2)) || [[ -z "$2" ]]; then
                    printf 'Error: -s/--save-dir requires a directory.\n' >&2
                    return 2
                fi
                mode="custom"
                destination="$2"
                shift 2
                ;;
            --)
                shift
                while (($#)); do
                    if [[ -n "$source" ]]; then
                        printf 'Error: specify only one source.\n' >&2
                        return 2
                    fi
                    source="$1"
                    shift
                done
                ;;
            -*)
                printf 'Error: unknown option: %s\nUse "backup --help" for usage.\n' "$1" >&2
                return 2
                ;;
            *)
                if [[ -n "$source" ]]; then
                    printf 'Error: specify only one source.\n' >&2
                    return 2
                fi
                source="$1"
                shift
                ;;
        esac
    done

    if [[ -z "$source" ]]; then
        printf 'Error: specify a source file or directory.\nUse "backup --help" for usage.\n' >&2
        return 2
    fi

    if [[ ! -e "$source" && ! -L "$source" ]]; then
        printf 'Error: source does not exist: %s\n' "$source" >&2
        return 1
    fi

    case "$mode" in
        same)
            destination="$(dirname -- "$source")" || return 1
            ;;
        default)
            destination="$default_dir"
            ;;
        custom)
            ;;
    esac

    if ! mkdir -p -- "$destination"; then
        printf 'Error: cannot create destination directory: %s\n' "$destination" >&2
        return 1
    fi

    filename="$(basename -- "$source")" || return 1
    target="${destination%/}/${filename}_$(now)"

    if [[ -e "$target" || -L "$target" ]]; then
        printf 'Error: backup already exists: %s\n' "$target" >&2
        return 1
    fi

    if cp -a -- "$source" "$target"; then
        printf 'Backup created: %s\n' "$target"
    else
        printf 'Error: backup failed.\n' >&2
        return 1
    fi
}
