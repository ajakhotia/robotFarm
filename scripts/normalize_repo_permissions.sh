#!/usr/bin/env bash
# =============================================================================
# Normalize git-tracked repository permissions to canonical BuildKit modes
# =============================================================================
# BuildKit's cache checksum for a bind mount includes every file and directory
# mode word. CI and local builds run this script over git-tracked paths (plus
# initialized direct submodules) so bind-mount cache keys agree across machines:
#
#   directories           0775
#   non-executable files  0664
#   executable files      0775
#   symlinks              untouched
#   untracked files       untouched
#
# Usage:
#   bash scripts/normalize_repo_permissions.sh [REPO_ROOT]
# =============================================================================

set -euo pipefail

log()  { printf '[normalize_repo_permissions] %s\n' "${*}" >&2; }
die()  { printf '[normalize_repo_permissions][ERROR] %s\n' "${*}" >&2; exit 1; }

scriptDir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repoRoot="$(cd "${scriptDir}/.." && pwd)"
if [[ "${#}" -gt 1 ]]; then
    die "Usage: bash scripts/normalize_repo_permissions.sh [REPO_ROOT]"
elif [[ "${#}" -eq 1 ]]; then
    repoRoot="$(cd "${1}" && pwd)"
fi

# 1. Normalize one git checkout's tracked files and their ancestor directories.
normalizeWorktree() {
    local worktree="${1}"
    local -A seenDirs=()
    local dirsChanged=0 filesPlainChanged=0 filesExecChanged=0
    local relPath fullPath dirPath currentPerm targetPerm listPid

    seenDirs["${worktree}"]=1

    exec 3< <(git -C "${worktree}" ls-files -z)
    listPid=$!

    while IFS= read -r -d '' relPath <&3; do
        fullPath="${worktree}/${relPath}"
        if [[ -L "${fullPath}" || ! -e "${fullPath}" ]]; then
            continue
        fi

        if [[ -d "${fullPath}" ]]; then
            seenDirs["${fullPath}"]=1
            continue
        fi

        if [[ -f "${fullPath}" ]]; then
            if [[ -x "${fullPath}" ]]; then
                targetPerm="775"
            else
                targetPerm="664"
            fi
            currentPerm="$(stat -c '%a' "${fullPath}")"
            if [[ "${currentPerm}" != "${targetPerm}" ]]; then
                chmod "0${targetPerm}" "${fullPath}"                                              \
                    || die "Cannot chmod '${fullPath}' to 0${targetPerm}."
                if [[ "${targetPerm}" == "775" ]]; then
                    filesExecChanged=$(( filesExecChanged + 1 ))
                else
                    filesPlainChanged=$(( filesPlainChanged + 1 ))
                fi
            fi
        fi

        dirPath="$(dirname "${fullPath}")"
        while [[ "${dirPath}" != "${worktree}" && "${dirPath}" != "/" ]]; do
            if [[ -n "${seenDirs[${dirPath}]:-}" ]]; then
                break
            fi
            seenDirs["${dirPath}"]=1
            dirPath="$(dirname "${dirPath}")"
        done
    done

    exec 3<&-
    wait "${listPid}" || die "git ls-files failed in '${worktree}'."

    for dirPath in "${!seenDirs[@]}"; do
        if [[ -L "${dirPath}" || ! -d "${dirPath}" ]]; then
            continue
        fi
        currentPerm="$(stat -c '%a' "${dirPath}")"
        if [[ "${currentPerm}" != "775" ]]; then
            chmod 0775 "${dirPath}" || die "Cannot chmod '${dirPath}' to 0775."
            dirsChanged=$(( dirsChanged + 1 ))
        fi
    done

    printf '%s %s %s\n' "${dirsChanged}" "${filesPlainChanged}" "${filesExecChanged}"
}

# 2. Normalize the root repository and each initialized direct submodule.
main() {
    git -C "${repoRoot}" rev-parse --is-inside-work-tree >/dev/null 2>&1                           \
        || die "'${repoRoot}' is not a git working tree."

    local totalDirs=0 totalPlain=0 totalExec=0
    local dChanged fPlain fExec subPath subRoot listPid

    read -r dChanged fPlain fExec < <(normalizeWorktree "${repoRoot}")
    totalDirs=$(( totalDirs + dChanged ))
    totalPlain=$(( totalPlain + fPlain ))
    totalExec=$(( totalExec + fExec ))

    if [[ -f "${repoRoot}/.gitmodules" ]]; then
        exec 4< <(git -C "${repoRoot}" config --file .gitmodules --get-regexp '^submodule\..*\.path$' | awk '{print $2}')
        listPid=$!
        while IFS= read -r subPath <&4; do
            [[ -n "${subPath}" ]] || continue
            subRoot="${repoRoot}/${subPath}"
            if [[ -e "${subRoot}/.git" ]]; then
                read -r dChanged fPlain fExec < <(normalizeWorktree "${subRoot}")
                totalDirs=$(( totalDirs + dChanged ))
                totalPlain=$(( totalPlain + fPlain ))
                totalExec=$(( totalExec + fExec ))
            fi
        done
        exec 4<&-
        wait "${listPid}" || true
    fi

    if (( totalDirs + totalPlain + totalExec == 0 )); then
        log "Permissions already canonical for git-tracked paths in '${repoRoot}'."
    else
        log "Normalized ${totalDirs} directories, ${totalPlain} non-executable and ${totalExec} executable tracked files in '${repoRoot}'."
    fi
}

main "${@}"
