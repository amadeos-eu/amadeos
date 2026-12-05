#!/usr/bin/env bash
# Builds the Debian package amadeos-handbook: the amadeOS User's Handbook (docs/handbook) for reading
# without a network, in /usr/share/doc/amadeos-handbook/html. The Help drawer of the Front Panel opens
# it with xdg-open, so in the web browser (the pages need JavaScript, which amade-web does not have).
#
# Usage: scripts/package-handbook.sh [--install-iso] [--version VERSION] [OUTPUT_DIR]
#        scripts/package-handbook.sh --print-version
#
#   --install-iso    put the package into config/packages.chroot/, replacing an older build
#   --version V      the package version, as the release job of the Build workflow passes it (X.Y.Z)
#   --print-version  only print the version a build without --version gets
#
# Without --version the version is that of amadeos itself, as amadeos-ci/scripts/next-version.sh (checked
# out next to amadeos) computes it for a local build: X.Y.Z on a main commit tagged vX.Y.Z, the same as the
# package of that release on apt.amadeos.eu; otherwise X.Y.Z~dev.0 or X.Y.Z~pre.0 (on release) plus
# +<date and time of the last commit that changed docs/handbook>, so a changed book gives a new version and
# a released one replaces it. Without amadeos-ci it is 0.1.0+<that date>. MkDocs comes from
# docs/handbook/requirements.txt and is installed into docs/handbook/.venv if no mkdocs is on the PATH.
# Prints the path of the package as its last line.
set -euo pipefail

root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
handbook_dir="$root_dir/docs/handbook"
package=amadeos-handbook

out_dir="$root_dir/build"
install_iso=0
version=""
print_version=0
while [ $# -gt 0 ]; do
    case "$1" in
        --install-iso) install_iso=1 ;;
        --version) version="${2:?--version needs a version}"; shift ;;
        --print-version) print_version=1 ;;
        -h|--help) sed -n '2,20p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) out_dir="$1" ;;
    esac
    shift
done

if [ -z "$version" ]; then
    stamp="$(git -C "$root_dir" log -1 --format=%cd --date=format:%Y%m%d%H%M -- docs/handbook 2>/dev/null || true)"
    stamp="${stamp:-$(date +%Y%m%d%H%M)}"
    next_version="$root_dir/../amadeos-ci/scripts/next-version.sh"
    if [ -x "$next_version" ]; then
        channel=dev
        case "$(git -C "$root_dir" branch --show-current 2>/dev/null || true)" in
            release) channel=pre ;;
            main) git -C "$root_dir" tag --points-at HEAD | grep -qE '^v[0-9]+\.[0-9]+\.[0-9]+$' && channel=release ;;
        esac
        version="$(cd "$root_dir" && GITHUB_RUN_NUMBER=0 "$next_version" "$channel" 2>/dev/null)" || version=""
        [ -z "$version" ] || [ "$channel" = release ] || version="$version+$stamp"
    fi
    version="${version:-0.1.0+$stamp}"
fi
# Debian sorts 1.5.0~dev.0 before 1.5.0 (with - it would sort after it).
version="${version//-/\~}"
if [ "$print_version" = 1 ]; then
    echo "$version"
    exit 0
fi

mkdocs=mkdocs
# The mkdocs on the PATH only counts when python3 also has the theme, extensions and plugins of
# mkdocs.yml: the plain Debian package mkdocs comes without them.
if ! command -v mkdocs >/dev/null 2>&1 || ! python3 -c 'import material, pymdownx, mkdocs_glightbox' 2>/dev/null; then
    # A .venv that no longer runs (the repository moved, or python3 was upgraded) is made again:
    # its scripts point to the python3 of the folder where it was created.
    if ! "$handbook_dir/.venv/bin/mkdocs" --version >/dev/null 2>&1; then
        python3 -m venv --clear "$handbook_dir/.venv"
    fi
    # Also for an older .venv: brings in what requirements.txt gained since (such as the glightbox plugin).
    "$handbook_dir/.venv/bin/pip" install --quiet -r "$handbook_dir/requirements.txt"
    mkdocs="$handbook_dir/.venv/bin/mkdocs"
fi

staging="$(mktemp -d)"
trap 'rm -rf "$staging"' EXIT
doc_dir="$staging/usr/share/doc/$package"
mkdir -p "$doc_dir" "$staging/DEBIAN" "$out_dir"

(cd "$handbook_dir" && "$mkdocs" build --quiet -f mkdocs-offline.yml --site-dir "$doc_dir/html")
cp "$root_dir/LICENSE" "$doc_dir/copyright"

cat > "$staging/DEBIAN/control" <<CONTROL
Package: $package
Version: $version
Section: doc
Priority: optional
Architecture: all
Installed-Size: $(du -sk "$staging/usr" | cut -f1)
Recommends: firefox-esr | www-browser, xdg-utils
Maintainer: amadeOS Project <developers@datazuul.com>
Description: amadeOS User's Handbook
 Why amadeOS, how to install it, how to use and administer it: the
 handbook of the amadeOS desktop for reading without a network. The
 Help drawer of the Front Panel opens it in the web browser.
CONTROL

deb="$out_dir/${package}_${version}_all.deb"
dpkg-deb --root-owner-group --build "$staging" "$deb" >/dev/null
if [ "$install_iso" = 1 ]; then
    mkdir -p "$root_dir/config/packages.chroot"
    rm -f "$root_dir/config/packages.chroot/${package}"_*.deb
    cp "$deb" "$root_dir/config/packages.chroot/"
    deb="$root_dir/config/packages.chroot/$(basename "$deb")"
fi
echo "$deb"
