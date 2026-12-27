#!/usr/bin/env bash
# Installs the agent skills listed in .agents/skills.yaml into .agents/skills.
#
# To add, update or remove skills, edit .agents/skills.yaml and run this again.
# Adapted from sathish316/apify-commons (agentic-engineering/install-skills.sh);
# this copy belongs to this repo and needs nothing from there.
#
# For each source in skills.yaml it:
#   1. adds the source as a shallow git submodule in .agents/skills-repos/<name>
#      (or initialises it after a fresh clone) and checks out the pinned ref,
#   2. links each selected skill as .agents/skills/<skill> -> ../skills-repos/...
# Then it removes links and submodules that skills.yaml no longer lists.
# Skills you add to .agents/skills as real folders are left alone.
#
# Usage: .agents/install-skills.sh   (from anywhere inside the repo)
# Needs: git, bash 3.2+, awk.

set -euo pipefail

die() { echo "install-skills: $*" >&2; exit 1; }
say() { echo "install-skills: $*"; }

root=$(git rev-parse --show-toplevel 2>/dev/null) || die "run this inside a git repository"
cd "$root"

config=.agents/skills.yaml
repos_dir=.agents/skills-repos
skills_dir=.agents/skills
[ -f "$config" ] || die "$config not found"

# Reads the sources: section of skills.yaml (other sections, such as the
# skills' own config:, are skipped) and prints one line per source, fields separated by \037:
# name, url, ref, path, include globs, exclude globs (globs space-separated).
parse_config() {
  awk -v q="'" '
    function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t]+$/, "", s); return s }
    function unquote(s) {
      s = trim(s)
      if (length(s) >= 2 && (substr(s, 1, 1) == "\"" || substr(s, 1, 1) == q) && substr(s, length(s), 1) == substr(s, 1, 1))
        s = substr(s, 2, length(s) - 2)
      return s
    }
    function flush() {
      if (name != "") printf "%s\037%s\037%s\037%s\037%s\037%s\n", name, url, ref, path, inc, exc
      name = url = ref = path = inc = exc = ""; list = ""
    }
    {
      line = $0
      sub(/(^|[ \t])#.*$/, "", line)          # drop comments
      if (trim(line) == "") next
      if (line ~ /^sources:[ \t]*$/) { insrc = 1; next }
      if (line ~ /^[^ \t]/) { insrc = 0; next }   # another top-level section, such as config:
      if (!insrc) next
      if (line ~ /^  - name:/) { flush(); v = line; sub(/^  - name:/, "", v); name = unquote(v); next }
      if (line ~ /^    (url|ref|path):/) {
        key = line; sub(/^    /, "", key); sub(/:.*/, "", key)
        v = line; sub(/^    [a-z]+:/, "", v); v = unquote(v)
        if (key == "url") url = v; else if (key == "ref") ref = v; else path = v
        list = ""; next
      }
      if (line ~ /^    (include|exclude):[ \t]*$/) { list = line; sub(/^    /, "", list); sub(/:.*/, "", list); next }
      if (line ~ /^      - / && list != "") {
        v = line; sub(/^      - /, "", v); v = unquote(v)
        if (list == "include") inc = (inc == "" ? v : inc " " v); else exc = (exc == "" ? v : exc " " v)
        next
      }
      printf "skills.yaml line %d not understood: %s\n", NR, $0 > "/dev/stderr"; bad = 1
    }
    END { flush(); if (bad) exit 1 }
  ' "$config"
}

matches_any() { # name, space-separated globs
  local name=$1 pat
  set -f
  for pat in $2; do
    # shellcheck disable=SC2254 # the pattern is meant to glob
    case "$name" in $pat) set +f; return 0 ;; esac
  done
  set +f
  return 1
}

sources=$(parse_config) || die "fix $config and run again"
[ -n "$sources" ] || die "$config lists no sources"

mkdir -p "$repos_dir" "$skills_dir"
selected=$(mktemp)
trap 'rm -f "$selected"' EXIT
listed_sources=" "

