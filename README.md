# Bash Backup

A small, dependency-free Bash utility for creating timestamped backups of files and directories.

By default, backups are created beside the original item. You can also send them to a default backup directory (`~/Backups`) or choose a custom destination.

## Features

- Timestamped backup names: `name_YYYYMMDD_HHMMSS`
- Backs up files, directories, and symbolic links
- Preserves file attributes using `cp -a`
- Three destination modes: same directory, default directory, or custom directory
- Supports paths containing spaces
- Creates destination directories when needed
- Refuses to overwrite an existing backup
- No third-party dependencies; uses standard Bash and GNU/Linux utilities

## Requirements

- Bash
- `cp`, `date`, `dirname`, `basename`, and `mkdir`

The script is designed for Linux and should also work on systems with compatible Bash and core utilities.

## Installation

1. Create a directory for your personal Bash functions:

   ```bash
   mkdir -p "$HOME/.config/bash/functions"
   ```

2. Download or copy `backup.sh` into that directory.

3. Add this loader to the end of `~/.bashrc`:

   ```bash
   # Load custom Bash functions
   if [[ -r "$HOME/.config/bash/functions/backup.sh" ]]; then
       source "$HOME/.config/bash/functions/backup.sh"
   fi
   ```

4. Reload Bash configuration:

   ```bash
   source "$HOME/.bashrc"
   ```

5. Check that the function is available:

   ```bash
   type backup
   backup --help
   ```

## Usage

```text
backup [OPTIONS] SOURCE
```

### Back up beside the original (default)

```bash
backup "$HOME/.bashrc"
```

Creates a timestamped copy in the same directory as `.bashrc`, for example:

```text
.bashrc_20261226_153000
```

### Use the default backup directory

```bash
backup -d "$HOME/.bashrc"
```

The default destination is:

```text
$HOME/Backups
```

### Choose a custom destination

```bash
backup -s "$HOME/Backups/new" "$HOME/.bashrc"
```

Both option orders are supported:

```bash
backup "$HOME/.bashrc" -s "$HOME/Backups/new"
```

### Help and version

```bash
backup --help
backup --version
```

## Configuration

The default destination can be changed by setting `BACKUP_DIR` before sourcing the script, or before running `backup`:

```bash
export BACKUP_DIR="$HOME/Documents/Backups"
```

If `BACKUP_DIR` is not set, the utility uses `$HOME/Backups`.

## Notes and limitations

- This utility creates a copy; it does not compress, encrypt, synchronize, or delete old backups.
- Backups created in the same directory use the source item's basename. If two different source paths have the same basename and share a destination, their backup names may collide.
- The timestamp has one-second resolution. If a backup with the same generated name already exists, the utility stops rather than overwriting it.
- The script does not use `sudo` automatically. Use appropriate permissions for protected files and destination directories.
- For important data, keep a separate copy on another device or storage service. A backup on the same disk is not protection against disk failure.

## Uninstall

1. Remove the loader block from `~/.bashrc`.
2. Remove the script:

   ```bash
   rm "$HOME/.config/bash/functions/backup.sh"
   ```

## License

MIT. See [LICENSE](LICENSE).
