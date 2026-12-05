#!/usr/bin/env bash
# Builds the complete amadeOS distribution from one branch (develop by default) of all repositories:
#
#   0. clones the repositories of repositories.list that are not checked out next to amadeos yet
#   1. pulls that branch of amadeos, the libraries (amade-commons, amade-game-engine) and every amade app
#   2. builds amade-commons, then every app against that checkout (composite build)
#   3. drops every app's .deb into config/packages.chroot/ (gradlew installToAmadeOs), and the handbooks
#   4. builds artifacts/amadeos-<version>-amd64.iso (./build.sh, uses sudo for live-build)
#
# The optional games of repositories.list ("# optional") are not in the image and are not built here (only
# cloned and pulled, because the Game Developer's Handbook quotes their code); their own CI releases them to
# apt.amadeos.eu. --all-games builds them into the image as well, and
# buildOptionalPackages.sh builds them as packages next to the image (artifacts/optional/).
#
# At the end (also when a step fails) it prints how long the whole build and its longer steps took.
#
# Expected layout (an app is every ../amade-*/ or ../amadeos-*/ whose build.gradle has an installToAmadeOs task):
#
#   <parent>/amadeos  <parent>/amade-commons  <parent>/amade-pad  <parent>/amade-mail  ...
#
# Usage: ./buildDistribution.sh [--branch develop|release|main] [--no-clone] [--no-pull] [--skip-tests] [--quick]
#                              [--apps "amade-pad amade-mail"] [--all-games]
#
#   --branch B    build branch B: develop (default, the newest work), release (what is being tested) or
#                 main (the releases); a repository without that branch is built from main
#   --no-clone    do not clone missing repositories; build only what is checked out
#   --no-pull     build the checkouts as they are (no git fetch, no branch switch)
#   --skip-tests  skip the unit tests of amade-commons and the apps (they run under xvfb-run otherwise)
#   --quick       repack the previous image instead of a full live-build (AMADEOS_QUICK=1)
#   --apps LIST   build only these apps (directory names, space-separated)
#   --all-games   also clone and build the optional games and put them into the image (to test them there)
#
# Writing the ISO to a USB stick is described in README.md ("Writing the image to a USB stick").
set -euo pipefail

