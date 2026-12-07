
#
# Problem Immich AI crashed: Why It Crashed (Fact)
#
# - llvm-22.0.0-rocm.drv in Nixpkgs explicitly sets NIX_CFLAGS_COMPILE = " -march=skylake -mtune=znver3" to optimize ROCm builds for modern CPUs.
# - '-march=skylake' allows GCC to emit AVX2, BMI1/BMI2, FMA, and MOVBE instructions across the binary—including inside static initializers like 'llvm::xxh3_64bits'.
# - Your nyxora CPU (Intel Xeon E5-2690 v2, Ivy Bridge-EP) supports AVX1, not AVX2 or BMI1/BMI2, so loading libLLVM.so.22.0 immediately triggers SIGILL (trap invalid opcode).
#

#
# Solution Options
#
# Option 1: Workaround for immich-machine-learning, zero-rebuild, immediate result
#   ...
#
# Option 2: Rebuild ROCM packages specific for this old CPU, big-rebuild, significan CPU time and disk space
#   ...
#
# Suggestion: Use Option 1 (OCL_ICD_VENDORS = "/var/empty" or disabling hardware.amdgpu.opencl.enable)
# Do not using this (Option 2) solution option unless you actively run ROCm compute workloads on nyxora, because
# rebuilding 'rocmPackages.llvm' from source will takes significant CPU time and disk space.
#

# Example path in your repo: hosts/nyxora/default.nix (or an overlay module imported by nyxora)
{
  nixpkgs.overlays = [
    (final: prev: {
      rocmPackages = prev.rocmPackages.overrideScope (rocmFinal: rocmPrev: {
        llvm = rocmPrev.llvm.overrideScope (llvmFinal: llvmPrev: {
          llvm = llvmPrev.llvm.overrideAttrs (old: {
            NIX_CFLAGS_COMPILE = builtins.replaceStrings
              [ "-march=skylake" "-mtune=znver3" ]
              [ "-march=ivybridge" "-mtune=ivybridge" ]
              (old.NIX_CFLAGS_COMPILE or "");
          });
        });
      });
    })
  ];
}
