#!/usr/bin/env bash
#
# Copy a template into a new project directory, renaming the placeholder
# package on the way.
#
#   ./use-template.sh <template> <destination> [package-name]
#
# Examples:
#   ./use-template.sh testing-src ~/code/widgets
#   ./use-template.sh packaged-src ~/code/widgets widget_factory
#
# The package name defaults to the destination directory name with dashes
# turned into underscores.

set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

die() {
    echo "error: $*" >&2
    exit 1
}

usage() {
    sed -n '3,13p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//' >&2
    echo >&2
    echo "Available templates:" >&2
    for dir in "$repo_root"/templates/*/; do
        echo "  $(basename "$dir")" >&2
    done
    exit 2
}

# GNU sed and BSD sed disagree about -i; support both.
if sed --version >/dev/null 2>&1; then
    sed_inplace=(sed -i)
else
    sed_inplace=(sed -i '')
fi

[ $# -ge 2 ] || usage

template=$1
destination=$2
source_dir="$repo_root/templates/$template"

[ -d "$source_dir" ] || { echo "error: unknown template '$template'" >&2; usage; }
if [ -e "$destination" ]; then
    die "'$destination' already exists"
fi

project_name=$(basename "$destination")
default_package=$(printf '%s' "$project_name" | tr '[:upper:]-' '[:lower:]_')
package_name=${3:-$default_package}
dist_name=$(printf '%s' "$package_name" | tr '_' '-')

mkdir -p "$destination"
cp -R "$source_dir/." "$destination/"
cd "$destination"

if [ -d "src/my_package" ]; then
    mv "src/my_package" "src/$package_name"
else
    mv "my_package" "$package_name"
fi

find . -type f \( -name '*.py' -o -name '*.toml' -o -name '*.md' \
    -o -name '*.yml' -o -name '*.yaml' \) -print0 |
    xargs -0 "${sed_inplace[@]}" \
        -e "s/my_package/$package_name/g" \
        -e "s/my-package/$dist_name/g" \
        -e "s/my-project/$project_name/g"

if command -v git >/dev/null 2>&1; then
    git init -q -b main
fi

cat <<NEXT

Created $project_name from the '$template' template.

Next steps:
  cd $destination
  python -m venv .venv
  source .venv/bin/activate
NEXT
if [ -f "CHANGELOG.md" ]; then
    echo "  python -m pip install --editable . --group dev"
else
    echo "  python -m pip install --group dev"
fi
cat <<'NEXT'
  pre-commit install

Then delete the "Template:" note at the top of README.md.
NEXT
