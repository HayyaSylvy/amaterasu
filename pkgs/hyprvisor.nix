
{
  lib,
  stdenv,
  fetchFromGitHub,
  kernel,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "cpuid-fault-emulation";
  version = "0.1";

  src = fetchFromGitHub {
    owner = "dnmodder";
    repo = "cpuid-fault-emulation";
    rev = "v${finalAttrs.version}";
    hash = "sha256-ZpYY5EC1GPyTFyuYq3uY3a6OXlMeHrj/N8rdkPaDFyQ=";
  };

  hardeningDisable = [
    "pic"
    "format"
  ];

  nativeBuildInputs = kernel.moduleBuildDependencies;

  # Follow the working Acer module derivation:
  # remove kernel-only flags that break out-of-tree builds.
  kernelMakeFlags = lib.filter (
    flag:
    !(lib.hasPrefix "O=" flag)
    && !(lib.hasPrefix "--eval" flag)
  ) kernel.makeFlags;

  # Generate our own Kbuild instead of using the upstream Makefile.
  # The upstream Makefile assumes a conventional /lib/modules layout.
  
  buildPhase = ''
    runHook preBuild

    cat > Kbuild <<'EOF'
    obj-m += cpuid_fault_emulation.o
    cpuid_fault_emulation-y := \
      src/cpuid_fault_emulation.o \
      src/capture_context.o \
      src/run_vm.o

    ccflags-y += -I$(src)/inc
    asflags-y += -I$(src)/inc
    EOF

    make ${lib.escapeShellArgs finalAttrs.kernelMakeFlags} \
      -j"$NIX_BUILD_CORES" \
      -C ${kernel.dev}/lib/modules/${kernel.modDirVersion}/build \
      M="$PWD" \
      modules

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    make ${lib.escapeShellArgs finalAttrs.kernelMakeFlags} \
      -C ${kernel.dev}/lib/modules/${kernel.modDirVersion}/build \
      M="$PWD" \
      INSTALL_MOD_PATH="$out" \
      modules_install

    runHook postInstall
  '';

  meta = {
    description =
      "Kernel module emulating CPUID faulting on AMD Zen 1-3 via SVM";

    longDescription = ''
      Emulates architectural CPUID faulting on AMD processors that lack
      the hardware MSR (before Zen 4), as needed by some Windows games
      under Wine/Proton.

      It uses AMD SVM and therefore conflicts with KVM. The bundled
      systemd service unloads KVM before loading the module and
      restores it afterwards.
    '';

    homepage = "https://github.com/dnmodder/cpuid-fault-emulation";

    license = lib.licenses.gpl2Only;

    platforms = [ "x86_64-linux" ];

    maintainers = [ ];

    broken = kernel.kernelOlder "5.4";
  };
})

