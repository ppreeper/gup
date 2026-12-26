set -eu

APP="eza"
REPO="eza-community/eza"

# Prefer the musl build when running on a musl-based system (e.g. Alpine).
if ldd --version 2>&1 | grep -qi musl || ls /lib/ld-musl-*.so.1 >/dev/null 2>&1; then
    LIBC="musl"
else
    LIBC="gnu"
fi

case "${LIBC}" in
    musl) ASSET_FILTER='test("x86_64-unknown-linux-musl\\.tar\\.gz$")' ;;
    *)    ASSET_FILTER='test("x86_64-unknown-linux-gnu\\.tar\\.gz$")' ;;
esac
gup_fetch_release "${REPO}" "${ASSET_FILTER}"

download() {
    echo "download $1 version"
    echo "installing ${GUP_REL_VERSION}"

    tmp_dir=$(gup_mktemp_dir)
    trap '[ -z "${tmp_dir:-}" ] || rm -rf "${tmp_dir}"' EXIT

    gup_download "${GUP_REL_DL}" "${tmp_dir}/${GUP_REL_FN}"
    # The archive stores the binary as ./eza, so extract everything without stripping.
    _gup_extract_tarball "${tmp_dir}/${GUP_REL_FN}" "${tmp_dir}" 0
    _gup_install_binary "${tmp_dir}/${APP}"
}

if [ -z "$(command -v "${APP}")" ]; then
    download new
else
    APPVER=$($(command -v "${APP}") --version 2>&1 | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -n 1)
    if [ "${APPVER}" = "${GUP_REL_VERSION}" ]; then
        echo "${APP} version is current"
    else
        download "${GUP_REL_VERSION}"
    fi
fi
