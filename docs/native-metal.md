# Running this fork with Metal

Apply the matching framework changes to the standalone checkout and set
RT32_FRAMEWORK in the shell that runs setup and build. Once the framework
changes are committed, the game submodule can instead be pinned to that commit.
This patch does not change the pinned submodule revision.

```sh
brew install glslang spirv-cross
export RT32_FRAMEWORK="$HOME/Projects/Recomp-Framework"
cd "$HOME/Projects/bioshock-infinite-recomp"
./setup.sh && ./build_app.sh && bash scripts/play_native.sh
```

The launcher refuses bundles directly linked to Apple's OpenGL framework.
It writes a separate logs/native-*.log and prints the final lines after a
nonzero exit. Look for [metal-native], [metal-link] and [metal-frame].
The frame fields draws and presented refer to Metal command encoding and
drawable submission. The old comparison and replacement modes are absent.
See mac32/NATIVE_METAL.md in the framework checkout for limitations.
