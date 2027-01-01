//! What the app leaves behind in memory.

/// Linux: has glibc give back to the system what calls have freed. By itself
/// it keeps the frames of video, hundreds of megabytes after a long call.
/// Takes its time: runs off the UI thread. Nothing to do elsewhere.
pub fn trim_memory() {
    #[cfg(all(target_os = "linux", target_env = "gnu"))]
    // SAFETY: may be called at any time from any thread.
    unsafe {
        libc::malloc_trim(0);
    }
}