tab=$(printf '\t')
while IFS=$'\037' read -r name url ref path include exclude <&3; do
  [[ "$name" =~ ^[A-Za-z0-9._-]+$ ]] || die "source name '$name' may only use letters, digits, . _ -"
  [ -n "$url" ] || die "source $name has no url"
  [[ "$ref" =~ ^[0-9a-f]{40}$ ]] || die "source $name: ref must be a full 40-character commit SHA"
  [ -n "$path" ] && [[ "$path" != *..* ]] || die "source $name needs a path inside the repo"
  [ -n "$include" ] || die "source $name has no include list"
  case "$listed_sources" in *" $name "*) die "source $name is listed twice" ;; esac
  listed_sources="$listed_sources$name "

  sub="$repos_dir/$name"
  if ! git config -f .gitmodules --get "submodule.$sub.url" >/dev/null 2>&1; then
    say "adding submodule $sub ($url)"
    git submodule add --quiet --depth 1 "$url" "$sub"
  elif [ "$(git config -f .gitmodules --get "submodule.$sub.url")" != "$url" ]; then
    say "changing the url of $sub to $url"
    git submodule set-url -- "$sub" "$url"
    # Only once the submodule is checked out: before that, git -C would find
    # this repo instead and change its own origin.
    if [ -e "$sub/.git" ]; then git -C "$sub" remote set-url origin "$url"; fi
  fi
  # update = none keeps `git clone --recurse-submodules` and other recursive
  # updates out of the skills repos (and their own submodules, which can need
  # access a clone doesn't have); this installer checks them out itself.
  git config -f .gitmodules "submodule.$sub.shallow" true
  git config -f .gitmodules "submodule.$sub.update" none
  if [ ! -e "$sub/.git" ]; then
    git -c "submodule.$sub.update=checkout" submodule update --quiet --init --depth 1 -- "$sub"
  fi
  if [ "$(git -C "$sub" rev-parse HEAD)" != "$ref" ]; then
    if ! git -C "$sub" cat-file -e "$ref^{commit}" 2>/dev/null; then
      git -C "$sub" fetch --quiet --depth 1 origin "$ref" || die "cannot fetch $ref from $url"
    fi
    say "checking out $name at $ref"
    git -C "$sub" checkout --quiet --detach "$ref"
  fi
  git add .gitmodules "$sub"

  base="$sub/$path"
  [ -d "$base" ] || die "source $name has no folder '$path' at $ref"
  set -f
  for pat in $include; do
    set +f
    found=0
    for dir in "$base"/*/; do
      skill=$(basename "$dir")
      [ -f "$dir/SKILL.md" ] || continue
      # shellcheck disable=SC2254
      case "$skill" in $pat) found=1 ;; *) continue ;; esac
      if [ -n "$exclude" ] && matches_any "$skill" "$exclude"; then continue; fi
      prev=$(awk -F"$tab" -v s="$skill" '$1 == s { print $2 }' "$selected")
      if [ -n "$prev" ] && [ "$prev" != "$name" ]; then
        die "skill $skill comes from both $prev and $name; exclude it from one of them"
      fi
      [ -n "$prev" ] || printf '%s\t%s\t%s\n' "$skill" "$name" "../skills-repos/$name/$path/$skill" >>"$selected"
    done
    [ "$found" = 1 ] || die "'$pat' matches no skill in source $name ($path at $ref)"
    set -f
  done
  set +f
done 3<<EOF
$sources
EOF

# Link the selected skills.
linked=0
while IFS="$tab" read -r skill _ target; do
  link="$skills_dir/$skill"
  if [ -e "$link" ] && [ ! -L "$link" ]; then
    die "$link is a real folder, not a link; rename it or exclude skill $skill in $config"
  fi
  if [ "$(readlink "$link" 2>/dev/null)" != "$target" ]; then
    ln -sfn "$target" "$link"
  fi
  linked=$((linked + 1))
done <"$selected"

# Remove links into skills-repos that skills.yaml no longer selects.
removed=0
for link in "$skills_dir"/*; do
  [ -L "$link" ] || continue
  case "$(readlink "$link")" in ../skills-repos/*) ;; *) continue ;; esac
  skill=$(basename "$link")
  if ! awk -F"$tab" -v s="$skill" '$1 == s { f = 1 } END { exit !f }' "$selected"; then
    rm "$link"
    removed=$((removed + 1))
  fi
done

# Remove submodules of sources that skills.yaml no longer lists.
for sub in $(git config -f .gitmodules --name-only --get-regexp "^submodule\.$repos_dir/.*\.path$" 2>/dev/null |
  sed -e 's/^submodule\.//' -e 's/\.path$//'); do
  name=${sub#"$repos_dir"/}
  case "$listed_sources" in *" $name "*) continue ;; esac
  say "removing submodule $sub (no longer in $config)"
  git submodule deinit --quiet -f -- "$sub"
  git rm --quiet -f -- "$sub"
  rm -rf "$(git rev-parse --git-dir)/modules/$sub"
done

git add "$config"
git add -A -- "$skills_dir"
say "$linked skills linked in $skills_dir, $removed removed"
