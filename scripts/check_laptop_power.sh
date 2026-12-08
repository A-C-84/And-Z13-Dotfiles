#!/bin/sh

# Diagnostica del power management su laptop AMD.
# Da usare in combinazione con powertop.

echo "===== CPU ====="
cat /sys/devices/system/cpu/cpu*/cpufreq/scaling_driver 2>/dev/null | uniq
cat /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor 2>/dev/null | uniq
cat /sys/devices/system/cpu/cpu*/cpufreq/energy_performance_preference 2>/dev/null | uniq

echo "===== GPU ====="
cat /sys/class/drm/card*/device/power_dpm_force_performance_level 2>/dev/null

echo "===== GPU ABM ====="
cat /sys/class/drm/card*/device/amdgpu/panel_power_savings 2>/dev/null

echo "===== Platform ====="
cat /sys/firmware/acpi/platform_profile 2>/dev/null

echo "===== Radio devices ====="
rfkill
