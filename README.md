<h1 align="center">Parser-Bashed</h1>
<p align="center">A TOML parser build from scratch in bash, that features lexical analysis, structured data parsing and syntax validation.</p>


## Installation and Setup
**Requirements:** Bash 4.2 or newer and Linux, macOS, WSL, or compatible Bash environment

<ins>**Installation:**</ins>
```bash
git clone --branch v1.0 --single-branch https://github.com/Shaurya-ey/Parser-Bashed.git
cd Parser-Bashed

chmod +x src/main.sh
```
OR
1. Download the Source code(zip) file of the latest release.
2. Extract the zip file in your local environment.
3. Open the terminal in that environment.

   
<ins>**Running the parser:**</ins>
Run the parser with an TOML file:
```bash
./src/main.sh examples/ex.toml
```
To validate the TOML file:
```bash
./src/main.sh --validate examples/ex.toml
```
To get help:
```bash
./src/main.sh --help
```