# Everything runs inside main(): bash reads the whole function before executing it, so pulling a
# newer version of this script into the amadeos checkout cannot change the build halfway through.
main() {
    local root_dir parent_dir branch="develop"
    root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    parent_dir="$(dirname "$root_dir")"

    local clone=1 pull=1 tests=1 quick=0 apps_arg="" all_games=0
    while [ $# -gt 0 ]; do
        case "$1" in
            --branch) shift; branch="${1:?--branch needs develop, release or main}" ;;
            --no-clone) clone=0 ;;
            --no-pull) pull=0 ;;
            --skip-tests) tests=0 ;;
            --quick) quick=1 ;;
            --apps) shift; apps_arg="${1:?--apps needs a list of app directories}" ;;
            --all-games) all_games=1 ;;
            -h|--help) sed -n '2,32p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; return 0 ;;
            *) echo "Unknown option: $1 (see --help)" >&2; return 1 ;;
        esac
        shift
    done

    trap report_durations EXIT

    # The optional games (repositories.list, "# optional"): left out unless --all-games.
    local optional=()
    [ "$all_games" = 1 ] || mapfile -t optional < <("$root_dir/scripts/list-repositories.sh" --optional)
    is_optional() { [[ " ${optional[*]} " == *" $1 "* ]]; }

    # live-build needs root; ask for the password now instead of after the Java builds.
    if [ "$(id -u)" -ne 0 ]; then
        command -v sudo >/dev/null 2>&1 || { echo "sudo is required for live-build" >&2; return 1; }
        sudo -v
    fi

    # With --apps only the named checkouts are built, so nothing is cloned.
    if [ "$clone" = 1 ] && [ -z "$apps_arg" ]; then
        local name
        while read -r name; do
            [ -d "$parent_dir/$name" ] && continue
            # The optional games are cloned too, but not built: the Game Developer's Handbook
            # (amade-game-engine) shows code from every game.
            step "Cloning $name"
            git clone "https://github.com/amadeos-eu/$name.git" "$parent_dir/$name"
        done < <(sed -e 's/#.*//' -e '/^[[:space:]]*$/d' "$root_dir/repositories.list")
    fi

    local commons_dir="$parent_dir/amade-commons"
    [ -f "$commons_dir/settings.gradle" ] || {
        echo "amade-commons not found at $commons_dir; clone it next to amadeos" >&2; return 1; }

    # The version script of every build (next-version.sh) comes from amadeos-ci, next to amadeos.
    local ci_dir="$parent_dir/amadeos-ci"
    if [ ! -d "$ci_dir" ]; then
        step "Cloning amadeos-ci"
        git clone "https://github.com/amadeos-eu/amadeos-ci.git" "$ci_dir"
    elif [ "$pull" = 1 ]; then
        git -C "$ci_dir" pull --ff-only --quiet origin main
    fi

    # True if the repository's build.gradle on origin's branch (main if it has no such branch) has an
    # installToAmadeOs task.
    is_app_on_branch() {
        local dir="$1" wanted="$2"
        git -C "$dir" rev-parse --git-dir >/dev/null 2>&1 || return 1
        git -C "$dir" ls-remote --exit-code --heads origin "$wanted" >/dev/null 2>&1 || wanted=main
        git -C "$dir" fetch --quiet origin "$wanted" 2>/dev/null || return 1
        git -C "$dir" show "origin/$wanted:build.gradle" 2>/dev/null | grep -qs "installToAmadeOs"
    }

    local apps=() app
    if [ -n "$apps_arg" ]; then
        for app in $apps_arg; do
            grep -qs "installToAmadeOs" "$parent_dir/$app/build.gradle" || {
                echo "$parent_dir/$app is no amade app (no installToAmadeOs task in build.gradle)" >&2; return 1; }
            if is_optional "$app"; then
                echo "$app is an optional game, not in the image; add --all-games to build it into the image" >&2; return 1
            fi
            apps+=("$app")
        done
    else
        local dir
        # ../amade-* are the applications, games and amade-game-engine, ../amadeos-* amadeos-system and
        # the installer (amadeos itself has no hyphen).
        for dir in "$parent_dir"/amade-*/ "$parent_dir"/amadeos-*/; do
            [ -d "$dir" ] || continue
            app="$(basename "$dir")"
            [ "$app" = "amade-commons" ] && continue
            is_optional "$app" && continue
            if grep -qs "installToAmadeOs" "$dir/build.gradle"; then
                apps+=("$app")
            elif [ "$pull" = 1 ] && is_app_on_branch "$dir" "$branch"; then
                # A checkout on another branch than the one built (a fresh clone is on main, which in a
                # new repository may hold only the licence): the pull below switches it.
                apps+=("$app")
            fi
        done
    fi
    [ ${#apps[@]} -gt 0 ] || { echo "No amade apps found in $parent_dir" >&2; return 1; }

    # The libraries are pulled like the apps; the apps' composite builds compile them. amade-game-engine
    # is also an app when it has an installToAmadeOs task (the package of its handbook).
    local libraries=(amade-commons)
    if [ -f "$parent_dir/amade-game-engine/settings.gradle" ] && [[ " ${apps[*]} " != *" amade-game-engine "* ]]; then
        libraries+=(amade-game-engine)
    fi

    # Optional games that are checked out are pulled with the rest, so the game handbook quotes their
    # current code; they are not built.
    local sources=() name
    for name in "${optional[@]}"; do
        [ -d "$parent_dir/$name/.git" ] && sources+=("$name")
    done

    step "Repositories: amadeos ${libraries[*]} ${apps[*]} ${sources[*]}"

    if [ "$pull" = 1 ]; then
        # Check every repository before touching any, so a dirty checkout does not leave half of
        # them pulled.
        local repo dirty=0
        for repo in amadeos "${libraries[@]}" "${apps[@]}" "${sources[@]}"; do
            if [ -n "$(git -C "$parent_dir/$repo" status --porcelain --untracked-files=no)" ]; then
                echo "$repo has uncommitted changes; commit or stash them, or use --no-pull" >&2
                dirty=1
            fi
        done
        [ "$dirty" = 0 ] || return 1
        local repo_branch
        for repo in amadeos "${libraries[@]}" "${apps[@]}" "${sources[@]}"; do
            # Repositories without the release branches yet (setup-release-branches.sh of amadeos-ci) only have main.
            repo_branch="$branch"
            git -C "$parent_dir/$repo" ls-remote --exit-code --heads origin "$branch" >/dev/null || repo_branch=main
            step "Pulling $repo ($repo_branch)"
            git -C "$parent_dir/$repo" fetch --tags origin "$repo_branch"
            if [ "$(git -C "$parent_dir/$repo" branch --show-current)" != "$repo_branch" ]; then
                echo "  switching $repo from $(git -C "$parent_dir/$repo" branch --show-current || true) to $repo_branch"
                git -C "$parent_dir/$repo" switch "$repo_branch"
            fi
            git -C "$parent_dir/$repo" merge --ff-only "origin/$repo_branch"
        done
    fi

    local gradle_args=(--no-daemon clean)
    if [ "$tests" = 1 ]; then gradle_args+=(build); else gradle_args+=(assemble); fi

    # The tests run on a private X server (Xvfb), as in CI. On the real desktop they would fail or do
    # harm: the screen lock test grabs keyboard and pointer and types passwords through XTest, and
    # other tests open windows and click into them.
    local display_wrapper=()
    if [ "$tests" = 1 ]; then
        if ! command -v xvfb-run >/dev/null; then
            echo "The tests need xvfb-run: sudo apt install xvfb (or build with --skip-tests)" >&2
            return 1
        fi
        display_wrapper=(xvfb-run -a -s "-screen 0 1440x900x24")
    fi

    # The version of a local build of the checkout in $1, from its branch and tags (next-version.sh of
    # amadeos-ci, as in CI). A local build of develop is version X.Y.Z-dev.0 and of release X.Y.Z-pre.0
    # (Debian ~dev.0 and ~pre.0): lower than every CI build of that version, so a package from the
    # amadeOS repository replaces it. A released commit on main (tagged vX.Y.Z) gets exactly X.Y.Z;
    # main without a tag (no release branches yet, or CI has not tagged it yet) builds as dev.
    local_version() {
        local dir="$1" channel=dev
        case "$(git -C "$dir" branch --show-current)" in
            release) channel=pre ;;
            main) git -C "$dir" tag --points-at HEAD | grep -qE '^v[0-9]+\.[0-9]+\.[0-9]+$' && channel=release ;;
        esac
        (cd "$dir" && GITHUB_RUN_NUMBER=0 "$parent_dir/amadeos-ci/scripts/next-version.sh" "$channel")
    }

    step "Building amade-commons"
    (cd "$commons_dir" && "${display_wrapper[@]}" ./gradlew "${gradle_args[@]}")

    # Remove the app packages of earlier builds, so an app whose version changed is not installed
    # twice. The icon theme and backdrop packages stay; build.sh only builds them when missing.
    local packages_dir="$root_dir/config/packages.chroot"
    mkdir -p "$packages_dir"
    local module
    for app in "${apps[@]}"; do
        rm -f "$packages_dir/${app}"_*.deb
        # The package an app's installToAmadeOs copies may be named differently (amade-game-engine
        # makes amade-game-handbook).
        local deb
        for deb in $(sed -n 's|.*distributions/\([a-z0-9-]*\)_\${[A-Za-z.()]*}.*|\1|p' "$parent_dir/$app/build.gradle" 2>/dev/null); do
            rm -f "$packages_dir/${deb}"_*.deb
        done
        # A multi-project build (amadeos-system) makes one amadeos-<module> package per included module.
        for module in $(sed -n "s/^include '\([a-z0-9-]*\)'.*/\1/p" "$parent_dir/$app/settings.gradle" 2>/dev/null); do
            rm -f "$packages_dir/amadeos-${module}"_*.deb
            rm -f "$packages_dir/amade-${module}"_*.deb  # name before the rename to amadeos-*
        done
    done

    for app in "${apps[@]}"; do
        step "Building $app and adding it to amadeOS"
        # settings.gradle of every app includes ../amade-commons, so the app is built against the
        # checkout pulled above, not against the JitPack version in its build.gradle.
        # The version comes from the app's branch and tags (local_version above).
        local version
        version=$(local_version "$parent_dir/$app")
        if [ "$app" = amade-game-engine ]; then
            # Its package is the Game Developer's Handbook, which needs every game checked out next to it:
            # like the other handbooks, a missing one does not stop the image.
            (cd "$parent_dir/$app" && "${display_wrapper[@]}" ./gradlew "${gradle_args[@]}" -PappVersion="$version" installToAmadeOs) \
                || echo "[buildDistribution] Warning: amade-game-handbook could not be built; continuing without it." >&2
        else
            (cd "$parent_dir/$app" && "${display_wrapper[@]}" ./gradlew "${gradle_args[@]}" -PappVersion="$version" installToAmadeOs)
        fi
    done

    # amade-commons carries the Application Developer's Handbook (docs/handbook), which shows code from
    # the apps checked out above; its installToAmadeOs task packages it as amade-app-handbook. A missing
    # handbook does not stop the image: the Help drawer just lacks it.
    if grep -qs "installToAmadeOs" "$commons_dir/build.gradle"; then
        step "Building the Application Developer's Handbook (amade-app-handbook)"
        rm -f "$packages_dir"/amade-app-handbook_*.deb
        # Versioned like the apps (local_version): without -PappVersion Gradle falls back to 0.0.0-dev.0,
        # and the image shipped amade-app-handbook 0.0.0~dev.0+<date> even when built from a release.
        local commons_version
        commons_version=$(local_version "$commons_dir")
        (cd "$commons_dir" && ./gradlew --no-daemon -PappVersion="$commons_version" installToAmadeOs) \
            || echo "[buildDistribution] Warning: amade-app-handbook could not be built; continuing without it." >&2
    fi

    # As the user, not as root inside build.sh: MkDocs goes into docs/handbook/.venv.
    step "Building the User's Handbook (amadeos-handbook)"
    # Its version (that of amadeos, see the script) is the one build-image.sh checks for, so build.sh keeps it.
    "$root_dir/scripts/package-handbook.sh" --install-iso

    step "Building the amadeOS ISO"
    if [ "$quick" = 1 ]; then
        AMADEOS_QUICK=1 AMADEOS_ALL_GAMES="$all_games" "$root_dir/build.sh"
    else
        AMADEOS_ALL_GAMES="$all_games" "$root_dir/build.sh"
    fi

    # amadeos-amd64.iso links to the versioned image that build.sh wrote.
    local iso
    iso="$root_dir/artifacts/$(readlink "$root_dir/artifacts/amadeos-amd64.iso")"
    step "Done"
    BUILD_DONE=1
    echo "Image:    $iso ($(du -h "$iso" | cut -f1))"
    echo "Packages: $(cd "$packages_dir" && ls -- *.deb | tr '\n' ' ')"
    cat <<EOF

