#!/usr/bin/env bash
# Creates (or updates) the "phylogenetics" conda environment from
# ../environment/phylogenetics.yml, relative to this script's location.
set -euo pipefail
 
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="${SCRIPT_DIR}/../environment/phylogenetics.yml"
ENV_NAME="phylogenetics"
 
if ! command -v conda >/dev/null 2>&1; then
    echo "conda not found. Install Miniconda/Miniforge first." >&2
    exit 1
fi
 
if [ ! -f "${ENV_FILE}" ]; then
    echo "Environment file not found: ${ENV_FILE}" >&2
    exit 1
fi
 
conda config --set channel_priority strict
 
if conda env list | awk '{print $1}' | grep -qx "${ENV_NAME}"; then
    echo "Environment '${ENV_NAME}' exists, updating..."
    conda env update -n "${ENV_NAME}" -f "${ENV_FILE}" --prune
else
    echo "Creating environment '${ENV_NAME}'..."
    conda env create -f "${ENV_FILE}"
fi
 
echo
echo "Verifying installs..."
conda run -n "${ENV_NAME}" mafft --version 2>&1 | head -n 1 || true
conda run -n "${ENV_NAME}" iqtree --version 2>&1 | head -n 1 || true
conda run -n "${ENV_NAME}" treetime --version 2>&1 | head -n 1 || true
 
echo
echo "Done. Activate with: conda activate ${ENV_NAME}"
