# Node compatibility

Windows x64 development build after 1.6.0-preview.3. Reference runtime Node.js 26.13.1.

## Measured coverage

All 59 public modules loaded. The inventory compares Object.keys(require(name)) and excludes module names beginning with an underscore. It preserves prefix-only names. Blood exposes all 1,401 reference names (100%). The development build adds 80 names since preview.3. The final 31 cover crypto (19), inspector and inspector/promises (3 each), tls (1) and v8 (5). This count measures names only.

## Runtime checks

A SQLite session tracked one insert, update and delete on a table with an integer primary key. Its changeset and patchset matched Node byte for byte. Node applied the changeset. ECDH generated the same shared secret as Node on P-256, P-384 and P-521. Local RSA checks covered signing, rejecting a changed message, verification and OAEP round trips. Node decoded an uncompressed Brotli stream from Blood.

Two local HTTP/2 exchanges exercised stream and request callbacks, including a 201 response with a custom header. A worker posted a message to the main thread. A forked cluster worker registered and exited with code 0. The hook sequence for Promise.resolve().then() matched Node, including parent initialization and settlement.

All three Argon2 variants matched Node for three input sets each. These included multiple lanes, associated data, a secret and a 68-byte tag. All eight named DH groups matched Node's primes. A modp14 exchange with Node produced identical shared bytes. Node verified a signature made with a temporary PKCS#12 RSA key in Blood. Blood decrypted an OAEP message from Node. A local TLS connection succeeded with a trusted certificate and failed with an empty trust list or the wrong hostname.

The inspector served discovery requests and answered a WebSocket heap query. A second exchange resumed a waiting debugger. A 4 MiB heap-limit check produced one parseable snapshot and one profile with --allow-write and no files without that grant.

These checks cover specific inputs. They do not measure Node conformance.

## Runtime-specific behavior

- child_process.fork and cluster.fork use the guarded process launcher. Their message channel uses standard streams. Node's full IPC protocol, handle transfer and cluster port sharing are unavailable.
- http2 uses the socket transport and supports static and literal HPACK fields. Huffman coding, the dynamic table and full flow control are unavailable. HTTPS negotiation is limited by Schannel support.
- HTTP proxy selection supports plain HTTP proxies with basic NO_PROXY matching. It does not handle HTTPS tunneling or proxy credentials.
- BoundSocket supports local binding and listening. The transferred wrapper moves ownership within one VM.
- Worker locks support shared and exclusive access. Message delivery uses Blood worker queues. An accepted post confirms enqueueing, not receipt by another thread.
- inspector and inspector/promises provide local sessions for expression evaluation, heap usage and selected Network and DOMStorage events. With --allow-net, open() also starts an IPv4 loopback endpoint for HTTP discovery and a small WebSocket Runtime subset. It handles enable, disable, getHeapUsage, getIsolateId and runIfWaitingForDebugger. Waiting is bounded to 500 pump cycles. Remote code evaluation and breakpoint debugging are unavailable.
- v8 uses PsychoScript heap measurements. Its snapshots show live objects, prototypes and object-valued properties. They omit other engine internals. CPU profiles sample instruction counts. Heap profiles sample collection boundaries. Coverage starts on the first takeCoverage call. Promise hooks cover explicit Promise construction, resolve, reject and then/catch chains. The GC profiler records up to 4,096 collections with live and freed object counts.
- Serialization supports a subset of the V8 version 15 format including ordinary objects, dense arrays, shared references, primitives and Buffers. Transferred buffers and specialized object types are unsupported. Depth is bounded at 128.
- wasi supplies argument, environment and random byte imports for supplied linear memory. It has no WebAssembly engine, descriptor table or filesystem imports.
- node:ffi requires --allow-addons. DynamicLibrary and dlopen load Windows libraries, resolve symbols and close handles on the main thread. Typed function bindings and callback registration are unsupported. Memory operations accept registered VM buffer addresses only. Buffer conversions copy data.
- node:sea implements the non-SEA case. Asset calls report ERR_NOT_IN_SINGLE_EXECUTABLE_APPLICATION.
- tls reads roots and cipher suites from Windows. Cipher names use Schannel spelling. setDefaultCACertificates replaces the in-memory client roots for new connections. It leaves the Windows store unchanged. The bundled Node CA set is unavailable.
- Argon2d, Argon2i and Argon2id run in Blood with limits of 256 MiB, 32 passes, 32 lanes and a 1,024-byte tag. Lanes run sequentially. Prime checks use Miller–Rabin with 16 rounds by default. Crypto callback forms do the computation on the calling thread and queue completion.
- Diffie–Hellman uses Windows CNG. Key generation and agreement depend on provider support for the chosen parameters. RSA KeyObjects support privateEncrypt and publicDecrypt with PKCS#1 padding and RSA-SVE encapsulation. setEngine selects the Windows RSA provider. setFips accepts only the current system policy and cannot enable FIPS mode.
- Certificate uses Crypt32 for signed challenges. PKCS#12 import supports temporary RSA keys on the main thread. The Windows provider retains each private key until session reset, with a limit of 64 imports. Private key export is unavailable.
- The v8 cache tag identifies the Blood runtime and its flags. getCppHeapStatistics reports managed heap measurements. setFlagsFromString recognizes GC tracing and a lower heap limit. Near-limit diagnostics use the VM's collection boundaries and require --allow-write for files.
- scrypt uses native Blood ROMix and Salsa20/8 with CNG-backed PBKDF2. The callback form computes synchronously and queues its callback. The maximum configurable memory limit is 256 MiB.

