# Blood REPL

Run JavaScript from a Windows terminal or an MCP client. A session keeps variables and closures between submissions. The executable uses PsychoScript and native Blood modules. It runs without a Node installation, npm packages or a separate JavaScript engine.

**Experimental · Windows x64**. [Download the preview and SHA-256 checksum](https://github.com/leviathofnoesia/blood-repl/releases/tag/v1.6.0-preview.3). The prebuilt executable targets x86-64-v3 (including AVX2). This is a partial Node compatibility layer. The version fields exposed to scripts describe the compatibility target. They do not mean Node or V8 is running.

## Try it

Unzip the Windows release and run these commands in PowerShell.

~~~powershell
.\blood-repl.exe -e 'blood.sum([2, 3, 5])'
.\blood-repl.exe -e 'console.log(require("node:path").basename("src/main.blood"))'
.\blood-repl.exe
~~~

Enter one submission per line. Try `let n = 1; const next = () => ++n`, then `next()` twice. Use `:reset` to clear the session and `:quit` to exit. For a script use `--file path\to\script.js`. Flags go before the mode. An explicit script argument lets the host read that script.

Use `--mcp` for newline-delimited JSON-RPC over stdio. Set your client's command to the absolute path of the executable and its arguments to `["--mcp"]`. The `js` tool accepts `code` and an optional `timeout_ms`. Use `console.log` or `nodeRepl.write` for output. Use `js_reset` for a fresh session. A timeout resets the session.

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

Against Node.js 26.13.1, all 59 public modules load and 1,321 of 1,401 enumerable exports are present. Some features are partial. See [the compatibility notes and 80 missing exports](COMPATIBILITY.md) before using Node packages. Timers advance during submissions. Native extensions must use the supported Node-API surface. V8-bound add-ons cannot run.

## License

[MIT](LICENSE) © 2026 Leviath. See [third-party notices](THIRD_PARTY_NOTICES.md) for the bundled sources.
