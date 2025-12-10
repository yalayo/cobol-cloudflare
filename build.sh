set -e

mkdir -p build

# Step 1: Compile COBOL → C
cobc -C -O2 -o build/worker.c src/worker.cob

# Step 2: Compile C → WebAssembly using Emscripten
emcc build/worker.c \
	-o build/out.js \
	-O3 \
	-s INITIAL_MEMORY=64KB \
	-s TOTAL_STACK=10KB \
	-s ASSERTIONS=0 \
	-s ALLOW_MEMORY_GROWTH=1 \
	-s FILESYSTEM=0 \
	-s ENVIRONMENT='web'

# Step 3: Patch JS output and prepend pre.js
sed -i 's/import\.meta/({})/' build/out.js
echo "$(cat src/pre.js);$(cat build/out.js)" > build/out.js

echo "✅ Build complete: build/out.js and build/out.wasm"
