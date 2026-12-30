# Included source

Blood REPL includes two modified or bundled Blood packages. Both build from local paths.

- [PsychoScript](https://github.com/anomalyco/psychoscript/tree/aebf7d674d4c1467d543d125d1b00e3827797ac8) at `aebf7d674d4c1467d543d125d1b00e3827797ac8` supplies the ECMAScript VM. This tree includes local changes to compilation, persistent bindings, execution, native modules and host integration. [MIT license](vendor/psychoscript/LICENSE).
- [Blood regex](https://github.com/anomalyco/blood/tree/635fdfc3b31d20361847ba01d5da6d3fd8193937/pkg/regex) ships here as source from the Blood 0.0.27 package with digest `54204c1c41969a6255752a5650f2aa5bf2733712d3dc6b3936a5636b36481ef9`. [MIT license](vendor/regex/LICENSE), [Unicode license](vendor/regex/UNICODE-LICENSE.txt) and [Blood notices](vendor/regex/THIRD-PARTY-NOTICES.md).

The executable uses the Blood standard library and Windows system APIs. The included Blood notices cover the upstream distribution and may list components unused by this build.