Test it:      ./run-qemu.sh
USB stick:    lsblk -d -o NAME,SIZE,MODEL,TRAN      # find the stick, e.g. /dev/sdX
              sudo dd if=$iso of=/dev/sdX bs=4M status=progress conv=fsync oflag=direct
              (this erases the whole stick; see README.md, "Writing the image to a USB stick")
EOF
}

# Step timings: step() closes the running step and starts the next one; report_durations (the EXIT
# trap) prints them, so a failed build also says how far it got and how long that took.
BUILD_STARTED=$SECONDS BUILD_DONE=0 CURRENT_STEP="" STEP_STARTED=$SECONDS
STEP_NAMES=() STEP_TIMES=()

step() {
    finish_step
    CURRENT_STEP="$*" STEP_STARTED=$SECONDS
    printf '\n\033[1m[buildDistribution] %s\033[0m\n' "$*"
}

finish_step() {
    [ -n "$CURRENT_STEP" ] || return 0
    STEP_NAMES+=("$CURRENT_STEP") STEP_TIMES+=("$((SECONDS - STEP_STARTED))")
    CURRENT_STEP=""
}

# 75 -> "1m 15s", 3725 -> "1h 02m 05s"
duration() {
    local s=$1
    if [ "$s" -ge 3600 ]; then printf '%dh %02dm %02ds' $((s / 3600)) $((s % 3600 / 60)) $((s % 60))
    elif [ "$s" -ge 60 ]; then printf '%dm %02ds' $((s / 60)) $((s % 60))
    else printf '%ds' "$s"; fi
}

