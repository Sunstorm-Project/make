PKG_CODE="SSTmake"
VERSION="4.4.1"
URL="https://ftpmirror.gnu.org/gnu/make/make-4.4.1.tar.gz"
SHA256="dd16fb1d67bfab79a72f5e8390735c49e3e8e70b4945a15ab1f81ddb78658fb3"

build_make() {
    banner "Building: make ${VERSION}"
    local dest="${STAGING}/make"
    rm -rf "$dest" "${WORK}/make-${VERSION}"

    download "${URL}" "${SOURCES}/make-${VERSION}.tar.gz"
    verify_sha256 "${SOURCES}/make-${VERSION}.tar.gz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/make-${VERSION}.tar.gz"

    # Patch K&R getenv() declaration in old gnulib code — GCC 15 treats
    # extern char *getenv() as getenv(void), conflicting with the real
    # getenv(const char *) from stdlib.h.
    sed -i 's/^extern char \*getenv ();/extern char *getenv (const char *);/' \
        "${WORK}/make-${VERSION}/lib/fnmatch.c" 2>/dev/null || true

    # ac_cv_func_posix_spawn / posix_spawnattr_setsigmask come from
    # sst-config.cache (libsolcompat provides the full posix_spawn API).
    std_cross_build make "${WORK}/make-${VERSION}" "$dest" \
        --disable-nls \
        --without-guile

    pkg_staging "${PKG_CODE}" "${VERSION}" "${dest}" "${PACKAGES_DIR}/make"
}
