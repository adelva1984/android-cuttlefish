load(":openwrt_files.bzl", "OPENWRT_FILES")

def _openwrt_repo_impl(rctx):
    pending = [
        rctx.download(
            url = url,
            output = dest,
            sha256 = sha256,
            block = False,
        )
        for dest, url, sha256 in OPENWRT_FILES
    ]
    for download in pending:
        download.wait()

    rctx.file("x86_64/INFO", "arch: x86_64\n")
    rctx.file("aarch64/INFO", "arch: armsr_armv8\n")

    exports = [dest for dest, _, _ in OPENWRT_FILES] + [
        "x86_64/INFO",
        "aarch64/INFO",
    ]
    exports_str = "\n".join(['    "{}",'.format(f) for f in exports])

    rctx.file(
        "BUILD.bazel",
        """package(default_visibility = ["@//:android_cuttlefish"])

exports_files([
""" + exports_str + """
])

filegroup(
    name = "kmods_x86_64",
    srcs = glob(["x86_64/kmods/*.apk"]),
)

filegroup(
    name = "packages_x86_64",
    srcs = glob(["x86_64/packages/*.apk"]),
)

filegroup(
    name = "kmods_aarch64",
    srcs = glob(["aarch64/kmods/*.apk"]),
)

filegroup(
    name = "packages_aarch64",
    srcs = glob(["aarch64/packages/*.apk"]),
)
""",
    )

_openwrt_repo = repository_rule(
    implementation = _openwrt_repo_impl,
)

def _openwrt_ext_impl(module_ctx):
    _openwrt_repo(name = "openwrt")

openwrt_ext = module_extension(implementation = _openwrt_ext_impl)