## Limits

- The VM and REPL use PsychoScript. Contexts share intrinsic objects and the session's permissions. Do not use them to isolate untrusted code. Each context retains state until reset. The stream REPL covers line input and basic commands.
- Timer callbacks advance while a submission is running. Await work that must finish before the CLI exits. Worker VMs have separate heaps. Transfer lists do not fully detach their inputs.
- HTTP uses the Windows transport. Agent bookkeeping and connection pooling differ from Node. TLS uses Schannel and the Windows trust store. Per-context CA overrides and ALPN options are unavailable. TLS servers need a certificate and a matching Windows key. No OpenSSL or V8 is bundled.
- DNS uses the system resolver. Custom DNS server settings do not route queries. Some record types return unsupported-operation errors.
- SQLite uses Windows winsqlite3 on the main thread. File databases require `--allow-write`. Iteration buffers rows. Large integer conversion can lose precision. Backup copies a database in one step. Custom target, progress and rate options are unsupported. Loadable extensions are disabled. Sessions compare rowid snapshots of existing main-schema tables with declared primary keys. They skip WITHOUT ROWID tables. Snapshot comparisons can be expensive and do not preserve every SQLite type or primary-key change.
- ZIP processing is in memory with a 64 MiB ceiling. ZipFile reads archives into memory. zipFiles accepts source and archive path pairs. Streaming entry creation and writable file archives are unavailable. Brotli emits uncompressed blocks and reads uncompressed and metadata blocks only. It rejects compressed blocks.
- Hash, HMAC and AES-CBC use Windows CNG. The cipher API supports 128, 192 and 256 bit AES-CBC keys. Other cipher modes are unavailable. The key helpers support a subset of Node formats. Generated RSA keys use CNG blobs. RSA supports PKCS#1 v1.5 signatures and OAEP encryption. PEM key conversion is unavailable. X509Certificate exposes selected fields and fingerprints.
- The test runner handles in-process cases. The active test context covers synchronous callbacks. LCOV formatting requires supplied coverage events. Reporter, mock and lifecycle behavior is partial. It does not provide Node's full command-line discovery, process isolation or coverage.
- Tracing forwards user timing entries to the `node.perf.usertiming` diagnostics channel. It does not write Chromium trace files. Process handle and request lists expose ID and kind snapshots.
- Windows x64 native add-ons require an explicit grant. Exported ABI names do not guarantee that a particular extension works.
