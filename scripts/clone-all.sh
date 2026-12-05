#!/usr/bin/env bash
# Clones every repository of the amadeos-eu organisation (amadeos-*, amade-*) that is not checked out yet,
# and puts each new checkout on develop where the repository has one (else it stays on the default branch).
#
# Usage: scripts/clone-all.sh [--ssh] [--dir DIR] [--list-only] [--dry-run]
#
#   --ssh        clone over SSH (git@github.com:...), for maintainers who push; default is HTTPS
#   --dir DIR    where the checkouts go; default: the folder this amadeos checkout is in, or
#                ~/projects/github.com/amadeos-eu when the script runs on its own
#   --list-only  print the repository names and stop
#   --dry-run    print what would be cloned, clone nothing
#
# The list comes from GitHub: through "gh api" when gh is signed in (then it also finds the private repositories
# you can see), else from the public REST API with curl. Without network access to the API it falls back to
# repositories.list, which holds the repositories of the image only. Archived repositories are left out.
# Existing folders are never touched; buildDistribution.sh (or git pull) updates them.
set -euo pipefail

org=amadeos-eu
protocol=https
dir=""
list_only=0
dry_run=0

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
checkout_dir="$(cd "$script_dir/.." && pwd)"

while [ $# -gt 0 ]; do
    case "$1" in
        --ssh) protocol=ssh ;;
        --https) protocol=https ;;
        --dir) shift; dir="${1:?--dir needs a folder}" ;;
        --dir=*) dir="${1#--dir=}" ;;
        --list-only) list_only=1 ;;
        --dry-run) dry_run=1 ;;
        -h|--help) sed -n '2,17p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "Unknown option: $1 (see --help)" >&2; exit 1 ;;
    esac
    shift
done

if [ -z "$dir" ]; then
    if [ -f "$checkout_dir/repositories.list" ] && [ -d "$checkout_dir/.git" ]; then
        dir="$(dirname "$checkout_dir")"
    else
        dir="$HOME/projects/github.com/$org"
    fi
fi

# Prints "name" lines of the organisation's non-archived amadeos*/amade-* repositories, sorted.
list_repositories() {
    local names=""
    if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
        names="$(gh api --paginate "orgs/$org/repos?per_page=100&type=all" \
            --jq '.[] | select(.archived | not) | .name' 2>/dev/null || true)"
    fi
    if [ -z "$names" ] && command -v curl >/dev/null 2>&1; then
        local page=1 chunk
        while :; do
            chunk="$(curl -fsSL "https://api.github.com/orgs/$org/repos?per_page=100&type=public&page=$page" 2>/dev/null \
                | python3 -c 'import json,sys
for r in json.load(sys.stdin):
    if not r.get("archived"): print(r["name"])' 2>/dev/null || true)"
            [ -n "$chunk" ] || break
            names+="$chunk"$'\n'
            [ "$(printf '%s\n' "$chunk" | wc -l)" -lt 100 ] && break
            page=$((page + 1))
        done
    fi
    if [ -z "$names" ] && [ -x "$script_dir/list-repositories.sh" ]; then
        echo "GitHub API not reachable; using repositories.list (image repositories only)" >&2
        names="$(printf 'amadeos\n'; "$script_dir/list-repositories.sh" --all)"
    fi
    [ -n "$names" ] || { echo "Could not get the list of repositories" >&2; return 1; }
    printf '%s\n' "$names" | grep -E '^amade(os)?([-.]|$)' | sort -u
}

repos="$(list_repositories)"
if [ "$list_only" = 1 ]; then
    printf '%s\n' "$repos"
    exit 0
fi

mkdir -p "$dir"
echo "Repositories of $org in $dir ($protocol)"
cloned=() present=() failed=()
while read -r name; do
    [ -n "$name" ] || continue
    if [ -e "$dir/$name" ]; then
        present+=("$name"); continue
    fi
    if [ "$protocol" = ssh ]; then
        url="git@github.com:$org/$name.git"
    else
        url="https://github.com/$org/$name.git"
    fi
    if [ "$dry_run" = 1 ]; then
        echo "would clone $url"; cloned+=("$name"); continue
    fi
    echo "=== $name ==="
    if ! git clone --quiet "$url" "$dir/$name"; then
        failed+=("$name"); continue
    fi
    if git -C "$dir/$name" show-ref --verify --quiet refs/remotes/origin/develop; then
        git -C "$dir/$name" checkout --quiet develop
    fi
    cloned+=("$name")
done <<< "$repos"

echo
echo "${#cloned[@]} cloned, ${#present[@]} already there, ${#failed[@]} failed"
if [ ${#failed[@]} -gt 0 ]; then
    printf '  failed: %s\n' "${failed[@]}"
    exit 1
fi