report_durations() {
    local status=$? failed_step="$CURRENT_STEP" i short=0 total=$((SECONDS - BUILD_STARTED))
    finish_step
    [ ${#STEP_NAMES[@]} -gt 0 ] || return "$status"
    # Pulls, clones and the like take a few seconds each; only the longer steps get a line of their own.
    printf '\n\033[1m[buildDistribution] Durations\033[0m\n'
    for i in "${!STEP_NAMES[@]}"; do
        [ "${STEP_NAMES[$i]}" = "Done" ] && continue
        if [ "${STEP_TIMES[$i]}" -ge 10 ]; then
            printf '  %12s  %s\n' "$(duration "${STEP_TIMES[$i]}")" "${STEP_NAMES[$i]}"
        else
            short=$((short + STEP_TIMES[$i]))
        fi
    done
    [ "$short" -eq 0 ] || printf '  %12s  %s\n' "$(duration "$short")" "shorter steps (under 10s each)"
    if [ "$BUILD_DONE" = 1 ]; then
        printf '\033[1mBuild time: %s\033[0m\n' "$(duration "$total")"
    else
        printf '\033[1mBuild failed after %s in step: %s\033[0m\n' "$(duration "$total")" "${failed_step:-setup}"
    fi
    return "$status"
}

main "$@"
exit
