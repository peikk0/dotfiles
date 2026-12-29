# shellcheck shell=bash
if gpu_enabled; then
  setenv WLR_BACKENDS headless
  setenv WLR_LIBINPUT_NO_DEVICES 1
fi
