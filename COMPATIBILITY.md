# Node compatibility

Windows x64 preview 1.6.0-preview.3. Reference runtime Node.js 26.13.1.

## Measured coverage

All 59 public modules loaded. The inventory compares Object.keys(require(name)) and excludes module names beginning with an underscore. It preserves prefix-only names. Blood exposes 1,321 of 1,401 reference exports (94.3%). This release added 29 of the 109 previously missing names. The 80 remaining names are listed below. Export presence does not establish behavioral parity.

## Runtime checks

All 17 selected comparisons matched Node. They covered DLL handles and symbol lookup, Windows trust and cipher discovery, startup snapshot state, heap code statistics, object counts, GC profiling, serialization and scrypt. Three additional fixtures produced identical serialized bytes and decoded in both directions. These checks are not a Node conformance suite.

Local checks covered inspector events, network resources, DOM storage, heap snapshot record counts, denial of file writes without --allow-write and denial of DLL loading without --allow-addons.

## Runtime-specific behavior

- cluster supports primary settings, setup events and disconnect callbacks. Forking and worker IPC are unavailable.
- http2 packs and unpacks SETTINGS frames. It has no HTTP/2 client or server transport.
- inspector and inspector/promises provide local sessions for expression evaluation, heap usage and selected Network and DOMStorage events. These are local notifications. No remote debugger is available.
- v8 uses PsychoScript heap measurements. Its snapshots show live objects, prototypes and object-valued properties. They omit other engine internals. The GC profiler records up to 4,096 collections with live and freed object counts.
- Serialization supports a subset of the V8 version 15 format including ordinary objects, dense arrays, shared references, primitives and Buffers. Transferred buffers and specialized object types are unsupported. Depth is bounded at 128.
- wasi supplies argument, environment and random byte imports for supplied linear memory. It has no WebAssembly engine, descriptor table or filesystem imports.
- node:ffi requires --allow-addons. DynamicLibrary and dlopen load Windows libraries, resolve symbols and close handles on the main thread. Typed function bindings and callback registration are unsupported. Memory operations accept registered VM buffer addresses only. Buffer conversions copy data.
- node:sea implements the non-SEA case. Asset calls report ERR_NOT_IN_SINGLE_EXECUTABLE_APPLICATION.
- tls reads roots and cipher suites from Windows. Cipher names use Schannel spelling. The bundled Node CA set and custom trust configuration are unavailable.
- scrypt uses native Blood ROMix and Salsa20/8 with CNG-backed PBKDF2. The callback form computes synchronously and queues its callback. The maximum configurable memory limit is 256 MiB.

## Missing enumerable names

- `child_process` (2) — `_forkChild`, `fork`
- `cluster` (2) — `Worker`, `fork`
- `crypto` (35) — `argon2`, `argon2Sync`, `checkPrime`, `checkPrimeSync`, `createDiffieHellman`, `createDiffieHellmanGroup`, `createECDH`, `createSign`, `createVerify`, `diffieHellman`, `generatePrime`, `generatePrimeSync`, `getCurves`, `getDiffieHellman`, `parsePKCS12`, `generateKeyPair`, `generateKeyPairSync`, `privateDecrypt`, `privateEncrypt`, `publicDecrypt`, `publicEncrypt`, `sign`, `setEngine`, `getFips`, `setFips`, `verify`, `encapsulate`, `decapsulate`, `Certificate`, `DiffieHellman`, `DiffieHellmanGroup`, `ECDH`, `Sign`, `Verify`, `X509Certificate`
- `http` (2) — `_connectionListener`, `setGlobalProxyFromEnv`
- `http2` (6) — `connect`, `createServer`, `createSecureServer`, `performServerHandshake`, `Http2ServerRequest`, `Http2ServerResponse`
- `inspector` (3) — `open`, `close`, `waitForDebugger`
- `inspector/promises` (3) — `open`, `close`, `waitForDebugger`
- `net` (3) — `_createServerHandle`, `_TransferredBoundSocket`, `BoundSocket`
- `tls` (3) — `getCertificateCompressionAlgorithms`, `setDefaultCACertificates`, `checkServerIdentity`
- `v8` (10) — `cachedDataVersionTag`, `getCppHeapStatistics`, `setFlagsFromString`, `takeCoverage`, `stopCoverage`, `promiseHooks`, `setHeapSnapshotNearHeapLimit`, `setHeapProfileNearHeapLimit`, `startCpuProfile`, `startHeapProfile`
- `worker_threads` (2) — `postMessageToThread`, `locks`
- `zlib` (8) — `BrotliCompress`, `BrotliDecompress`, `brotliCompress`, `brotliCompressSync`, `brotliDecompress`, `brotliDecompressSync`, `createBrotliCompress`, `createBrotliDecompress`
- `node:sqlite` (1) — `Session`

## Limits

- The VM and REPL use PsychoScript. Contexts share intrinsic objects and the session's permissions. Do not use them to isolate untrusted code. Each context retains state until reset. The stream REPL covers line input and basic commands.
- Timer callbacks advance while a submission is running. Await work that must finish before the CLI exits. Worker VMs have separate heaps. Transfer lists do not fully detach their inputs.
- HTTP uses the Windows transport. Agent bookkeeping and connection pooling differ from Node. TLS uses Schannel and the Windows trust store. This build rejects custom trust and ALPN options. TLS servers need a certificate and a matching Windows key. No OpenSSL or V8 is bundled.
- DNS uses the system resolver. Custom DNS server settings do not route queries. Some record types return unsupported-operation errors.
- SQLite uses Windows winsqlite3 on the main thread. File databases require `--allow-write`. Iteration buffers rows. Large integer conversion can lose precision. Backup copies a database in one step. Custom target, progress and rate options are unsupported. Loadable extensions are disabled.
- ZIP processing is in memory with a 64 MiB ceiling. ZipFile reads archives into memory. zipFiles accepts source and archive path pairs. Streaming entry creation, writable file archives and Brotli are unavailable.
- Hash, HMAC and AES-CBC use Windows CNG. The cipher API supports 128, 192 and 256 bit AES-CBC keys. Other cipher modes are unavailable. The key helpers support a subset of Node formats. PEM wrappers do not provide OpenSSL key conversion or asymmetric operations.
- The test runner handles in-process cases. The active test context covers synchronous callbacks. LCOV formatting requires supplied coverage events. Reporter, mock and lifecycle behavior is partial. It does not provide Node's full command-line discovery, process isolation or coverage.
- Tracing forwards user timing entries to the `node.perf.usertiming` diagnostics channel. It does not write Chromium trace files. Process handle and request lists expose ID and kind snapshots.
- Windows x64 native add-ons require an explicit grant. Exported ABI names do not guarantee that a particular extension works.
