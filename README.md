<div align="center">

<img src="docs/hero.svg" alt="Blood REPL — JavaScript that remembers where you left off" width="820">

**A JavaScript REPL and MCP server written in [Blood](https://blood-lang.org).**<br>
One Windows executable. No Node.js installation or npm packages required.

[**Download for Windows x64**](https://github.com/leviathofnoesia/blood-repl/releases/download/v1.6.0-preview.3/blood-repl-1.6.0-preview.3-windows-x64.zip) · [SHA-256](https://github.com/leviathofnoesia/blood-repl/releases/download/v1.6.0-preview.3/blood-repl-1.6.0-preview.3-windows-x64.zip.sha256) · [Quick start](#quick-start) · [MCP](#connect-an-mcp-client) · [Permissions](#permissions) · [Compatibility](#compatibility)

</div>

![One session. The first two calls to next() return 1 and 2. The next two return 3 and 4, which add up to 7.](docs/session.svg)

## Quick start

**Experimental preview** · [1.6.0-preview.3](https://github.com/leviathofnoesia/blood-repl/releases/tag/v1.6.0-preview.3) · Windows x64 with x86-64-v3 support (including AVX2).

Unzip the download, open PowerShell in that folder and run `.\blood-repl.exe`. Paste these lines one at a time.

~~~js
let n = 0; const next = () => ++n
next()                       // 1
next()                       // 2
blood.sum([next(), next()])  // 7
~~~

The closure keeps its counter between submissions. The last line calls it twice more, so Blood adds 3 and 4. Use `:reset` to clear the session or `:quit` to exit.

For a one-off calculation or a script, put flags before the mode. Passing a script path lets the host read that script.

~~~powershell
.\blood-repl.exe -e 'blood.sum([2, 3, 5])'
.\blood-repl.exe -e 'console.log(require("node:path").basename("src/main.blood"))'
.\blood-repl.exe --file .\script.js
~~~

## Connect an MCP client

Point your client at the executable with `--mcp`. For clients that use an `mcpServers` object, replace the example path with your own.

~~~json
{
  "mcpServers": {
    "blood-repl": {
      "command": "C:\\Tools\\blood-repl.exe",
      "args": ["--mcp"]
    }
  }
}
~~~

The server reads newline-delimited JSON-RPC over stdio. Send `code` and an optional `timeout_ms` to the `js` tool. Use `console.log` or `nodeRepl.write` for output. The session keeps variables and closures until you call `js_reset` or a submission times out.


## Permissions

Run trusted code only. Permission switches limit host operations but provide no OS isolation. By default, scripts cannot read files, make network requests or spawn programs.

| Switch | Access |
| --- | --- |
| `--allow-read` | File reads and package imports |
| `--allow-write` | File reads, changes and deletion |
| `--allow-net` | Network requests, DNS and sockets |
| `--modern` | File reads and network access |
| `--allow-workers` | Two worker VMs |
| `--allow-process` | Child programs with your privileges and environment access |
| `--allow-addons` | File reads and trusted native DLLs with your privileges |

A reset cannot undo external changes or unload native DLLs. Use a separate OS account for stronger isolation. `--no-jit` disables native loop acceleration.

## Build from source

Use Windows x64, the current stable Blood compiler, PowerShell 7, LLVM clang and the Visual Studio x64 build tools with a Windows SDK. Run from a shell with the MSVC linker available.

~~~powershell
blood check --offline --all-errors
blood lint
pwsh -NoProfile -File .\build.ps1
.\blood-repl.exe --version
~~~

The compiler reads both bundled packages from this checkout. The build uses clang's assembler for a zeroed storage block and links Windows system libraries. No package download is needed. Pass `-Dev` to the build script for a development executable. Run `pwsh -NoProfile -File .\package-release.ps1` after a release build to create the ZIP and SHA-256 file in `dist`.

## Compatibility

Blood REPL uses PsychoScript and native Blood modules. Version fields identify the compatibility target. The preview.3 download includes 1,321 of Node.js 26.13.1’s 1,401 enumerable exports. The development build loads all 59 public modules and includes all 1,401 reference exports. Some features are partial. See [the compatibility notes](COMPATIBILITY.md) before using Node packages. Timers advance during submissions. Native extensions must use the supported Node-API surface. V8-bound add-ons cannot run.

## License

[MIT](LICENSE) © 2026 Leviath. See [third-party notices](THIRD_PARTY_NOTICES.md) for the bundled sources.
