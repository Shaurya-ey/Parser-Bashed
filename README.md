<h1 align="center">Parser-Bashed</h1>
<p align="center">A TOML parser build from scratch in bash, that features lexical analysis, structured data parsing and syntax validation.</p>

---

## Installation and Running Guide
### Installation:
1. Download the Source code (zip) archive from this release.
2. Extract the archive.
3. Open a terminal inside the extracted directory.

OR

Clone the repository:
```console
git clone --branch v1.0 --single-branch https://github.com/Shaurya-ey/Parser-Bashed.git
cd Parser-Bashed
```
Make the script executable:
```console
chmod +x src/main.sh
```

---

### Running the parser:

Display the parsed structure:
```console
./src/main.sh examples/ex.toml
```

Validate a TOML file:
```console
./src/main.sh --validate examples/ex.toml
```

Display available options:
```console
./src/main.sh --help
```


## Requirements
- Bash 4.2 or newer
- Linux, macOS, WSL, or compatible Bash environment
