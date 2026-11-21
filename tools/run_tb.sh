#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

MODE="${1:-run}"     # run | waves | select
FILE="${2:-}"        # relative path of the active editor file
STATE=.vscode/current_tb
mkdir -p .vscode

select_tb() {
    shopt -s nullglob
    local tbs=(tb/*.sv)
    if [[ ${#tbs[@]} -eq 0 ]]; then
        echo "No testbenches found in tb/"
        exit 1
    fi
    PS3="Select testbench (number): "
    select choice in "${tbs[@]}"; do
        if [[ -n "${choice:-}" ]]; then
            echo "$choice" > "$STATE"
            echo "Selected $choice"
            return 0
        fi
    done
}

# Explicit selection
if [[ "$MODE" == "select" ]]; then
    select_tb
    exit 0
fi

# Active file is a testbench -> remember it
if [[ "$FILE" == tb/*.sv ]]; then
    echo "$FILE" > "$STATE"
fi

# Nothing remembered (or the file was deleted) -> ask
if [[ ! -f "$STATE" ]] || [[ ! -f "$(<"$STATE")" ]]; then
    echo "No valid testbench remembered."
    select_tb
fi

TB=$(<"$STATE")
TOP=$(basename "$TB" .sv)
echo ">>> Testbench: $TB (top: $TOP)"

# Package first, then every other rtl file
RTL=(rtl/lc3_pkg.sv)
for f in rtl/*.sv; do
    if [[ "$f" != "rtl/lc3_pkg.sv" ]]; then
        RTL+=("$f")
    fi
done

if [[ "$MODE" == "waves" ]]; then
    rm -f waves.vcd
    verilator --timing --binary --trace -Wall "${RTL[@]}" "$TB" --top-module "$TOP"
    "./obj_dir/V$TOP"
    code -r waves.vcd
else
    verilator --timing --binary -Wall "${RTL[@]}" "$TB" --top-module "$TOP"
    "./obj_dir/V$TOP"
fi