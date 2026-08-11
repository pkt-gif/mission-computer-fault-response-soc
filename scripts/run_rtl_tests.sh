#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "${script_dir}/.." && pwd)"
result_dir="${repo_root}/build/test-results/rtl"
soc_test_tmp="$(mktemp -d /tmp/mission-soc-rtl.XXXXXX)"

trap 'rm -rf "${soc_test_tmp}"' EXIT
mkdir -p "${result_dir}"

run_case() {
    local case_name="$1"
    local top_name="$2"
    local expected="$3"
    shift 3

    local case_dir="${soc_test_tmp}/${case_name}"
    local log_file="${result_dir}/${case_name}.log"
    mkdir -p "${case_dir}"

    (
        cd "${case_dir}"
        xvlog "$@"
        xelab "${top_name}" -s "${case_name}_sim"
        xsim "${case_name}_sim" -R --log "${log_file}"
    )

    if ! grep -Fq "${expected}" "${log_file}"; then
        echo "[FAIL] ${case_name}: expected marker not found" >&2
        exit 1
    fi

    echo "[PASS] ${case_name}"
}

eval_rtl="${repo_root}/rtl/common/eval_tick_generator.v"
heartbeat_rtl="${repo_root}/rtl/heartbeat_monitor/heartbeat_monitor.v"
fault_core="${repo_root}/rtl/fault_manager/fault_manager_core.v"
fault_axi="${repo_root}/rtl/fault_manager/fault_manager_axi.v"
safety_core="${repo_root}/rtl/safety_controller/safety_controller_core.v"
safety_axi="${repo_root}/rtl/safety_controller/safety_controller_axi.v"

run_case eval_tick tb_eval_tick_generator \
    "checks = 5, errors = 0" \
    "${eval_rtl}" "${repo_root}/tb/tb_eval_tick_generator.v"

run_case heartbeat_core tb_heartbeat_monitor_core \
    "ALL 3-CHANNEL HEARTBEAT CORE TESTS PASSED" \
    "${heartbeat_rtl}" "${repo_root}/tb/tb_heartbeat_monitor.v"

run_case heartbeat_axi tb_heartbeat_monitor_axi \
    "ALL HEARTBEAT AXI4-LITE TESTS PASSED" \
    "${heartbeat_rtl}" "${repo_root}/tb/tb_heartbeat_monitor.v"

run_case fault_manager_core tb_fault_manager_core \
    "checks = 4146, errors = 0" \
    "${fault_core}" "${repo_root}/tb/tb_fault_manager_core.v"

run_case fault_manager_axi tb_fault_manager_axi \
    "checks = 73, errors = 0" \
    "${fault_core}" "${fault_axi}" "${repo_root}/tb/tb_fault_manager_axi.v"

run_case safety_controller_core tb_safety_controller_core \
    "ALL TESTS PASSED: 총 44개 검증 통과" \
    "${safety_core}" "${repo_root}/tb/tb_safety_controller_core.v"

run_case safety_controller_axi tb_safety_controller_axi \
    "ALL TESTS PASSED: 총 64개 검증 통과" \
    "${safety_core}" "${safety_axi}" \
    "${repo_root}/tb/tb_safety_controller_axi.v"

run_case mission_soc_integration tb_mission_soc_top \
    "MISSION SoC INTEGRATION : checks = 61, errors = 0" \
    "${eval_rtl}" "${heartbeat_rtl}" "${fault_core}" "${fault_axi}" \
    "${safety_core}" "${safety_axi}" "${repo_root}/tb/tb_mission_soc_top.v"

echo "RTL verification complete: 4,533 checks / 0 errors"
echo "Logs: ${result_dir}"
