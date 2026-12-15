# Build configuration for redistributable MI-Brain packages.
#
# Select it with -D MITK_BUILD_CONFIGURATION=MIBrainRelease. MITK finds it
# through MITK_EXTENSION_DIRS.
#
# Compared to WorkbenchReleaseNoPython (used for development), this
# configuration:
#   - does not build the MITK Workbench app, so `ninja package` only
#     contains MI-Brain and uses Applications/MI-Brain/CPackOptions.cmake;
#   - only builds the MITK plug-ins that MI-Brain loads. MITK installs every
#     plug-in it builds into the app bundle, whether the app uses it or not.
#
# Use a separate build directory for this configuration. The settings below
# are written to the CMake cache, and switching the same build directory back
# to WorkbenchReleaseNoPython does not turn them back on.

# Only what MI-Brain needs. Keep this in sync with the MITK plug-ins listed in
# Applications/MI-Brain/CMakeLists.txt. Their dependencies are enabled
# automatically.
set(MITK_CONFIG_PACKAGES
  Qt6
  BLUEBERRY
)

set(MITK_CONFIG_PLUGINS
  org.mitk.gui.qt.datamanager
  org.mitk.gui.qt.ext
  org.mitk.gui.qt.extapplication
  org.mitk.gui.qt.imagenavigator
  org.mitk.gui.qt.moviemaker
  org.mitk.gui.qt.properties
  org.mitk.gui.qt.segmentation
  org.mitk.gui.qt.stdmultiwidgeteditor
)

# Package only MI-Brain.
set(MITK_BUILD_APP_Workbench OFF CACHE BOOL "Build the MITK Workbench executable" FORCE)
set(MITK_BUILD_APP_FlowBench OFF CACHE BOOL "Build the MITK FlowBench executable" FORCE)

# MatchPoint is only used by the MatchPoint plug-ins disabled below.
set(MITK_USE_MatchPoint OFF CACHE BOOL "Use MatchPoint in MITK" FORCE)

# No Python (same as WorkbenchReleaseNoPython).
if(DEFINED MITK_USE_Python3 AND MITK_USE_Python3)
  unset(MITK_USE_Python3 CACHE)
endif()
if(DEFINED MITK_USE_pybind11 AND MITK_USE_pybind11)
  unset(MITK_USE_pybind11 CACHE)
endif()

# Plug-ins enabled by MITK's Default and WorkbenchRelease configurations that
# MI-Brain does not use. A fresh build directory never enables them; this
# list turns them off in a build directory that was configured with one of
# those configurations before.
if(NOT MITK_USE_SUPERBUILD)
  set(_mibrain_unused_plugins
    org.mitk.gui.qt.mitkworkbench.intro
    org.mitk.gui.qt.mxnmultiwidgeteditor
    org.mitk.gui.qt.dicombrowser
    org.mitk.gui.qt.dicominspector
    org.mitk.gui.qt.measurementtoolbox
    org.mitk.gui.qt.volumevisualization
    org.mitk.gui.qt.pointsetinteraction
    org.mitk.gui.qt.remeshing
    org.mitk.gui.qt.viewnavigator
    org.mitk.gui.qt.imagecropper
    org.mitk.gui.qt.pixelvalue
    org.mitk.gui.qt.undoredo
    org.mitk.gui.qt.pythonenvironments
    org.mitk.matchpoint.core.helper
    org.mitk.gui.qt.matchpoint.algorithm.browser
    org.mitk.gui.qt.matchpoint.algorithm.control
    org.mitk.gui.qt.matchpoint.mapper
    org.mitk.gui.qt.matchpoint.framereg
    org.mitk.gui.qt.matchpoint.visualizer
    org.mitk.gui.qt.matchpoint.evaluator
    org.mitk.gui.qt.matchpoint.manipulator
    org.mitk.gui.qt.fit.genericfitting
    org.mitk.gui.qt.fit.inspector
    org.mitk.gui.qt.pharmacokinetics.mri
    org.mitk.gui.qt.pharmacokinetics.concentration.mri
    org.mitk.gui.qt.pharmacokinetics.curvedescriptor
    org.mitk.gui.qt.pet.suvcalculation
    org.mitk.gui.qt.restapi
  )
  foreach(_plugin ${_mibrain_unused_plugins})
    if(DEFINED MITK_BUILD_${_plugin} AND MITK_BUILD_${_plugin})
      message("> Disabling plug-in ${_plugin}: not used by MI-Brain")
      set(MITK_BUILD_${_plugin} OFF CACHE BOOL "Build the ${_plugin} Plugin." FORCE)
    endif()
  endforeach()
  unset(_mibrain_unused_plugins)
endif()
