for k, v in pairs({
    LIBVA_DRIVER_NAME = "nvidia", GBM_BACKEND = "nvidia-drm", __GLX_VENDOR_LIBRARY_NAME = "nvidia",
    NVD_BACKEND = "direct", ELECTRON_OZONE_PLATFORM_HINT = "auto", XDG_SESSION_TYPE = "wayland",
    XCURSOR_SIZE = "24", HYPRCURSOR_SIZE = "24",
}) do hl.env(k, v) end
