# Package settings for MI-Brain.
#
# MITK only reads this file when MI-Brain is the only enabled application
# (see the MIBrainRelease build configuration). It is included after MITK's
# CMake/mitkSetupCPack.cmake, so it overrides MITK's defaults, and before
# include(CPack).

set(CPACK_PACKAGE_NAME "MI-Brain")
set(CPACK_PACKAGE_DESCRIPTION_SUMMARY "Diffusion MRI and tractography visualisation and interaction")
set(CPACK_PACKAGE_VENDOR "Imeka")
set(CPACK_PACKAGE_INSTALL_DIRECTORY "MI-Brain")

# mitkSetupCPack.cmake already set CPACK_PACKAGE_ARCH, for example
# "macos-26.0-arm64" or "ubuntu-24.04-x86_64".
set(CPACK_PACKAGE_FILE_NAME "${CPACK_PACKAGE_NAME}-${CPACK_PACKAGE_ARCH}")
