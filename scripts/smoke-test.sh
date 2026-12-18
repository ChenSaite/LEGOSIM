#!/usr/bin/env bash
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
src="$repo/interchiplet"
work=$(mktemp -d)
printf 'Smoke-test work directory: %s\n' "$work"

boost_headers=()
boost_library=()
if [[ -n "${BOOST_PREFIX:-}" ]]; then
    boost_headers=(-I "$BOOST_PREFIX/include")
    boost_library=(-L "$BOOST_PREFIX/lib" "-Wl,-rpath,$BOOST_PREFIX/lib")
fi

"${CXX:-g++}" -std=c++17 -pthread \
    "${boost_headers[@]}" \
    -I "$src/includes" \
    -I "$src/thirdparty/CLI11/include" \
    -I "$src/thirdparty/spdlog/include" \
    -I "$src/thirdparty/yaml-cpp/include" \
    "$src/srcs/interchiplet.cpp" \
    "$src/srcs/cmd_handler.cpp" \
    "$src"/thirdparty/yaml-cpp/src/*.cpp \
    "${boost_library[@]}" -lboost_filesystem \
    -o "$work/interchiplet"

cat > "$work/smoke.yml" <<'YAML'
phase1:
  - cmd: "/usr/bin/printf"
    args: ["%s\\n", "[INTERCMD] CYCLE 42"]
    log: "endpoint.log"
    is_to_stdout: false
    clock_rate: 1
phase2:
  - cmd: "/usr/bin/true"
    args: []
    log: "network.log"
    is_to_stdout: false
    clock_rate: 1
YAML

cd -- "$work"
export SIMULATOR_ROOT="$repo"
export BENCHMARK_ROOT="$work"
timeout 30s ./interchiplet smoke.yml -t 1 | tee smoke.log
grep -Fq 'Benchmark elapses 42 cycle.' smoke.log
grep -Fq 'End of Simulation' smoke.log
printf 'PASS: LEGOSim processed a 42-cycle report.\n'
