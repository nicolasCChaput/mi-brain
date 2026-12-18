# MI-BRAIN

## Building and Running MI-Brain on Linux and macOS for Developpement

Medical imaging application based on ``MITK 2026.06``, focused on diffusion MRI 
and tractography visualisation and interaction.

Based on code originally developed at [Imeka Solutions Inc](https://imeka.ca/).

---

### 1. Prerequisites

Both platforms:

- **CMake** ≥ 3.18
- **Ninja**
- **Git**
- **Qt 6** (installed with the [Qt online installer](https://www.qt.io/development/download-qt-installer-oss), requires sudo)
- A C++17 compiler

See this [MITK page](https://docs.mitk.org/2026.06/BuildInstructionsPage.html)
for the details.
MI-Brain has the exact same requirements as ``MITK 2026.06``.

---

### 2. Get the sources

Put the three repositories next to each other, for example in `~/my_mibrain_env`:

```sh
mkdir -p ~/my_mibrain_env && cd ~/my_mibrain_env
git clone https://github.com/MITK/MITK # v2026.06
git clone https://github.com/imeka/mi-brain
git clone https://github.com/tee-ar-ex/trx-cpp
cd MITK
git checkout v2026.06
```

---

### 3. Configure

Use a build directory **outside** the MITK source tree:

```sh
mkdir -p ~/my_mibrain_env/MITK-superbuild && cd ~/my_mibrain_env/MITK-superbuild
```

#### **macOS**

```sh
cmake -G Ninja ../MITK \
  -D CMAKE_BUILD_TYPE=Release \
  -D MITK_BUILD_CONFIGURATION=WorkbenchReleaseNoPython \
  -D BUILD_TESTING:BOOL=OFF \
  -D MITK_EXTENSION_DIRS=/path/to/my_mibrain_env/mi-brain \
  -D MIBRAIN_TRX_CPP_DIR=/path/to/my_mibrain_env/trx-cpp \
  -D Qt6_DIR=/path/to/Qt/6.11.3/macos/lib/cmake/Qt6 \
  -D CMAKE_OSX_ARCHITECTURES=arm64 \
  -D CMAKE_OSX_DEPLOYMENT_TARGET=26.0
```

Use `x86_64` for `CMAKE_OSX_ARCHITECTURES` on Intel Macs. Lower `CMAKE_OSX_DEPLOYMENT_TARGET` if the app must run on older macOS versions.

#### **Linux**

```sh
cmake -G Ninja ../MITK \
  -D CMAKE_BUILD_TYPE=Release \
  -D MITK_BUILD_CONFIGURATION=WorkbenchReleaseNoPython \
  -D BUILD_TESTING:BOOL=OFF \
  -D MITK_EXTENSION_DIRS=/path/to/my_mibrain_env/mi-brain \
  -D MIBRAIN_TRX_CPP_DIR=/path/to/my_mibrain_env/trx-cpp \
  -D Qt6_DIR=/path/to/Qt/6.11.3/gcc_64/lib/cmake/Qt6
```

Notes:

- `MIBRAIN_TRX_CPP_DIR` is **required**. Configuration fails if it
  doesn't point to a trx-cpp checkout. trx-cpp is compiled statically into
  the `FiberBundle` module and uses ITK's Eigen.
- `MITK_BUILD_APP_MIBrain` is `ON` by default once the extension is found.
  `MITK_BUILD_APP_Workbench` stays on too, so you also get `MitkWorkbench`.
  This is useful for development. For a package that only contains
  MI-Brain, use the `MIBrainRelease` configuration (see
  [Package](#package-standalone-redistributable)).

---

### 4. Build

From the superbuild directory:

```sh
cd ~/my_mibrain_env/MITK-superbuild
ninja
```

The first build downloads and compiles all dependencies. 
After that, **when you change only MI-Brain or MITK code, rebuild from the inner MITK build directory, which is much faster**:

```sh
cd ~/my_mibrain_env/MITK-superbuild/MITK-build
ninja
```

---

### 5. Run from the build tree

#### **macOS**

```sh
open ~/my_mibrain_env/MITK-superbuild/MITK-build/bin/MI-Brain.app
```

#### **Linux**

```sh
~/my_mibrain_env/MITK-superbuild/MITK-build/bin/MI-Brain
```

Use a package (below) if you need a standalone copy.

---

## Package (standalone, redistributable)

Build packages in a **separate** superbuild directory configured with
`MITK_BUILD_CONFIGURATION=MIBrainRelease`
(`CMake/BuildConfigurations/MIBrainRelease.cmake`). Compared to the
development build, it:

- does not build `MitkWorkbench`, so the package only contains MI-Brain;
- only builds the MITK plug-ins that MI-Brain loads. MITK copies every
  plug-in it builds into the package, so the development build would
  also ship MatchPoint, pharmacokinetics, DICOM browser and other unused
  plug-ins.

MITK's core libraries, VTK, ITK, CTK, DCMTK and Qt are still bundled:
MI-Brain links against them and cannot run without them.

Use the configure command from step 3 with a different build directory and
configuration, for example on macOS:

```sh
mkdir -p ~/my_mibrain_env/MITK-release && cd ~/my_mibrain_env/MITK-release
cmake -G Ninja ../MITK \
  -D CMAKE_BUILD_TYPE=Release \
  -D MITK_BUILD_CONFIGURATION=MIBrainRelease \
  -D BUILD_TESTING:BOOL=OFF \
  -D MITK_EXTENSION_DIRS=/path/to/my_mibrain_env/mi-brain \
  -D MIBRAIN_TRX_CPP_DIR=/path/to/my_mibrain_env/trx-cpp \
  -D Qt6_DIR=/path/to/Qt/6.11.3/macos/lib/cmake/Qt6 \
  -D CMAKE_OSX_ARCHITECTURES=arm64 \
  -D CMAKE_OSX_DEPLOYMENT_TARGET=26.0
ninja
cd MITK-build
ninja package
```

Keep this directory separate from your development build: the
configuration writes its choices to the CMake cache, and switching back to
`WorkbenchReleaseNoPython` in the same directory does not turn the
Workbench and the other plug-ins back on.

- **macOS:** produces `MI-Brain-macos-<deployment target>-<arch>.dmg`
  containing `MI-Brain.app`. Open the `.dmg`, drag `MI-Brain.app` to
  Applications and start it from there. This step is slow: `macdeployqt`
  runs `otool` on every bundled library (several hundred), so expect a long
  wait that looks like nothing is happening.
- **Linux:** produces `MI-Brain-<distribution>-x86_64.tar.gz` in
  `MITK-build`. Extract it and start `MI-Brain.sh` from the extracted
  folder. The script sets up the library path for you.

The package name and metadata come from
`Applications/MI-Brain/CPackOptions.cmake`. MITK only reads that file when
MI-Brain is the only enabled app, so a package built from the development
configuration is still named `MITK-…` and contains `MitkWorkbench.app`
too.

  ---

## Troubleshooting

| Symptom | Cause / fix |
|---|---|
| `trx-cpp not found. Set MIBRAIN_TRX_CPP_DIR …` | Set it in the initial cache file (step 3), or run `cmake . -D MIBRAIN_TRX_CPP_DIR=/path/to/trx-cpp` inside `MITK-build`. Passing it to the outer superbuild has no effect. |
| `Manually-specified variables were not used by the project: MIBRAIN_TRX_CPP_DIR` | Expected when passed to the outer superbuild. See the row above. |
| `Cannot specify link libraries for target "FiberBundle" which is not built by this project` | OpenMP is missing, so MITK skipped `FiberBundle`. Use `WorkbenchReleaseNoPython` on macOS, set `MITK_USE_OpenMP=ON`, and `export OpenMP_ROOT=/opt/homebrew/opt/libomp` before running `cmake`. |
| `org_mitk_gui_qt_pythonenvironments is missing requirements` | Leftover from a Python configuration. Run `cmake . -D MITK_BUILD_org.mitk.gui.qt.pythonenvironments=OFF` in `MITK-build`. |
| Hundreds of `non-portable path to file … specified path differs in case` errors (macOS) | CMake was run once from `/users/...` and once from `/Users/...`. In both `CMakeCache.txt` files, replace `/users/<you>` with `/Users/<you>`, then rerun `cmake .` in the superbuild folder and in `MITK-build`. |
| Packaging log shows `ERROR: Cannot resolve rpath "@rpath/QtSerialPort…"`, `libmimerapi.dylib`, or `… .provisioning: is not an object file` | Harmless messages from `macdeployqt`. The `codesign verification error` lines are fixed too: MITK re-signs the app(s) at the end of packaging. |
| A package built with `MIBrainRelease` still contains `MitkWorkbench.app` or unused plug-ins | The build directory was configured with another configuration first, and some settings stayed in the cache. Use a fresh build directory, or run `cmake . -D MITK_BUILD_APP_Workbench=OFF` in the superbuild folder and in `MITK-build`. |
| MI-Brain fails to start with a missing `org.mitk.…` plug-in after adding one to `Applications/MI-Brain/CMakeLists.txt` | Add the new MITK plug-in to `MITK_CONFIG_PLUGINS` in `CMake/BuildConfigurations/MIBrainRelease.cmake` too. |
| CMake can't find Qt | Pass `-D Qt6_DIR=<Qt install>/lib/cmake/Qt6`. |
| `ninja package` seems stuck on macOS | Usually `macdeployqt` is still working. Check with `ps aux \| grep otool`: new `otool` processes mean it is making progress. |
| App starts with no MI-Brain views | Check that `bin/MI-Brain.provisioning` exists and that you launched the app from `bin/`. |