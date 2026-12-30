# Blood REPL

Build with `pwsh -NoProfile -File .\build.ps1`. Pass `-Dev` for a development build. Use the current stable Blood toolchain. Keep the vendored regex sources, notices and digest in THIRD_PARTY_NOTICES.md together when upgrading.

The VM comes from anomalyco/psychoscript at `aebf7d674d4c1467d543d125d1b00e3827797ac8`. Preserve `src/repl.blood` inside that package and the corresponding `compiler.blood` and `vm.blood` changes. Top-level declarations reserve shared cells. The second operand of `OP_NEW_CELL` is their one-based index, with zero reserved for ordinary execution.

`--mcp` reads one JSON-RPC object per line. The CLI accepts an explicit script via `--file`. The default session can use data URLs but cannot access HTTP or the filesystem. Timeouts reset the session. Use `js_reset` or `:reset` at the code or source limit.

Every mode runs PsychoScript in Blood. Use `--allow-read` for trusted file reads and JS package imports, `--allow-write` for file reads and changes, `--allow-net` for HTTP, WebSockets, DNS, TCP and TLS, or `--modern` for both. Never retry failed code in another engine. The host checks permissions in `src/modern.blood`. Only `--allow-addons` enables native modules. It grants file reads and runs DLLs with full user privileges. Neither `--modern` nor `--allow-read` enables it. The MCP module search list survives a session reset.

Only `--allow-process` grants child processes full user privileges. Windows job objects own the child trees. `--allow-workers` starts two Blood worker threads with separate VMs, 10-second jobs and optional inherited file reads. Reset discards mailboxes and closes connections and jobs. Neither flag is implied by `--modern`.

TLS uses Windows Schannel. Servers take a public DER or PEM `cert` and use the matching current-user Microsoft Software Key Storage Provider key named by the host in `BLOOD_REPL_TLS_KEY`. Private key imports and trust overrides are unsupported.

Native startup lives in `vendor/psychoscript/src/node_nboot.blood`. Register native module names and callback ranges in `node_dispatch.blood` and public names in `node_nloader.blood`. Bare imports and `node:` imports share one module instance. The loader queries the host for MCP search paths at resolution time. The VM roots the import promise before calling the loader. Static imports need the namespace immediately.

Windows x64 Node-API addons call Blood exports. `build.ps1` reads `@export` from `src`, supplies LINK directives and reserves zeroed process state with the LLVM assembler. The VM thread switches fibers for reentrant native callbacks. DLLs remain loaded across resets. V8-bound extensions are unsupported.

The Blood libuv loop uses a Windows completion port. The host and addon pumps share `node_nloop.blood`. A resolver can be the last owner of its pending promise. Keep the packed promise ID in `prom_make_resolver_pair` and the native GC mark in sync.

HTTP fetch uses synchronous WinHTTP. HTTP/1 clients and servers use the session loop. WebSocket handshakes and I/O use asynchronous WinHTTP in `src/transport.blood`. Keep `libvcruntime` and `libcmt` first in the manifest with the linker directives in `build.ps1` to avoid a VCRUNTIME140.dll import.

`vendor/psychoscript/src/node_nintl.blood` builds Windows ICU requests for `src/intl.blood`. The segmenter holds a pointer after the call returns, so the UTF-16 buffer must outlive the iterator. A temporary FFI slice corrupts the first boundaries.

The CLI displays expression results. MCP uses explicit writes, console output and inline images and audio. `repl_execute` runs top-level `await` in an async frame so the timer queue can wait on its promise. Timers advance during submissions only.

Numeric loop promotion starts in the VM. The VM counts back edges, `hot_loop.blood` verifies arithmetic and `src/native.blood` emits Windows x64 code. The property and captured counter guards live in `loop_values.blood`. `histogram.blood`, `pure_calls.blood` and `array_leaves.blood` only handle verified bytecode. Preserve fallback for hooks, getters, nonnumeric inputs and callback side effects. Keep instructions register-only, preserve arithmetic order and check the VM budget between batches. Use `--no-jit` to compare the portable fallback.

`blood.metrics()` counts JIT iterations, fused iterations and kernel elements since reset. The native code cache is process-scoped and contains only arithmetic plans. The JavaScript heap and counters belong to one session.

Keep prefix-only built-ins such as `node:test` in `nl_names()` with the prefix. The loader strips it only when routing the native module. The SQLite host registry is main-thread only and must be cleared on every reset.

In native PsychoScript methods, `nd_get` roots object results on `vm.stack`. Keep callback lists separate from that stack to avoid invoking the same hook twice. Allocate constructor results with `vm_new_instance` before assigning their fields.

The REPL host bridge in `repl_host.blood` accepts individual strings, numbers and byte views. Pass certificate lists as separate byte arguments. Only the SQLite parameter path accepts nested values.
