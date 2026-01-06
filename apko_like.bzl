"""
Rule that mimics apko_image's symlink behavior.
Creates symlinks from build output to external repo files.
"""

def _apko_like_impl(ctx):
    keyring_files = ctx.attr.keyring.files.to_list()
    if not keyring_files:
        fail("No keyring files")

    keyring_file = keyring_files[0]

    # Create symlink in output that points to external repo file
    # Path mirrors the file's repository-relative path
    output_symlink = ctx.actions.declare_file("cache/" + keyring_file.short_path)

    ctx.actions.symlink(
        output = output_symlink,
        target_file = keyring_file,
    )

    output_marker = ctx.actions.declare_file("image.marker")
    ctx.actions.write(
        output = output_marker,
        content = "Built with keyring: " + keyring_file.path,
    )

    return [DefaultInfo(files = depset([output_symlink, output_marker]))]

apko_like = rule(
    implementation = _apko_like_impl,
    attrs = {
        "keyring": attr.label(mandatory = True, allow_files = True),
    },
)
