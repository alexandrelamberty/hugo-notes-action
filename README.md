# Notes Hugo Action

GitHub Action to transform my personal notes into [Hugo](https://gohugo.io/) content.

## What it does

It transform a tree structure into a flat one taking the parent folder for every `README.md`, copying the content except directories and, renaming the `README.md` into `index.md`

### Behavior and guarantees

- Creates the destination directory if it does not exist; fails fast when the source is missing or no notes are found.
- Skips hidden/system folders commonly present in repositories (`.git`, `.github`, `.vscode`) and prevents writing output inside the source tree to avoid recursion.
- Preserves nested assets for each note using `rsync`, excluding the `README.md` that becomes `index.md`.
- Avoids filename collisions by keeping each note (and its assets) in a dedicated folder named after its parent directory.

There is an example of the source structure:

```shell
└── notes
    ├── computer-sciences
    │   ├── formats
    │   │   └── html
    │   │       ├── intro.png
    │   │       └── README.md
    │   └── protocols
    │       └── grpc
    │           └── README.md
    ├── electrical-engineering
    │   └── bmp-180
    │       └── README.md
    └──...
```

and the output produced:

```shell
└── content
    ├── html
    │   ├── intro.png
    │   └── index.md
    ├── grpc
    │   └── index.md
    └── bmp-180
        └── index.md
```

## Example usage

```yaml
uses: alexandrelamberty/hugo-notes-action@master
with:
  source: 'notes'
  destination: 'content'
```

### Notes and constraints

- Ensure `destination` is not inside `source`; the action will fail to avoid recursive copies.
- Each note folder becomes a sibling under `destination` named after the note directory; choose unique note directory names to control output paths.
- The container installs `rsync`; no additional setup is required in the workflow.
