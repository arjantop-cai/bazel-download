"""
Minimal reproduction of rctx.download() bug when path format changes.

To reproduce:
1. bazel clean && bazel build //:test with USE_NESTED_PATH = True
2. Change USE_NESTED_PATH = True
3. bazel build //:test (without clean)
4. Observe: file is missing or symlink cycle
"""

# Toggle this to reproduce the bug
# Step 1: Build with False
# Step 2: Change to True and build again (without bazel clean)
USE_NESTED_PATH = True

# URL to download (small public file)
_URL = "https://packages.wolfi.dev/os/wolfi-signing.rsa.pub"

def _test_download_impl(rctx):
    # Path changes based on USE_NESTED_PATH flag
    # Old format: dir/file.txt
    # New format: dir/file.txt/file.txt (file inside directory with same name)
    if USE_NESTED_PATH:
        output_path = "cache/data/file.txt/file.txt"
    else:
        output_path = "cache/data/file.txt"

    # Download the file
    rctx.download(
        url = [_URL],
        output = output_path,
    )

    # Generate BUILD.bazel that references the downloaded file
    build_content = """
filegroup(
    name = "downloaded",
    srcs = ["{}"],
    visibility = ["//visibility:public"],
)
""".format(output_path)

    rctx.file("BUILD.bazel", build_content)

test_download = repository_rule(
    implementation = _test_download_impl,
    attrs = {},
)

def _download_test_ext_impl(mctx):
    test_download(name = "test_download")

download_test_ext = module_extension(
    implementation = _download_test_ext_impl,
)
