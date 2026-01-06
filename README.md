# Bazel rctx.download() Bug Reproduction

## Bug Summary

When `rctx.download()` is called with an output path where the parent component
already exists as a **file** (not a directory).

## Reproduction Steps

```bash
cd ~/test/bazel-download

# Step 1: Clean start
bazel clean --expunge

# Step 2: Build with old path format (file at cache/data/file.txt)
# Ensure download.bzl has: USE_NESTED_PATH = False
bazel build //:image

# Step 3: Check structure - file.txt is a FILE
ls -la bazel-bin/+download_test_ext+test_download/cache/data/

# Step 4: Switch to nested path format
# Change download.bzl to: USE_NESTED_PATH = True

# Step 5: Build again WITHOUT cleaning
bazel build //:image

# Step 6: Observe the error:
# ERROR: output 'cache/data/file.txt/file.txt' is a dangling symbolic link
```
