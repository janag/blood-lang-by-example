# Needs LLD 23+ for wasm linking (macOS: brew install lld).
# Set BLOOD_WASM_LD to your wasm-ld path. Without it, the Homebrew path is used
# if it exists, else wasm-ld from PATH.
export BLOOD_WASM_LD := env("BLOOD_WASM_LD", if path_exists("/opt/homebrew/opt/lld/bin/wasm-ld") == "true" { "/opt/homebrew/opt/lld/bin/wasm-ld" } else { "wasm-ld" })

# Lesson order comes from lessons.json, the same list the page uses.
lessons := `python3 -c "import json;print(*[l['slug'] for l in json.load(open('lessons.json'))])"`
port := "8099"

default:
    @just --list

# Test every lesson, then build it to wasm32-wasip1
build:
    #!/usr/bin/env sh
    set -eu
    for d in {{lessons}}; do
        (cd "$d" && blood test && blood build "$d.main" --target wasm32-wasip1 -o "$d.wasm")
    done

# Build, then serve the tour (port 8099)
serve: build
    python3 -m http.server {{port}}
