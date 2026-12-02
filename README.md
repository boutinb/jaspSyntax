jaspSyntax exposes the native JASP SyntaxInterface bridge to R.

It is the lower-level runtime layer used by JASP tooling to:

- parse module `Description.qml` metadata,
- resolve analysis QML files,
- replay QML option binding through the native Desktop option pipeline,
- load R data frames or saved `.jasp` datasets into native state,
- read saved `.jasp` analysis options as saved/QML-bound records or as
  backend/runtime options.

Saved `.jasp` options are read from the archive and then replayed through QML
when runtime options are requested. They are not a replacement for Desktop's
full archive/module upgrade workflow for old files.

Prefer the high-level helpers such as `readModuleDescription()`,
`readAnalysisOptionsFromQml()`, `readDefaultAnalysisOptions()`,
`readAnalysisOptionsFromJaspFile()`, `readAnalysisResultsFromJaspFile()`, and
`readDatasetFromJaspFile()` over the
raw native bridge calls.

The lower-level helpers (`parseQmlOptions()`, lifecycle controls, dataset-state
readers, column mapping helpers, and `nativeBridgeProvenance()`) are exported
for bridge integration and diagnostics. Treat them as experimental/native-facing
APIs; ordinary callers should stay on the high-level readers above. The raw
native bridge calls follow the SyntaxInterface ABI rather than a stable R API.

## JASP versions

The native library comes from a GitHub release of this repository, built by the
`Build SyntaxInterface Libraries` workflow from a jasp-desktop ref. `configure`
downloads the release named in its `GITHUB_RELEASE_TAG` line; set the
`JASPSYNTAX_RELEASE_TAG` environment variable to install with another one.
The workflow uploads to `release_tag`: it creates that release, or overwrites
the libraries of an existing one. Left empty, it is the jasp-desktop tag when
`jasp_desktop_ref` is one, else `v<JASP version>.<short jasp-desktop SHA>`,
with `beta.` before the SHA for `development` (e.g. `v1.0.beta.3af0454`).

Every full build points `configure` at the new release on the git tag of that
release, so `jasp-stats/jaspSyntax@<tag>` gives R code and libraries that belong
together. The installed package records the jasp-desktop commit the library was
built from (`nativeBridgeProvenance()`).

The two branches follow JASP:

- `development` (the default branch) goes with jasp-desktop `development`. A
  build of jasp-desktop `development`, run from this branch, makes the new
  release the default of its `configure` (`update_configure: auto`; `yes` or
  `no` override that). jaspTools and the module unit tests install jaspSyntax
  from here (`jasp-stats/jaspSyntax@development`).
- `master` goes with the current JASP release; R-universe builds it, so
  `install.packages("jaspSyntax", repos = "https://jasp-stats.r-universe.dev")`
  gives the jaspSyntax of that release. It only changes when JASP is released.

When JASP is released, run the workflow from `development` with
`jasp_desktop_ref` set to the jasp-desktop tag of that version (e.g. `v0.99.1`;
`release_tag` then defaults to the same name) and `update_configure: release`. The
workflow merges `development` (with a `configure` that downloads this release)
into `master`, a conflict going to `development`, raises the Version so
R-universe publishes it, and puts the tag on that `master` commit. When the R
code of `development` no longer fits that version, run it from a
`release/<version>` branch instead.

`jaspTools::setupJaspTools(jaspVersion = "<tag>")` installs jaspSyntax at that
tag and takes the html files and data sets from that jasp-desktop commit.
