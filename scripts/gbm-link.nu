#!/usr/bin/env nu
#
# Expose the host's NVIDIA GBM backend to the environment's libgbm.
#
# conda-forge's libgbm loads backends from <prefix>/lib/gbm. The host's
# libnvidia-allocator.so.1 is linked there as nvidia-drm_gbm.so, which is
# the name the NVIDIA driver's GBM backend is loaded under.

const DEFAULT_HOST_LIBDIRS = [
    /usr/lib/x86_64-linux-gnu
    /usr/lib64
    /usr/lib
]

# Ensure <prefix>/lib/gbm/nvidia-drm_gbm.so links to the first host
# libnvidia-allocator.so.1 found. Returns {status, target, link} where status
# is linked, unchanged, relinked or no-nvidia. Never fails when the host has
# no NVIDIA driver.
export def gbm-link [
    --prefix: path
    --host-libdirs: list<path>
]: nothing -> record {
    let prefix = ($prefix | default ($env.CONDA_PREFIX? | default ""))
    if ($prefix | is-empty) {
        error make {msg: "gbm-link: no --prefix given and CONDA_PREFIX is not set"}
    }
    let libdirs = ($host_libdirs | default $DEFAULT_HOST_LIBDIRS)
    let gbm_dir = ($prefix | path join lib gbm)
    let link = ($gbm_dir | path join nvidia-drm_gbm.so)

    let target = (
        $libdirs
        | each {|dir| $dir | path join libnvidia-allocator.so.1 }
        | where {|candidate| $candidate | path exists }
        | get -o 0
    )
    if $target == null {
        return {status: no-nvidia, target: null, link: $link}
    }

    mkdir $gbm_dir
    let existing = (ls --long $gbm_dir | where name == $link | get -o 0)
    if $existing == null {
        ^ln -s $target $link
        return {status: linked, target: $target, link: $link}
    }
    if $existing.type != symlink {
        error make {msg: $"gbm-link: ($link) exists and is not a symlink"}
    }
    if $existing.target == $target {
        return {status: unchanged, target: $target, link: $link}
    }
    rm --force $link
    ^ln -s $target $link
    {status: relinked, target: $target, link: $link}
}

def main [
    --prefix: path
    --host-libdirs: list<path>
] {
    gbm-link --prefix ($prefix | default $env.CONDA_PREFIX) --host-libdirs ($host_libdirs | default $DEFAULT_HOST_LIBDIRS)
}
