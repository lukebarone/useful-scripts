# dedupe
Bash script to find and optionally delete duplicate files

## Requirements:
- Bash shell (can be adapted to other shells)
- `md5sum` or `sha256sum` (any *sum apps)

## Usage:

1. Clone the repo and cd into the directory:

```bash
$ git clone git@github.com:lukebarone/useful-scripts.git
$ cd useful-scripts/dedupe
```

2. Run the script:

```bash
$ dedupe.sh -d /path/to/check
```

3. A list of files appears if their hashes (default: md5) match.

### Parameters:

```nolang
./dedupe.sh -d /path/to/folder [-x [-c { y | n }]] [ -h { md5 | sha256 }] [-q]

    -d /path/to/folder
        Exact or relative path to directory to check for dupes. Path must exist and
        be a directory.
    -x
        Enable duplicates deletion. It considers the first match to be the master
        file (not deleted), based on the sorted path/filename.
    -c { y | n }
        Enables deletion confirmation. Use with care, there is no warning when set
        to no confirmation. Defaults to "y" to prompt
    -h { md5 | sha256 }
        Select the hashing algorithm to use when comparing like files. Defaults to
        'md5'. Whatever option is chosen, the resuling *sum command needs to be available.
    -q
        Enables quiet mode; will not list ALL files with their hashes.
```

## <a name="files">Files</a>

The script includes the main shell script and a test-file generator.

### dedupe.sh

This is the main executable file.

### gen_test_files.sh

Generates 7 test files in a test_files folder (creates if it doesn't exist). Used to test the dedupe logic; files can be deleted as needed.
